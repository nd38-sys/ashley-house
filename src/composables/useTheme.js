// 日夜模式機制：在 <html> 切換 .dark。
// 偏好來源：登入者帳號的 theme_preference；未登入時用 localStorage。
import { ref, watch } from 'vue'
import { useAuthStore } from '@/stores/auth'

const isDark = ref(document.documentElement.classList.contains('dark'))
let initialized = false

function computeDark(pref) {
  return (
    pref === 'dark' ||
    (pref === 'system' && window.matchMedia('(prefers-color-scheme: dark)').matches)
  )
}

function apply(pref) {
  const p = pref || localStorage.getItem('theme-preference') || 'system'
  const dark = computeDark(p)
  document.documentElement.classList.toggle('dark', dark)
  isDark.value = dark
}

export function useTheme() {
  const auth = useAuthStore()

  function setPreference(pref) {
    localStorage.setItem('theme-preference', pref)
    apply(pref)
  }

  // 點右上角切換鈕：日↔夜，並（若已登入）存回帳號偏好
  async function toggle() {
    const next = isDark.value ? 'light' : 'dark'
    setPreference(next)
    if (auth.isLoggedIn) {
      try {
        await auth.setThemePreference(next)
      } catch (e) {
        /* 忽略：本機已切換 */
      }
    }
  }

  if (!initialized) {
    initialized = true
    apply()
    window
      .matchMedia('(prefers-color-scheme: dark)')
      .addEventListener('change', () => {
        const p = localStorage.getItem('theme-preference') || 'system'
        if (p === 'system') apply('system')
      })
    // 帳號偏好載入或變更時套用
    watch(
      () => auth.account?.theme_preference,
      (pref) => {
        if (pref) setPreference(pref)
      }
    )
  }

  return { isDark, apply, setPreference, toggle }
}
