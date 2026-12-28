import React, { useState } from 'react';
// 1. حذف BrowserRouter از ایمپورت‌ها
import { Routes, Route, Navigate } from 'react-router-dom';
import Login from './components/Auth/Login';
import Dashboard from './components/Home/Dashboard';

export default function App() {
  const [user, setUser] = useState(null);
  const [isDarkMode, setIsDarkMode] = useState(true);

  return (
    // 2. حذف تگ <BrowserRouter> از اینجا
    <div className={isDarkMode ? 'dark' : ''}>
      <Routes>
        <Route 
          path="/login" 
          element={
            !user ? (
              <Login 
                onLogin={setUser} 
                isDarkMode={isDarkMode} 
                setIsDarkMode={setIsDarkMode} 
              />
            ) : (
              <Navigate to="/" />
            )
          } 
        />
        <Route 
          path="/" 
          element={
            user ? (
              <Dashboard 
                user={user} 
                isDarkMode={isDarkMode} 
                setIsDarkMode={setIsDarkMode} 
              />
            ) : (
              <Navigate to="/login" />
            )
          } 
        />
      </Routes>
    </div>
    // 3. حذف تگ بسته </BrowserRouter> از اینجا
  );
}