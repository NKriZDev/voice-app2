const nodemailer = require('nodemailer');

// تنظیمات SMTP سرور nethers.ir
const transporter = nodemailer.createTransport({
  host: process.env.SMTP_HOST || 'localhost',
  port: Number(process.env.SMTP_PORT || 587),
  secure: process.env.SMTP_SECURE === 'true',
  auth: {
    user: process.env.SMTP_USER,
    pass: process.env.SMTP_PASSWORD,
  },
  tls: {
    // در صورتی که SSL سرور خودامضا است یا مشکلی دارد، این خط خطا را نادیده می‌گیرد
    rejectUnauthorized: process.env.SMTP_REJECT_UNAUTHORIZED !== 'false',
  }
});

const sendOTP = async (email, code) => {
  const mailOptions = {
    from: process.env.SMTP_FROM || process.env.SMTP_USER,
    to: email,
    subject: 'کد ورود به گرین‌چت',
    text: `کد ورود شما: ${code}\nاین کد تا 2 دقیقه اعتبار دارد.`,
    html: `
      <div dir="rtl" style="font-family: Tahoma, Arial, sans-serif; text-align: right; background-color: #f1f5f9; padding: 20px; border-radius: 10px;">
         <div style="background-color: white; padding: 20px; border-radius: 10px; box-shadow: 0 4px 6px rgba(0,0,0,0.1);">
             <h2 style="color: #10b981; margin-bottom: 20px;">گرین‌چت</h2>
             <p style="font-size: 16px; color: #334155;">سلام همکار عزیز،</p>
             <p style="color: #64748b;">کد تایید شما برای ورود به برنامه:</p>
             <div style="text-align: center; margin: 30px 0;">
                <span style="font-size: 32px; letter-spacing: 5px; font-weight: bold; color: #10b981; background: #ecfdf5; padding: 10px 20px; border-radius: 8px; border: 1px dashed #10b981;">${code}</span>
             </div>
             <p style="font-size: 12px; color: #94a3b8;">این کد پس از 2 دقیقه منقضی می‌شود.</p>
         </div>
      </div>
    `
  };

  return transporter.sendMail(mailOptions);
};

module.exports = { sendOTP };