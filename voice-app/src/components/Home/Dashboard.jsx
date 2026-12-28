import React, { useState, useEffect, useRef } from 'react';
import io from 'socket.io-client';
import { Device } from 'mediasoup-client';
import Sidebar from './Sidebar';
import ChatArea from './ChatArea';
import VoicePanel from './VoicePanel';

const SERVER_IP = (import.meta.env.VITE_SERVER_URL || 'http://127.0.0.1:8080'); // آدرس سرور

export default function Dashboard({ user, isDarkMode, setIsDarkMode }) {
  // --- State های اصلی ---
  const [messages, setMessages] = useState([]); 
  const [channels] = useState(['عمومی', 'موسیقی', 'برنامه‌نویسی', 'گیمینگ']);
  const [currentChannel, setCurrentChannel] = useState('عمومی');
  const [sidebarOpen, setSidebarOpen] = useState(true);
  const [isConnected, setIsConnected] = useState(false);
  const currentUser = user; // دریافت از پراپس

  // --- Voice States ---
  const [isInVoice, setIsInVoice] = useState(false);
  const [isMuted, setIsMuted] = useState(false);
  const [isDeafened, setIsDeafened] = useState(false);
  const [volumeLevels, setVolumeLevels] = useState([5, 5, 5, 5, 5]); 
  const [currentVolume, setCurrentVolume] = useState(0); 
  const [audioDevices, setAudioDevices] = useState([]); 
  const [selectedDeviceId, setSelectedDeviceId] = useState('default');
  const [remoteUsers, setRemoteUsers] = useState([]); 
  
  // Panel Dragging States
  const [voicePanelPosition, setVoicePanelPosition] = useState({ x: 20, y: 100 });
  const [isDragging, setIsDragging] = useState(false);
  const dragOffset = useRef({ x: 0, y: 0 });

  // --- Refs ---
  const socketRef = useRef(null);
  const deviceRef = useRef(null);
  const producerTransportRef = useRef(null);
  const consumerTransportRef = useRef(null);
  const producerRef = useRef(null);
  const consumersRef = useRef(new Map());
  
  // Visualizer Refs
  const localStreamRef = useRef(null);
  const audioContextRef = useRef(null);
  const analyserRef = useRef(null);
  const sourceRef = useRef(null);
  const animationFrameRef = useRef(null);

  // ===================== SOCKET SETUP =====================
  useEffect(() => {
    socketRef.current = io(SERVER_IP, {
        reconnection: true,
        reconnectionAttempts: 5,
        timeout: 10000
    });

    socketRef.current.on('connect', () => {
        console.log("Connected to socket");
        setIsConnected(true);
        socketRef.current.emit('login', currentUser);
    });

    socketRef.current.on('connect_error', () => setIsConnected(false));
    socketRef.current.on('disconnect', () => {
        setIsConnected(false);
        if (isInVoice) handleDisconnectVoice();
    });

    socketRef.current.on('new-message', (msg) => {
      setMessages(prev => {
         const exists = prev.find(m => m.id === msg.id);
         if (exists) return prev;
         return [...prev, { ...msg, isMe: msg.socketId === socketRef.current.id }];
      });
    });

    socketRef.current.on('new-producer', ({ producerId, socketId }) => {
      if (consumerTransportRef.current) consumeAudio(producerId, socketId);
    });

    socketRef.current.on('producer-closed', ({ remoteProducerId }) => {
      setRemoteUsers(prev => prev.filter(u => u.id !== remoteProducerId));
    });

    return () => {
      if(socketRef.current) socketRef.current.disconnect();
      stopLocalAudio();
    };
  }, []);

  const handleManualReconnect = () => {
      if (socketRef.current) socketRef.current.connect();
  };

  useEffect(() => {
    if (socketRef.current && socketRef.current.connected) {
      socketRef.current.emit('join-text-channel', currentChannel);
      setMessages([]); 
    }
  }, [currentChannel]);

  // ===================== MEDIASOUP LOGIC =====================
  const toggleVoice = async () => {
    if (!isConnected) return;
    if (isInVoice) handleDisconnectVoice();
    else await joinVoice();
  };

  const joinVoice = async () => {
    try {
      socketRef.current.emit('getRtpCapabilities', async (rtpCapabilities) => {
        deviceRef.current = new Device();
        await deviceRef.current.load({ routerRtpCapabilities: rtpCapabilities });
        createSendTransport();
      });
    } catch (error) {
      console.error("Error joining voice:", error);
    }
  };

  const createSendTransport = () => {
    socketRef.current.emit('createWebRtcTransport', { sender: true }, ({ params }) => {
      if (params.error) return;
      producerTransportRef.current = deviceRef.current.createSendTransport(params);
      
      producerTransportRef.current.on('connect', ({ dtlsParameters }, callback) => {
        socketRef.current.emit('transport-connect', { transportId: producerTransportRef.current.id, dtlsParameters });
        callback();
      });

      producerTransportRef.current.on('produce', async ({ kind, rtpParameters, appData }, callback) => {
        socketRef.current.emit('transport-produce', { transportId: producerTransportRef.current.id, kind, rtpParameters, appData }, ({ id }) => callback({ id }));
      });

      connectSendTransport();
    });
  };

  const connectSendTransport = async () => {
    try {
      const stream = await startLocalAudio();
      if (!stream) return;
      const track = stream.getAudioTracks()[0];
      producerRef.current = await producerTransportRef.current.produce({ track });
      setIsInVoice(true);
      createRecvTransport();
    } catch (err) {
      console.error(err);
      handleDisconnectVoice();
    }
  };

  const createRecvTransport = () => {
    socketRef.current.emit('createWebRtcTransport', { sender: false }, ({ params }) => {
      if (params.error) return;
      consumerTransportRef.current = deviceRef.current.createRecvTransport(params);
      
      consumerTransportRef.current.on('connect', ({ dtlsParameters }, callback) => {
        socketRef.current.emit('transport-recv-connect', { transportId: consumerTransportRef.current.id, dtlsParameters });
        callback();
      });

      socketRef.current.emit('getProducers', (remoteProducerIds) => {
        remoteProducerIds.forEach(id => consumeAudio(id));
      });
    });
  };

  const consumeAudio = async (remoteProducerId, socketId = null) => {
    const { rtpCapabilities } = deviceRef.current;
    socketRef.current.emit('consume', { rtpCapabilities, remoteProducerId, transportId: consumerTransportRef.current.id }, async ({ params }) => {
      if (params.error) return;
      const consumer = await consumerTransportRef.current.consume({ ...params });
      consumersRef.current.set(consumer.id, consumer);
      
      setRemoteUsers(prev => [...prev, { 
          id: remoteProducerId, 
          consumerId: consumer.id,
          stream: new MediaStream([consumer.track]),
          name: socketId ? `User ${socketId.substr(0,4)}` : 'همکار' 
      }]);
      socketRef.current.emit('consumer-resume', { consumerId: params.id });
    });
  };

  const handleDisconnectVoice = () => {
      setIsInVoice(false);
      stopLocalAudio();
      if (producerTransportRef.current) producerTransportRef.current.close();
      if (consumerTransportRef.current) consumerTransportRef.current.close();
      if (producerRef.current) producerRef.current.close();
      consumersRef.current.clear();
      setRemoteUsers([]);
  };

  // ===================== AUDIO & VISUALIZER =====================
  const startLocalAudio = async () => {
    try {
      const devices = await navigator.mediaDevices.enumerateDevices();
      setAudioDevices(devices.filter(d => d.kind === 'audioinput'));
      const stream = await navigator.mediaDevices.getUserMedia({
        audio: { 
            deviceId: selectedDeviceId !== 'default' ? { exact: selectedDeviceId } : undefined,
            echoCancellation: true, noiseSuppression: true, autoGainControl: true
        }
      });
      localStreamRef.current = stream;
      setupVisualizer(stream);
      return stream;
    } catch (err) {
      alert("خطا در دسترسی به میکروفون.");
      return null;
    }
  };

  const stopLocalAudio = () => {
    if (localStreamRef.current) {
      localStreamRef.current.getTracks().forEach(track => track.stop());
      localStreamRef.current = null;
    }
    if (animationFrameRef.current) cancelAnimationFrame(animationFrameRef.current);
    if (audioContextRef.current) audioContextRef.current.close();
  };

  const setupVisualizer = (stream) => {
    if (!stream.active) return;
    audioContextRef.current = new (window.AudioContext || window.webkitAudioContext)();
    analyserRef.current = audioContextRef.current.createAnalyser();
    analyserRef.current.fftSize = 32; 
    sourceRef.current = audioContextRef.current.createMediaStreamSource(stream);
    sourceRef.current.connect(analyserRef.current);

    const dataArray = new Uint8Array(analyserRef.current.frequencyBinCount);
    const update = () => {
      if (!analyserRef.current) return;
      analyserRef.current.getByteFrequencyData(dataArray);
      setCurrentVolume(dataArray.reduce((a, b) => a + b) / dataArray.length);
      setVolumeLevels([dataArray[0], dataArray[1], dataArray[2], dataArray[3], dataArray[4]].map(val => Math.max(5, Math.min(100, val / 2.5))));
      animationFrameRef.current = requestAnimationFrame(update);
    };
    update();
  };

  useEffect(() => {
    if (localStreamRef.current) localStreamRef.current.getAudioTracks()[0].enabled = !isMuted;
    if (producerRef.current) isMuted ? producerRef.current.pause() : producerRef.current.resume();
  }, [isMuted]);

  // ===================== UI HANDLERS =====================
  const handleSendMessage = (text) => {
    if (!text.trim() || !isConnected) return;
    const messageData = {
      id: Date.now(),
      user: currentUser.name,
      text,
      time: new Date().toLocaleTimeString('fa-IR', { hour: '2-digit', minute: '2-digit' }),
      avatar: 'bg-indigo-500 text-white', 
      channel: currentChannel,
      socketId: socketRef.current.id
    };
    socketRef.current.emit('send-message', messageData);
  };

  // Drag logic for voice panel
  const handleMouseDown = (e) => {
    setIsDragging(true);
    dragOffset.current = { x: e.clientX - voicePanelPosition.x, y: e.clientY - voicePanelPosition.y };
  };
  useEffect(() => {
    const handleMouseMove = (e) => {
      if (!isDragging) return;
      setVoicePanelPosition({ x: e.clientX - dragOffset.current.x, y: e.clientY - dragOffset.current.y });
    };
    const handleMouseUp = () => setIsDragging(false);
    if (isDragging) {
      window.addEventListener('mousemove', handleMouseMove);
      window.addEventListener('mouseup', handleMouseUp);
    }
    return () => {
      window.removeEventListener('mousemove', handleMouseMove);
      window.removeEventListener('mouseup', handleMouseUp);
    };
  }, [isDragging]);

  // Theme Object
  const themeClasses = {
    bg: isDarkMode ? 'bg-slate-950' : 'bg-slate-50',
    text: isDarkMode ? 'text-slate-200' : 'text-slate-700',
  };

  return (
    <div className={`flex h-screen font-sans overflow-hidden transition-colors duration-300 ${themeClasses.bg} ${themeClasses.text}`} dir="rtl">
      {/* Invisible Audio Players */}
      {remoteUsers.map(u => (
        <AudioPlayer key={u.id} stream={u.stream} isDeafened={isDeafened} />
      ))}

      <Sidebar 
        sidebarOpen={sidebarOpen}
        setSidebarOpen={setSidebarOpen}
        isConnected={isConnected}
        isDarkMode={isDarkMode}
        setIsDarkMode={setIsDarkMode}
        channels={channels}
        currentChannel={currentChannel}
        setCurrentChannel={setCurrentChannel}
        isInVoice={isInVoice}
        toggleVoice={toggleVoice}
        handleManualReconnect={handleManualReconnect}
        currentUser={currentUser}
        remoteUsers={remoteUsers}
        isMuted={isMuted}
        setIsMuted={setIsMuted}
        isDeafened={isDeafened}
        setIsDeafened={setIsDeafened}
        currentVolume={currentVolume}
      />

      <div className={`flex-1 flex flex-col relative z-10 main-chat-content ${sidebarOpen ? 'shifted' : ''} ${isDarkMode ? 'bg-slate-950' : 'bg-white'}`}>
        <ChatArea 
          isDarkMode={isDarkMode}
          currentChannel={currentChannel}
          messages={messages}
          isConnected={isConnected}
          onSendMessage={handleSendMessage}
        />

        {isInVoice && (
          <VoicePanel 
            position={voicePanelPosition}
            isDragging={isDragging}
            onMouseDown={handleMouseDown}
            audioDevices={audioDevices}
            selectedDeviceId={selectedDeviceId}
            setSelectedDeviceId={setSelectedDeviceId}
            isMuted={isMuted}
            setIsMuted={setIsMuted}
            toggleVoice={toggleVoice}
          />
        )}
      </div>
    </div>
  );
}

const AudioPlayer = ({ stream, isDeafened }) => {
  const audioRef = useRef(null);
  useEffect(() => { if (audioRef.current && stream) audioRef.current.srcObject = stream; }, [stream]);
  return <audio ref={audioRef} autoPlay playsInline controls={false} muted={isDeafened} />;
};