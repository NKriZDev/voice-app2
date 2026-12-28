import React, { useState, useEffect, useRef } from 'react';
import { Smile, Send, Hash } from 'lucide-react';

export default function ChatArea({ 
  isDarkMode, currentChannel, messages, isConnected, onSendMessage 
}) {
  const [inputText, setInputText] = useState('');
  const chatEndRef = useRef(null);

  useEffect(() => {
    chatEndRef.current?.scrollIntoView({ behavior: 'smooth' });
  }, [messages]);

  const handleSubmit = (e) => {
    e.preventDefault();
    if (inputText.trim()) {
      onSendMessage(inputText);
      setInputText('');
    }
  };

  const themeClasses = {
    bg: isDarkMode ? 'bg-slate-950' : 'bg-slate-50',
    headerBg: isDarkMode ? 'bg-slate-900/90' : 'bg-white/80',
    sidebarBorder: isDarkMode ? 'border-slate-800' : 'border-slate-200',
    messageReceivedBg: isDarkMode ? 'bg-slate-800 text-slate-200 border-slate-700' : 'bg-white text-slate-700 border-slate-100',
    sidebarBg: isDarkMode ? 'bg-slate-950' : 'bg-white', // اصلاح شده برای قسمت فرم
    iconButton: isDarkMode ? 'text-slate-400 hover:bg-slate-700' : 'text-slate-400 hover:bg-slate-100',
  };

  return (
    <>
      <div className={`h-16 border-b ${themeClasses.sidebarBorder} flex items-center justify-between px-4 shadow-sm backdrop-blur-sm sticky top-0 transition-colors ${themeClasses.headerBg}`}>
          <div className="flex items-center">
            <Hash size={20} className="text-slate-400 ml-2" />
            <span className={`font-bold text-lg ${isDarkMode ? 'text-slate-200' : 'text-slate-700'}`}>{currentChannel}</span>
          </div>
      </div>

      <div className={`flex-1 overflow-y-auto p-4 space-y-6 ${themeClasses.bg}`}>
          {messages.filter(m => m.channel === currentChannel).length === 0 ? (
            <div className="h-full flex flex-col items-center justify-center opacity-50">
               <div className="w-20 h-20 bg-emerald-100 rounded-full flex items-center justify-center mb-4">
                  <Hash size={40} className="text-emerald-500" />
               </div>
               <h3 className={`text-xl font-bold ${isDarkMode ? 'text-slate-300' : 'text-slate-600'}`}>به کانال {currentChannel} خوش آمدید</h3>
               <p className="text-slate-400 mt-2">اولین پیام را بنویسید!</p>
            </div>
          ) : (
            messages.filter(m => m.channel === currentChannel).map((msg) => (
              <div key={msg.id} className={`flex ${msg.isMe ? 'flex-row-reverse' : ''} items-end group`}>
                <div className={`w-8 h-8 rounded-full flex-shrink-0 flex items-center justify-center text-xs font-bold shadow-sm ${msg.avatar} ${msg.isMe ? 'ml-2 mr-2' : 'ml-2'}`}>
                  {msg.user[0]}
                </div>
                <div className={`max-w-[75%] md:max-w-[60%]`}>
                  <div className={`flex items-baseline mb-1 ${msg.isMe ? 'flex-row-reverse' : ''}`}>
                      <span className={`text-sm font-bold mx-1 ${isDarkMode ? 'text-slate-300' : 'text-slate-700'}`}>{msg.user}</span>
                      <span className="text-xs text-slate-400">{msg.time}</span>
                  </div>
                  <div className={`px-4 py-2.5 rounded-2xl text-sm leading-relaxed shadow-sm border ${msg.isMe ? 'bg-gradient-to-br from-emerald-600 to-teal-600 text-white rounded-bl-none border-transparent' : `${themeClasses.messageReceivedBg} rounded-br-none`}`}>
                    {msg.text}
                  </div>
                </div>
              </div>
            ))
          )}
          <div ref={chatEndRef} />
      </div>

      <div className={`p-4 border-t ${themeClasses.sidebarBorder} ${themeClasses.sidebarBg}`}>
          <form 
            onSubmit={handleSubmit} 
            className={`flex items-center rounded-2xl px-2 py-2 transition-all shadow-inner ${isDarkMode ? 'bg-slate-800' : 'bg-slate-100'}`}
          >
            <button type="button" className={`p-2 rounded-full transition-all ${themeClasses.iconButton}`}>
               <Smile size={20} />
            </button>
            <input
              type="text"
              value={inputText}
              onChange={(e) => setInputText(e.target.value)}
              disabled={!isConnected}
              placeholder={isConnected ? `پیام دادن در #${currentChannel}` : 'در حال تلاش برای اتصال...'}
              className={`flex-1 bg-transparent border-none focus:ring-0 focus:outline-none px-3 ${isDarkMode ? 'text-slate-200 placeholder:text-slate-500' : 'text-slate-700 placeholder:text-slate-400'}`}
            />
            <button type="submit" disabled={!inputText.trim() || !isConnected} className={`p-2 rounded-xl transition-all duration-300 flex items-center justify-center ${inputText.trim() && isConnected ? 'bg-emerald-600 text-white shadow-lg shadow-emerald-500/20' : isDarkMode ? 'bg-slate-700 text-slate-500 cursor-not-allowed' : 'bg-slate-200 text-slate-400 cursor-not-allowed'}`}>
              <Send size={18} className={inputText.trim() ? 'mr-0.5' : ''} />
            </button>
          </form>
      </div>
    </>
  );
}