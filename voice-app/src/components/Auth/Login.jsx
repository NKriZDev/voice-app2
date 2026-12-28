import React, { useState } from 'react';
import axios from 'axios';
import { Mail, Key, ArrowLeft, Loader2, Moon, Sun, ShieldCheck } from 'lucide-react';

export default function Login({ onLogin, isDarkMode, setIsDarkMode }) {
  const [email, setEmail] = useState('');
  const [otp, setOtp] = useState('');
  const [step, setStep] = useState(1); // 1: Email, 2: OTP
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');

  // آدرس سرور (در صورت نیاز به تغییر، اینجا عوض کنید)
  const SERVER_URL = (import.meta.env.VITE_SERVER_URL || 'http://127.0.0.1:8080');

  const themeClasses = {
    bg: isDarkMode ? 'bg-slate-950' : 'bg-slate-50',
    card: isDarkMode ? 'bg-slate-900 border-slate-800' : 'bg-white border-slate-200',
    text: isDarkMode ? 'text-slate-200' : 'text-slate-700',
    input: isDarkMode ? 'bg-slate-800 border-slate-700 text-white' : 'bg-slate-100 border-slate-200 text-slate-800',
    subText: isDarkMode ? 'text-slate-400' : 'text-slate-500'
  };

  const handleSendEmail = async (e) => {
    e.preventDefault();
    setError('');
    
    if (!email.endsWith('@gmail.com')) {
      setError('لطفا فقط از آدرس Gmail استفاده کنید (@gmail.com).');
      return;
    }

    setLoading(true);
    try {
      await axios.post(`${SERVER_URL}/api/login`, { email });
      setStep(2);
    } catch (err) {
      setError(err.response?.data?.error || 'خطا در ارتباط با سرور.');
    } finally {
      setLoading(false);
    }
  };

  const handleVerifyOtp = async (e) => {
    e.preventDefault();
    setError('');
    setLoading(true);
    try {
      const res = await axios.post(`${SERVER_URL}/api/verify`, { email, code: otp });
      if (res.data.success) {
        // ساخت آبجکت کاربر مشابه ساختار قبلی برنامه
        const userData = {
           ...res.data.user,
           id: `user-${Math.floor(Math.random() * 10000)}`,
           name: res.data.user.name || email.split('@')[0],
           avatarColor: 'bg-emerald-500'
        };
        onLogin(userData);
      }
    } catch (err) {
      setError(err.response?.data?.error || 'کد وارد شده اشتباه است.');
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className={`min-h-screen flex items-center justify-center p-4 font-sans transition-colors duration-300 ${themeClasses.bg}`} dir="rtl">
      
      {/* دکمه تغییر تم گوشه صفحه */}
      <button 
        onClick={() => setIsDarkMode(!isDarkMode)} 
        className="absolute top-6 left-6 p-2 rounded-xl bg-emerald-500/10 hover:bg-emerald-500/20 text-emerald-500 transition-all"
      >
        {isDarkMode ? <Sun size={20} /> : <Moon size={20} />}
      </button>

      <div className={`w-full max-w-md border rounded-3xl p-8 shadow-2xl relative overflow-hidden ${themeClasses.card}`}>
        
        {/* افکت نوری پس زمینه */}
        <div className="absolute top-0 right-0 w-32 h-32 bg-emerald-500/20 blur-[60px] rounded-full -mr-10 -mt-10"></div>
        
        <div className="text-center mb-8 relative z-10">
          <div className="w-16 h-16 bg-emerald-500/10 rounded-2xl flex items-center justify-center mx-auto mb-4 text-emerald-500">
             <ShieldCheck size={32} />
          </div>
          <h1 className="text-3xl font-bold text-emerald-500 mb-2 tracking-tight">گرین‌چت</h1>
          <p className={`${themeClasses.subText}`}>ورود به گرین چت </p>
        </div>

        {error && (
          <div className="mb-6 p-3 bg-red-500/10 border border-red-500/20 text-red-500 rounded-xl text-sm text-center font-medium animate-pulse">
            {error}
          </div>
        )}

        {step === 1 ? (
          <form onSubmit={handleSendEmail} className="space-y-5">
            <div className="relative group">
              <Mail className={`absolute right-3 top-3.5 transition-colors ${isDarkMode ? 'text-slate-500 group-focus-within:text-emerald-500' : 'text-slate-400 group-focus-within:text-emerald-600'}`} size={20} />
              <input
                type="email"
                placeholder="ایمیل سازمانی (@gmail.com)"
                className={`w-full rounded-xl py-3 pr-10 pl-4 focus:ring-2 focus:ring-emerald-500 focus:border-transparent outline-none transition-all ${themeClasses.input}`}
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                required
              />
            </div>
            <button
              type="submit"
              disabled={loading}
              className="w-full bg-emerald-600 hover:bg-emerald-700 text-white py-3.5 rounded-xl font-bold transition-all flex items-center justify-center shadow-lg shadow-emerald-500/20 active:scale-95"
            >
              {loading ? <Loader2 className="animate-spin" /> : 'دریافت کد تایید'}
            </button>
          </form>
        ) : (
          <form onSubmit={handleVerifyOtp} className="space-y-5 animate-fade-in-up">
            <div className="text-center mb-4">
               <span className={`${themeClasses.subText} text-sm`}>کد ارسال شده به {email}</span>
               <button type="button" onClick={() => setStep(1)} className="text-emerald-500 text-xs mr-2 hover:underline">ویرایش</button>
            </div>
            <div className="relative group">
              <Key className={`absolute right-3 top-3.5 transition-colors ${isDarkMode ? 'text-slate-500 group-focus-within:text-emerald-500' : 'text-slate-400 group-focus-within:text-emerald-600'}`} size={20} />
              <input
                type="text"
                placeholder="کد 6 رقمی"
                className={`w-full rounded-xl py-3 pr-10 pl-4 focus:ring-2 focus:ring-emerald-500 focus:border-transparent outline-none transition-all tracking-[0.5em] text-center font-bold text-lg ${themeClasses.input}`}
                value={otp}
                onChange={(e) => setOtp(e.target.value)}
                maxLength={6}
                required
                autoFocus
              />
            </div>
            <button
              type="submit"
              disabled={loading}
              className="w-full bg-emerald-600 hover:bg-emerald-700 text-white py-3.5 rounded-xl font-bold transition-all flex items-center justify-center shadow-lg shadow-emerald-500/20 active:scale-95"
            >
              {loading ? <Loader2 className="animate-spin" /> : 'ورود به حساب'}
            </button>
            <button 
              type="button" 
              onClick={() => setStep(1)}
              className={`w-full flex items-center justify-center py-2 text-sm transition-colors ${themeClasses.subText} hover:text-emerald-500`}
            >
              <ArrowLeft size={16} className="ml-1" /> بازگشت
            </button>
          </form>
        )}
      </div>
    </div>
  );
}