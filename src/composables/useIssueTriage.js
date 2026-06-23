// AI 自動派工接口（先做接口、暫不接 AI）。
//   設計目標：之後接「地端 AI 伺服器」時，只要實作 callLocalAI() 並把全域設定
//   ai_triage_enabled 設為 true，即可啟用，無需改動問題反饋流程其他程式。
//   資料安全：採地端 AI，不外送雲端。
import { useAuthStore } from '@/stores/auth'

export function useIssueTriage() {
  const auth = useAuthStore()
  // 由全域設定開關控制（system_settings.ai_triage_enabled；預設未設＝關閉）
  const isEnabled = () => !!auth.settings?.ai_triage_enabled

  // 對一筆問題進行自動判斷分類 + 派工建議。
  // 回傳 { enabled, category, suggestion, dispatch_target }
  async function triage(issue) {
    if (!isEnabled()) {
      return {
        enabled: false,
        category: null,
        dispatch_target: null,
        suggestion: '（AI 自動派工尚未啟用；接口已就緒，待接上地端 AI 後會自動判讀分類並建議派工對象）',
      }
    }
    // ── 之後接地端 AI 時，在此呼叫地端端點 ──
    // const r = await callLocalAI(issue)
    // return { enabled: true, category: r.category, dispatch_target: r.target, suggestion: r.summary }
    return {
      enabled: true,
      category: null,
      dispatch_target: null,
      suggestion: '（AI 已啟用，但尚未設定地端 AI 端點）',
    }
  }

  return { triage, isEnabled }
}
