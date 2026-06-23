// 閒置自動登出（公用電腦資安需求）。預設秒數來自環境參數 idle_timeout_seconds（360）。
import { onMounted, onUnmounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import { useAuthStore } from '@/stores/auth'
import { useToast } from '@/composables/useToast'

export function useIdleTimeout() {
  const auth = useAuthStore()
  const router = useRouter()
  const toast = useToast()
  const remaining = ref(auth.idleTimeoutSeconds)
  let timer = null

  const events = ['mousemove', 'keydown', 'mousedown', 'scroll', 'touchstart']
  function resetCountdown() {
    remaining.value = auth.idleTimeoutSeconds
  }

  async function doLogout() {
    stop()
    await auth.logout()
    toast.warning('因閒置過久，已自動登出')
    router.push('/login')
  }

  function tick() {
    remaining.value -= 1
    if (remaining.value <= 0) doLogout()
  }

  function start() {
    resetCountdown()
    events.forEach((e) => window.addEventListener(e, resetCountdown, { passive: true }))
    timer = setInterval(tick, 1000)
  }

  function stop() {
    if (timer) clearInterval(timer)
    timer = null
    events.forEach((e) => window.removeEventListener(e, resetCountdown))
  }

  onMounted(start)
  onUnmounted(stop)

  return { remaining, resetCountdown }
}
