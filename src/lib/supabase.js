// Supabase 前端客戶端（單例）。
// 只用 Publishable（anon）key；Secret key 絕不出現在前端（見 CLAUDE.md）。
import { createClient } from '@supabase/supabase-js'

// 後端網址：子系統的 Supabase 永遠是「母系統那一個」(遠端)，所以一律用 .env 的 VITE_SUPABASE_URL。
//   填法：母系統在區網時 → 填母系統電腦的 IP（例 http://192.168.x.x:54321）；
//         之後上雲端 → 改填雲端網址。一律以 .env 為準（不自動推導，否則會誤指到使用者自己的電腦）。
//   （只有完全沒設 VITE_SUPABASE_URL 時，才退而求其次依目前主機推導——僅供「子系統與母系統跑在同一台」測試。）
function resolveSupabaseUrl() {
  const envUrl = import.meta.env.VITE_SUPABASE_URL
  if (envUrl) return envUrl
  if (typeof window !== 'undefined') {
    return `${window.location.protocol}//${window.location.hostname}:54321`
  }
  return envUrl
}

const url = resolveSupabaseUrl()
const anonKey = import.meta.env.VITE_SUPABASE_ANON_KEY

if (!url || !anonKey) {
  // 給非技術使用者看的清楚提示
  console.error(
    '[設定缺失] 找不到 VITE_SUPABASE_URL 或 VITE_SUPABASE_ANON_KEY。請確認專案根目錄有 .env 檔。'
  )
}

export const supabase = createClient(url, anonKey, {
  auth: {
    persistSession: true,
    autoRefreshToken: true,
    detectSessionInUrl: false,
  },
})

// 員工編號 -> 固定假 Email（前端使用者只看到員工編號）
const DOMAIN = import.meta.env.VITE_FAKE_EMAIL_DOMAIN || 'aiai.local'
export function employeeToEmail(employeeNo) {
  return `${String(employeeNo).trim().toLowerCase()}@${DOMAIN}`
}

export const APP_VERSION = import.meta.env.VITE_APP_VERSION || '1.0.0'
