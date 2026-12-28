import React from 'react';
import { 
  Mic, MicOff, Headphones, VolumeX, Hash, Volume2, 
  Moon, Sun, ChevronLeft, WifiOff, RefreshCw 
} from 'lucide-react';

export default function Sidebar({
  sidebarOpen, setSidebarOpen, isConnected, isDarkMode, setIsDarkMode,
  channels, currentChannel, setCurrentChannel, isInVoice, toggleVoice,
  handleManualReconnect, currentUser, remoteUsers, isMuted, setIsMuted,
  isDeafened, setIsDeafened, currentVolume
}) {

  const themeClasses = {
    sidebarBorder: isDarkMode ? 'border-slate-800' : 'border-slate-200',
    itemHover: isDarkMode ? 'hover:bg-slate-800/50 text-slate-400 hover:text-slate-200' : 'hover:bg-slate-50/50 text-slate-500 hover:text-slate-700',
    iconButton: isDarkMode ? 'text-slate-400 hover:bg-slate-700' : 'text-slate-400 hover:bg-slate-100',
  };

  return (
    <div 
      className={`sidebar-glass ${sidebarOpen ? 'open' : ''}`}
      onMouseMove={(e) => {
         if (e.buttons === 1 && sidebarOpen && e.movementX > 3) setSidebarOpen(false);
      }}
    >
      <div 
        className="toggle-handle" 
        onClick={() => setSidebarOpen(!sidebarOpen)}
        title={sidebarOpen ? "بستن منو" : "باز کردن منو"}
      >
        <ChevronLeft />
      </div>

      <div className="flex-1 flex flex-col h-full overflow-hidden">
          <div className={`p-5 flex items-center justify-between border-b ${themeClasses.sidebarBorder}`}>
            <h1 className="font-bold text-xl text-emerald-500 tracking-tight">گرین‌چت</h1>
            <div className={`w-3 h-3 rounded-full shadow-[0_0_10px] transition-all duration-500 ${isConnected ? 'bg-emerald-400 shadow-[#34d399]' : 'bg-red-500 shadow-red-500 animate-pulse'}`}></div>
          </div>

          {!isConnected && (
              <div className="mx-3 mt-3 p-3 bg-red-500/10 border border-red-500/20 rounded-xl flex flex-col items-center animate-pulse">
                  <div className="flex items-center text-red-500 mb-2 text-sm font-bold">
                      <WifiOff size={16} className="ml-2" />
                      ارتباط با سرور قطع است
                  </div>
                  <button onClick={handleManualReconnect} className="flex items-center justify-center w-full py-1.5 bg-red-500 hover:bg-red-600 text-white text-xs rounded-lg transition-colors shadow-lg shadow-red-500/20 active:scale-95 transform">
                      <RefreshCw size={12} className="ml-1" />
                      تلاش مجدد
                  </button>
              </div>
          )}

          <div className="flex-1 overflow-y-auto p-3 space-y-6">
            <div>
                <h2 className={`text-xs font-bold px-2 mb-2 uppercase tracking-wider ${isDarkMode ? 'text-slate-500' : 'text-slate-400'}`}>کانال‌های متنی</h2>
                <div className="space-y-1">
                {channels.map((channel) => (
                    <button
                    key={channel}
                    onClick={() => setCurrentChannel(channel)}
                    className={`w-full flex items-center px-3 py-2 rounded-xl transition-all duration-200 ${
                        currentChannel === channel 
                        ? (isDarkMode ? 'bg-emerald-600/20 text-emerald-400 font-medium' : 'bg-emerald-100 text-emerald-700 font-medium')
                        : themeClasses.itemHover
                    }`}
                    >
                    <Hash size={18} className="ml-2 opacity-70" />
                    {channel}
                    </button>
                ))}
                </div>
            </div>

            <div>
                <h2 className={`text-xs font-bold px-2 mb-2 uppercase tracking-wider ${isDarkMode ? 'text-slate-500' : 'text-slate-400'}`}>کانال‌های صوتی</h2>
                <div className="space-y-1">
                <button 
                    onClick={toggleVoice}
                    disabled={!isConnected}
                    className={`w-full flex items-center justify-between px-3 py-3 rounded-xl transition-all duration-200 border ${
                    !isConnected 
                        ? 'opacity-50 cursor-not-allowed bg-slate-100/5 border-transparent grayscale' 
                        : isInVoice 
                            ? (isDarkMode ? 'bg-emerald-900/20 border-emerald-800 text-emerald-400' : 'bg-emerald-50 border-emerald-200 text-emerald-700')
                            : `border-transparent ${themeClasses.itemHover}`
                    }`}
                >
                    <div className="flex items-center">
                    {!isConnected ? <WifiOff size={18} className="ml-2 text-red-400"/> : <Volume2 size={18} className={`ml-2 ${isInVoice ? 'text-emerald-500' : ''}`} />}
                    <span>{isConnected ? 'لابی اصلی' : 'در انتظار اتصال...'}</span>
                    </div>
                </button>

                {isInVoice && (
                    <div className="mr-6 space-y-1 mt-1 animate-fade-in-down">
                        <div className={`flex items-center p-1.5 rounded-lg group ${isDarkMode ? 'hover:bg-slate-800' : 'hover:bg-slate-100'}`}>
                            <div className="relative">
                                <div className="w-6 h-6 rounded-full bg-emerald-500 flex items-center justify-center text-[10px] text-white font-bold ml-2 shadow-sm">
                                    {currentUser.name[0]}
                                </div>
                                {!isMuted && currentVolume > 10 && (
                                    <div className="absolute -inset-0.5 rounded-full border-2 border-emerald-500/50 animate-ping"></div>
                                )}
                            </div>
                            <div className="flex flex-col min-w-0">
                                <span className={`text-sm truncate font-medium ${isDarkMode ? 'text-slate-300 group-hover:text-white' : 'text-slate-700'}`}>
                                    {currentUser.name} <span className="text-xs opacity-50">(شما)</span>
                                </span>
                            </div>
                            {isMuted && <MicOff size={12} className="mr-auto text-red-400" />}
                        </div>

                        {remoteUsers.map((user) => (
                            <div key={user.id} className={`flex items-center p-1.5 rounded-lg group ${isDarkMode ? 'hover:bg-slate-800' : 'hover:bg-slate-100'}`}>
                                <div className="w-6 h-6 rounded-full bg-blue-500 flex items-center justify-center text-[10px] text-white font-bold ml-2 shadow-sm">
                                    {user.name[0] || '?'}
                                </div>
                                <span className={`text-sm truncate font-medium ${isDarkMode ? 'text-slate-400 group-hover:text-slate-200' : 'text-slate-600'}`}>
                                    {user.name}
                                </span>
                            </div>
                        ))}
                    </div>
                )}
                </div>
            </div>
          </div>

          <div className={`p-3 border-t ${themeClasses.sidebarBorder} bg-black/10`}>
            <div className={`p-2 rounded-xl shadow-sm flex items-center justify-between border border-white/5`}>
                <div className="flex items-center">
                <div className="w-9 h-9 rounded-full bg-gradient-to-tr from-sky-400 to-emerald-400 flex items-center justify-center text-white font-bold shadow-md">
                    {currentUser.name[0]}
                </div>
                <div className="mr-2 overflow-hidden">
                    <div className={`text-sm font-bold truncate ${isDarkMode ? 'text-slate-200' : 'text-slate-700'}`}>{currentUser.name}</div>
                    <div className="text-xs text-slate-400 truncate flex items-center gap-1">
                        {isConnected ? (
                            <> <span className="w-2 h-2 rounded-full bg-emerald-500"></span> <span className="text-emerald-500">آنلاین</span> </>
                        ) : (
                            <> <span className="w-2 h-2 rounded-full bg-red-500 animate-pulse"></span> <span className="text-red-500">آفلاین</span> </>
                        )}
                    </div>
                </div>
                </div>
                <div className="flex items-center gap-1">
                <button onClick={() => setIsDarkMode(!isDarkMode)} className={`p-1.5 rounded-lg transition-colors ${themeClasses.iconButton}`}>
                    {isDarkMode ? <Sun size={16} className="text-amber-400" /> : <Moon size={16} />}
                </button>
                <button onClick={() => setIsMuted(!isMuted)} className={`p-1.5 rounded-lg transition-colors ${isMuted ? 'text-red-500 bg-red-500/10' : themeClasses.iconButton}`}>
                    {isMuted ? <MicOff size={16} /> : <Mic size={16} />}
                </button>
                <button onClick={() => setIsDeafened(!isDeafened)} className={`p-1.5 rounded-lg transition-colors ${isDeafened ? 'text-red-500 bg-red-500/10' : themeClasses.iconButton}`}>
                    {isDeafened ? <VolumeX size={16} /> : <Headphones size={16} />}
                </button>
                </div>
            </div>
          </div>
      </div>
    </div>
  );
}