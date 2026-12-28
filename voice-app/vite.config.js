import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

// https://vitejs.dev/config/
export default defineConfig({
  plugins: [react()],
  base: './', // این خط برای الکترون حیاتی است تا فایل‌ها را پیدا کند
})