import React from 'react'
import ReactDOM from 'react-dom/client'
import App from './App.jsx'
import './index.css' // اطمینان حاصل کنید که فایل استایل شما ایمپورت شده باشد
import { HashRouter } from 'react-router-dom'

ReactDOM.createRoot(document.getElementById('root')).render(
  <React.StrictMode>
    {/* استفاده از HashRouter به جای BrowserRouter برای جلوگیری از ارور مسیریابی در الکترون */}
    <HashRouter>
      <App />
    </HashRouter>
  </React.StrictMode>,
)