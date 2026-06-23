// 全域格式共用：各模組透過此 composable 取得統一的日期/數字/貨幣格式。
// 設定來源：system_settings.global_format（由「全域格式」頁編輯，透過 auth store 全站載入）。
import { computed } from 'vue'
import { useAuthStore } from '@/stores/auth'

const DEFAULTS = {
  date: { era: 'western', weekday: 'zh' },
  number: { thousands: true, currency: false, rounding: 'round' },
  axis: { direction: 'ltr' },
  voice: { lang: 'zh-TW' },
}

export function useFormat() {
  const auth = useAuthStore()
  const cfg = computed(() => {
    const g = auth.globalFormat || {}
    return {
      date: { ...DEFAULTS.date, ...(g.date || {}) },
      number: { ...DEFAULTS.number, ...(g.number || {}) },
      axis: { ...DEFAULTS.axis, ...(g.axis || {}) },
      voice: { ...DEFAULTS.voice, ...(g.voice || {}) },
    }
  })

  function fmtDate(d) {
    if (!d) return '—'
    const date = new Date(d)
    const c = cfg.value
    const locale = c.date.era === 'roc' ? 'zh-TW-u-ca-roc' : 'zh-TW'
    let s = date.toLocaleDateString(locale, { year: 'numeric', month: '2-digit', day: '2-digit' })
    if (c.date.weekday && c.date.weekday !== 'none') {
      s += ' ' + date.toLocaleDateString(c.date.weekday === 'en' ? 'en-US' : 'zh-TW', { weekday: 'long' })
    }
    return s
  }
  function fmtDateTime(d) {
    if (!d) return '—'
    return fmtDate(d) + ' ' + new Date(d).toLocaleTimeString('zh-TW', { hour12: false })
  }
  function fmtNumber(n) {
    if (n === null || n === undefined || n === '') return ''
    return Number(n).toLocaleString('en-US', {
      useGrouping: !!cfg.value.number.thousands,
      maximumFractionDigits: 20,
    })
  }
  function fmtCurrency(n) {
    return (cfg.value.number.currency ? '$' : '') + fmtNumber(n)
  }
  function roundNum(n, digits = 0) {
    const f = Math.pow(10, digits)
    const x = Number(n) * f
    return (cfg.value.number.rounding === 'floor' ? Math.floor(x) : Math.round(x)) / f
  }
  // 有效語言＝個人偏好優先、否則全域預設（個人語言設定改在「個人設定」頁）
  const voiceLang = computed(() => auth.language)

  return { config: cfg, fmtDate, fmtDateTime, fmtNumber, fmtCurrency, roundNum, voiceLang }
}
