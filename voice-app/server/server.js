const express = require('express');
const http = require('http');
const { Server } = require('socket.io');
const mediasoup = require('mediasoup');
const cors = require('cors');
const bodyParser = require('body-parser');
const pool = require('./db');
const { sendOTP } = require('./mailer');

const app = express();
app.use(cors());
app.use(bodyParser.json());

// ==========================================
// 1. API ROUTES (Authentication)
// ==========================================

// درخواست ارسال کد تایید
app.post('/api/login', async (req, res) => {
  const { email } = req.body;

  if (!email || !email.endsWith('@gmail.com')) {
    return res.status(400).json({ error: 'لطفا فقط از آدرس Gmail استفاده کنید.' });
  }

  const otp = Math.floor(100000 + Math.random() * 900000).toString();
  const expiresAt = new Date(Date.now() + 2 * 60 * 1000); // 2 دقیقه اعتبار

  try {
    const checkUser = await pool.query('SELECT * FROM users WHERE email = $1', [email]);
    
    if (checkUser.rows.length > 0) {
      await pool.query('UPDATE users SET otp_code = $1, otp_expires_at = $2 WHERE email = $3', [otp, expiresAt, email]);
    } else {
      await pool.query('INSERT INTO users (email, otp_code, otp_expires_at) VALUES ($1, $2, $3)', [email, otp, expiresAt]);
    }

    await sendOTP(email, otp);
    console.log(`OTP sent to ${email}`);
    res.json({ message: 'کد تایید ارسال شد' });

  } catch (err) {
    console.error('Database/Mail Error:', err);
    res.status(500).json({ error: 'خطا در سرور داخلی' });
  }
});

// تایید کد ورود
app.post('/api/verify', async (req, res) => {
  const { email, code } = req.body;

  try {
    const result = await pool.query('SELECT * FROM users WHERE email = $1', [email]);
    
    if (result.rows.length === 0) return res.status(404).json({ error: 'کاربر یافت نشد' });

    const user = result.rows[0];
    const now = new Date();

    if (user.otp_code !== code) {
      return res.status(400).json({ error: 'کد وارد شده اشتباه است' });
    }

    if (new Date(user.otp_expires_at) < now) {
      return res.status(400).json({ error: 'کد منقضی شده است' });
    }

    // پاک کردن کد پس از استفاده موفق
    await pool.query('UPDATE users SET otp_code = NULL WHERE email = $1', [email]);

    // بازگرداندن اطلاعات کاربر
    res.json({ 
      success: true, 
      user: { 
        email: user.email, 
        name: user.email.split('@')[0] // نام پیش‌فرض از روی ایمیل
      } 
    });

  } catch (err) {
    console.error('Verify Error:', err);
    res.status(500).json({ error: 'خطا در سرور' });
  }
});

// ==========================================
// 2. SOCKET.IO & MEDIASOUP SETUP
// ==========================================

const server = http.createServer(app);
const io = new Server(server, {
  cors: { origin: "*", methods: ["GET", "POST"] }
});

let worker;
let router;
let producers = [];
let consumers = [];
let transports = [];

const mediaCodecs = [
  {
    kind: 'audio',
    mimeType: 'audio/opus',
    clockRate: 48000,
    channels: 2
  }
];

// راه‌اندازی Mediasoup Worker
const routerReady = (async () => {
  try {
    worker = await mediasoup.createWorker({
      logLevel: 'warn',
      rtcMinPort: 2000,
      rtcMaxPort: 2100,
    });
    
    worker.on('died', () => {
      console.error('mediasoup worker died, exiting in 2 seconds... [pid:%d]', worker.pid);
      setTimeout(() => process.exit(1), 2000);
    });

    router = await worker.createRouter({ mediaCodecs });
    console.log('Mediasoup Router created');
  } catch (err) {
    console.error('Mediasoup Start Error:', err);
    throw err;
  }
})();

io.on('connection', (socket) => {
  console.log('User Connected (Socket):', socket.id);

  // لاگین در سوکت (برای ذخیره نام کاربر در حافظه موقت سرور)
  socket.on('login', (userData) => {
    socket.data.user = userData;
  });

  // چت متنی
  socket.on('join-text-channel', (channel) => {
    socket.join(channel);
    console.log(`User ${socket.id} joined ${channel}`);
  });

  socket.on('send-message', (msg) => {
    // ارسال پیام به همه افراد داخل آن کانال
    io.emit('new-message', msg); // یا io.to(msg.channel).emit(...)
  });


  // --- Mediasoup Events ---

  socket.on('getRtpCapabilities', async (callback) => {
    try {
      await routerReady;
      callback(router.rtpCapabilities);
    } catch (err) {
      callback({ error: err.message });
    }
  });

  socket.on('createWebRtcTransport', async ({ sender }, callback) => {
    try {
      await routerReady;
      const webRtcTransport_options = {
        listenIps: [
          {
            ip: '0.0.0.0', 
            announcedIp: process.env.PUBLIC_IP || '127.0.0.1' // !!! IP سرور خود را اینجا وارد کنید !!!
          }
        ],
        enableUdp: true,
        enableTcp: true,
        preferUdp: true,
      };

      const transport = await router.createWebRtcTransport(webRtcTransport_options);

      transports.push({ socketId: socket.id, transport, consumer: !sender });

      transport.on('dtlsstatechange', dtlsState => {
        if (dtlsState === 'closed') transport.close();
      });

      callback({
        params: {
          id: transport.id,
          iceParameters: transport.iceParameters,
          iceCandidates: transport.iceCandidates,
          dtlsParameters: transport.dtlsParameters,
        }
      });
    } catch (error) {
      console.error(error);
      callback({ error: error.message });
    }
  });

  socket.on('transport-connect', async ({ dtlsParameters, transportId }) => {
    const transportData = transports.find(t => t.transport.id === transportId);
    if (transportData) {
      await transportData.transport.connect({ dtlsParameters });
    }
  });

  socket.on('transport-produce', async ({ kind, rtpParameters, appData, transportId }, callback) => {
    const transportData = transports.find(t => t.transport.id === transportId);
    if (transportData) {
      const producer = await transportData.transport.produce({ kind, rtpParameters });
      
      producers.push({ socketId: socket.id, producer });

      // خبر دادن به بقیه کلاینت‌ها که صدای جدیدی آمده
      socket.broadcast.emit('new-producer', { producerId: producer.id, socketId: socket.id });

      producer.on('transportclose', () => {
        producer.close();
      });

      callback({ id: producer.id });
    }
  });

  socket.on('transport-recv-connect', async ({ dtlsParameters, transportId }) => {
    const transportData = transports.find(t => t.transport.id === transportId);
    if (transportData) {
      await transportData.transport.connect({ dtlsParameters });
    }
  });

  socket.on('consume', async ({ rtpCapabilities, remoteProducerId, transportId }, callback) => {
    try {
      await routerReady;
      const transportData = transports.find(t => t.transport.id === transportId);
      
      if (router.canConsume({ producerId: remoteProducerId, rtpCapabilities })) {
        const consumer = await transportData.transport.consume({
          producerId: remoteProducerId,
          rtpCapabilities,
          paused: true,
        });

        consumers.push({ consumer, socketId: socket.id });

        consumer.on('producerclose', () => {
          socket.emit('producer-closed', { remoteProducerId });
          consumer.close();
          consumers = consumers.filter(c => c.consumer.id !== consumer.id);
        });

        callback({
          params: {
            id: consumer.id,
            producerId: remoteProducerId,
            kind: consumer.kind,
            rtpParameters: consumer.rtpParameters,
          }
        });
      }
    } catch (error) {
      console.error('Consume Error', error);
      callback({ params: { error: error.message } });
    }
  });

  socket.on('consumer-resume', async ({ consumerId }) => {
    const consumerData = consumers.find(c => c.consumer.id === consumerId);
    if (consumerData) {
      await consumerData.consumer.resume();
    }
  });
  
  socket.on('getProducers', (callback) => {
    // ارسال لیست تمام تولیدکنندگان صدا به جز خود کاربر
    const otherProducers = producers.filter(p => p.socketId !== socket.id).map(p => p.producer.id);
    callback(otherProducers);
  });

  socket.on('disconnect', () => {
    console.log('User disconnected:', socket.id);
    
    // پاکسازی منابع Mediasoup مربوط به این کاربر
    producers.filter(p => p.socketId === socket.id).forEach(p => {
      p.producer.close();
      socket.broadcast.emit('producer-closed', { remoteProducerId: p.producer.id });
    });

    consumers.filter(c => c.socketId === socket.id).forEach(c => c.consumer.close());
    transports.filter(t => t.socketId === socket.id).forEach(t => t.transport.close());

    producers = producers.filter(p => p.socketId !== socket.id);
    consumers = consumers.filter(c => c.socketId !== socket.id);
    transports = transports.filter(t => t.socketId !== socket.id);
  });
});

const PORT = Number(process.env.PORT || 8080);
server.listen(PORT, '0.0.0.0', () => {
  console.log(`Server running on port ${PORT}`);
});