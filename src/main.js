import { createApp } from 'vue'
import { createPinia } from 'pinia'
import './style.css'
import './theme/custom.css' // ★ 設計師自由樣式區（最後載入，覆蓋系統預設）
import App from './App.vue'
import router from './router'
import { BRAND } from '@/config/brand'

document.title = BRAND.appName // 瀏覽器分頁標題也跟著品牌設定

const app = createApp(App)
app.use(createPinia())
app.use(router)
app.mount('#app')
