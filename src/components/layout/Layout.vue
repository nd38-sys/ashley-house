<script setup>
import { ref, computed, watch, onMounted, onUnmounted } from 'vue'
import AppHeader from './Header.vue'
import Sidebar from './Sidebar.vue'
import OnboardingTour from '@/components/ui/OnboardingTour.vue'
import { useIdleTimeout } from '@/composables/useIdleTimeout'
import { useAuthStore } from '@/stores/auth'

const sidebarOpen = ref(true) // 桌機：展開/收合
const mobileOpen = ref(false) // 手機：抽屜開關

const { remaining } = useIdleTimeout()
const auth = useAuthStore()

// 依「目前機構」套用主色：切換機構時整體配色也跟著變（機構未設則回退主題預設）
function applyAccent() {
  const a = auth.currentInstitution?.accent
  const root = document.documentElement
  if (a) {
    root.style.setProperty('--c-primary', a)
    root.style.setProperty('--c-sidebar-active', a)
  } else {
    root.style.removeProperty('--c-primary')
    root.style.removeProperty('--c-sidebar-active')
  }
}
watch(() => auth.currentInstitutionId, applyAccent)

// ── 新手導覽（首登一次；依環境參數開關；看過記在 accounts.tour_seen，認帳號、跨裝置）──
const showTour = ref(false)
const tourSteps = computed(() => {
  const steps = [
    { selector: '[data-tour="brand"]', title: '歡迎使用', text: '左上角是這套系統的名稱與標誌，整套操作都在這個畫面。' },
    { selector: '[data-tour="home"]', title: '首頁', text: '點「首頁」回主畫面；你有權限的功能會排成一格一格，點格子就能進去用。' },
    { selector: '[data-tour="search"]', title: '搜尋功能', text: '要找功能就在這裡打字（或按 Ctrl+F）快速跳到。' },
  ]
  if (auth.institutions.length > 1)
    steps.push({ selector: '[data-tour="inst"]', title: '切換機構', text: '屬於多個單位時，從這裡切換目前所在機構，名稱與配色會跟著換。' })
  steps.push({ selector: '[data-tour="user"]', title: '個人設定', text: '點右上角頭像：可改密碼、選日夜模式與語言、登出。' })
  steps.push({ selector: null, title: '需要幫忙？', text: '操作不會時看左側「使用手冊」；遇到問題從「問題反饋」回報。本導覽看過一次後就不再自動跳出，想重看可到「個人設定」。' })
  return steps
})
function endTour() {
  showTour.value = false
  auth.markTourSeen().catch(() => {}) // 認帳號：記在 accounts.tour_seen（跨裝置只跳一次）
}
function replayTour() { showTour.value = true }

onMounted(() => {
  applyAccent()
  if (auth.onboardingEnabled && auth.account && !auth.account.tour_seen) {
    setTimeout(() => { showTour.value = true }, 600)
  }
  window.addEventListener('aiai:replay-tour', replayTour)
})
onUnmounted(() => {
  document.documentElement.style.removeProperty('--c-primary')
  document.documentElement.style.removeProperty('--c-sidebar-active')
  window.removeEventListener('aiai:replay-tour', replayTour)
})

function toggleSidebar() {
  if (window.innerWidth < 1024) mobileOpen.value = !mobileOpen.value
  else sidebarOpen.value = !sidebarOpen.value
}
</script>

<template>
  <div class="flex h-full flex-col bg-page">
    <AppHeader :idle-remaining="remaining" @toggle-sidebar="toggleSidebar" />
    <div class="flex flex-1 overflow-hidden">
      <Sidebar
        :open="sidebarOpen"
        :mobile-open="mobileOpen"
        @close-mobile="mobileOpen = false"
      />
      <main class="flex-1 overflow-y-auto p-5">
        <div class="p-[30px] bg-surface-2 rounded-xl">
          <RouterView />
        </div>
      </main>
    </div>
    <OnboardingTour v-if="showTour" :steps="tourSteps" @done="endTour" />
  </div>
</template>
