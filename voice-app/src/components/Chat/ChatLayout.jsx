import React, { useState, useEffect, useRef } from 'react';
import { 
  Mic, MicOff, Headphones, VolumeX, PhoneOff, Send, Hash, Volume2, 
  Smile, Moon, Sun, GripHorizontal, ChevronDown, ChevronLeft,
  Wifi, WifiOff, RefreshCw
} from 'lucide-react';
import io from 'socket.io-client';
import { Device } from 'mediasoup-client';

const SERVER_IP = 'http://91.212.174.194:8080'; // آدرس لوکال یا پابلیک

// کامپوننت کمکی پخش صدا
const AudioPlayer = ({ stream, isDeafened }) => {
  const audioRef = useRef(null);
  useEffect(() => {
    if (audioRef.current && stream) audioRef.current.srcObject = stream;
  }, [stream]);
  return <audio ref={audioRef} autoPlay playsInline controls={false} muted={isDeafened} />;
};

export default function ChatLayout({ user }) {
  // *** نکته مهم: اینجا همان کدهای App.jsx قبلی می‌آید ***
  // *** با این تفاوت که currentUser را از ورودی (user) می‌خوانید ***
  
  // به جای: 
  /* const [currentUser] = useState({
    id: `user-${Math.floor(Math.random() * 10000)}`,
    ...
  }); 
  */
  
  // بنویسید:
  const [currentUser] = useState(user);

  // ... بقیه متغیرهای State (messages, channels, sidebarOpen, ...) را اینجا کپی کنید ...
  // ... تمام توابع (useEffect ها, toggleVoice, joinVoice, ...) را اینجا کپی کنید ...

  // در قسمت Return (JSX):
  // ساختار دقیقا همان است، فقط اگر خواستید می‌توانید Sidebar را به یک فایل جدا ببرید
  // اما فعلا برای اینکه برنامه کار کند، کل JSX فایل App قبلی را اینجا قرار دهید.

  // ----------------------------------------------------
  // به دلیل محدودیت فضا، من فقط ساختار کلی را نشان می‌دهم.
  // شما باید محتویات App.jsx قبلی را داخل این تابع بریزید.
  // ----------------------------------------------------
  
  // یک نمونه کپی شده از متغیرهای اولیه برای جلوگیری از ارور در این مثال:
  const [sidebarOpen, setSidebarOpen] = useState(true);
  const [isConnected, setIsConnected] = useState(false);
  // ...

  return (
     <div className="flex h-screen font-sans overflow-hidden bg-slate-900 text-slate-200" dir="rtl">
        {/* اینجا JSX کامل برنامه را قرار دهید */}
        {/* مثلا: <Sidebar ... /> */}
        {/* و: <MainChat ... /> */}
        <div className="w-full h-full flex items-center justify-center">
            <h1 className="text-2xl text-emerald-500">خوش آمدید، {currentUser.name}</h1>
            {/* کل کدهای قبلی رندر اینجا می‌آیند */}
        </div>
     </div>
  );
}