import React from 'react';
import { Mic, PhoneOff, GripHorizontal, ChevronDown } from 'lucide-react';

export default function VoicePanel({ 
  position, isDragging, onMouseDown, audioDevices, selectedDeviceId, 
  setSelectedDeviceId, isMuted, setIsMuted, toggleVoice 
}) {
  return (
    <div 
      className="absolute z-30 bg-slate-800/95 backdrop-blur-md text-white p-3 rounded-2xl shadow-2xl w-72 border border-slate-700 animate-fade-in-up"
      style={{ left: position.x, top: position.y, cursor: isDragging ? 'grabbing' : 'default' }}
    >
        <div className="flex items-center justify-between mb-3 pb-2 border-b border-white/10 cursor-grab active:cursor-grabbing" onMouseDown={onMouseDown}>
            <div className="flex items-center pointer-events-none">
                <div className="w-2 h-2 bg-green-500 rounded-full animate-ping ml-2"></div>
                <span className="text-green-400 text-sm font-bold">متصل به صدا</span>
            </div>
            <GripHorizontal size={16} className="text-slate-400 hover:text-white transition-colors" />
        </div>
        
        <div className="mb-3 bg-black/20 rounded-lg p-1 flex items-center relative group">
            <Mic size={14} className="mr-2 text-slate-400 absolute right-2" />
            <select value={selectedDeviceId} onChange={(e) => setSelectedDeviceId(e.target.value)} className="w-full bg-transparent text-xs text-slate-300 border-none focus:ring-0 px-8 py-1 appearance-none cursor-pointer outline-none truncate">
              <option value="default">پیش‌فرض سیستم</option>
              {audioDevices.map(device => (
                <option key={device.deviceId} value={device.deviceId} className="bg-slate-800">{device.label}</option>
              ))}
            </select>
            <ChevronDown size={14} className="text-slate-400 absolute left-2 pointer-events-none" />
        </div>

        <div className="mt-3 grid grid-cols-2 gap-2">
            <button onClick={() => setIsMuted(!isMuted)} className={`py-2 rounded-xl text-sm font-bold transition-all flex items-center justify-center shadow-sm ${isMuted ? 'bg-red-500/20 text-red-400' : 'bg-white/10 hover:bg-white/20 text-white'}`}>
                {isMuted ? 'با صدا' : 'بی صدا'}
            </button>
            <button onClick={toggleVoice} className="bg-red-500 hover:bg-red-600 text-white py-2 rounded-xl text-sm font-bold flex items-center justify-center transition-all shadow-lg shadow-red-500/30">
                <PhoneOff size={16} className="ml-1" />
                قطع
            </button>
        </div>
    </div>
  );
}