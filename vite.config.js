import { defineConfig } from 'vite'
import vue from '@vitejs/plugin-vue'
import { fileURLToPath, URL } from 'node:url'

// 子系統輕量模板的開發伺服器設定。
// 登入/帳號共用「母系統」的 Supabase（見 src/lib/supabase.js：本地會自動依主機推導後端網址）。
// 用 5174 埠，方便和母系統(5173)同時開著測試 SSO。
export default defineConfig({
  plugins: [vue()],
  resolve: {
    alias: {
      '@': fileURLToPath(new URL('./src', import.meta.url)),
    },
  },
  server: {
    port: 5174,
    host: true, // 監聽所有網卡（含區網），讓同網路的人連得到
    allowedHosts: true,
  },
})
