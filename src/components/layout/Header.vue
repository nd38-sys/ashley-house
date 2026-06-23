<script setup>
import { ref, computed, onMounted, onUnmounted } from 'vue'
import { useRouter } from 'vue-router'
import Icon from '@/components/ui/Icon.vue'
import { useAuthStore } from '@/stores/auth'
import { useTheme } from '@/composables/useTheme'
import { useToast } from '@/composables/useToast'
import { MODULES } from '@/config/modules'
import { BRAND } from '@/config/brand'

const props = defineProps({ idleRemaining: { type: Number, default: 0 } })
const emit = defineEmits(['toggle-sidebar'])

const router = useRouter()
const auth = useAuthStore()
const { isDark, toggle } = useTheme()
const toast = useToast()

// ---- 全站搜尋（快速跳轉，含 Ctrl+F） ----
const searchInput = ref(null)
const query = ref('')
const searchOpen = ref(false)
const results = computed(() => {
  const q = query.value.trim()
  return MODULES.filter(
    (m) => m.key !== 'home' && auth.canView(m.key) && (q === '' || m.label.includes(q))
  ).slice(0, 8)
})
function go(path) {
  searchOpen.value = false
  query.value = ''
  router.push(path)
}
function onEnter() {
  if (results.value.length) go(results.value[0].path)
}
function onKey(e) {
  if ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === 'f') {
    e.preventDefault()
    searchInput.value?.focus()
    searchOpen.value = true
  }
}
onMounted(() => window.addEventListener('keydown', onKey))
onUnmounted(() => window.removeEventListener('keydown', onKey))

// ---- 通知 / 人頭下拉 ----
const bellOpen = ref(false)
const userOpen = ref(false)
const instOpen = ref(false)
function closeAll() {
  bellOpen.value = false
  userOpen.value = false
  instOpen.value = false
  searchOpen.value = false
}
async function pickInstitution(id) {
  instOpen.value = false
  if (id === auth.currentInstitutionId) return
  try {
    await auth.switchInstitution(id)
    toast.success(`已切換到「${auth.institutionName}」`)
  } catch (e) {
    toast.error(e.message || '切換機構失敗')
  }
}

async function logout() {
  await auth.logout()
  router.push('/login')
}

// 閒置倒數文字 mm:ss
const idleText = computed(() => {
  const s = Math.max(0, props.idleRemaining)
  return `${Math.floor(s / 60)}:${String(s % 60).padStart(2, '0')}`
})
</script>

<template>
  <header
    class="relative z-30 flex h-[72px] shrink-0 items-center gap-3 bg-surface px-4 sm:px-6"
  >
    <!-- 左：收合鈕 + Logo + 系統名稱 -->
    <button class="btn-ghost !px-2 -ml-2.5" title="收合側邊欄" @click="emit('toggle-sidebar')">
      <Icon name="PanelLeft" :size="20" />
    </button>
    <div class="flex items-center gap-2" data-tour="brand">
      <img :src="auth.currentInstitution?.logo || BRAND.logo" :alt="BRAND.shortName" class="h-8 w-8" />
      <span class="hidden text-base font-semibold text-content sm:inline">{{ auth.currentInstitution?.app_name || BRAND.appName }}</span>
    </div>

    <!-- 中：搜尋框 -->
    <div class="relative mx-auto w-full max-w-md" data-tour="search">
      <div class="relative">
        <span class="pointer-events-none absolute left-3 top-1/2 -translate-y-1/2 text-muted">
          <Icon name="Search" :size="16" />
        </span>
        <input
          ref="searchInput"
          v-model="query"
          class="input rounded-full border-transparent bg-surface-2 pl-9 pr-12"
          placeholder="搜尋功能…"
          @focus="searchOpen = true"
          @keydown.enter="onEnter"
          @keydown.esc="searchOpen = false"
        />
        <kbd
          class="pointer-events-none absolute right-2 top-1/2 hidden -translate-y-1/2 rounded border border-border bg-surface-2 px-1.5 py-0.5 text-[10px] text-muted sm:block"
        >
          Ctrl+F
        </kbd>
      </div>
      <div
        v-if="searchOpen && results.length"
        class="absolute mt-1 w-full overflow-hidden rounded-lg border border-border bg-surface py-1 shadow-card"
      >
        <button
          v-for="r in results"
          :key="r.key"
          class="flex w-full items-center gap-2 px-3 py-2 text-left text-sm text-content hover:bg-surface-2"
          @click="go(r.path)"
        >
          <Icon :name="r.icon" :size="16" class="text-muted" />
          {{ r.label }}
        </button>
      </div>
    </div>

    <!-- 右：切換機構 / 日夜 / 通知 / 人頭 / 閒置倒數 -->
    <div class="flex items-center gap-1">
      <!-- 切換機構（屬於多個機構時才顯示） -->
      <div v-if="auth.institutions.length > 1" class="relative">
        <button
          class="btn-ghost flex items-center gap-1 !px-2"
          title="切換機構"
          data-tour="inst"
          @click="instOpen = !instOpen; bellOpen = false; userOpen = false; searchOpen = false"
        >
          <Icon name="Building2" :size="18" />
          <span class="hidden max-w-[110px] truncate text-sm text-content md:inline">{{ auth.institutionName }}</span>
          <Icon name="ChevronDown" :size="14" class="text-muted" />
        </button>
        <div
          v-if="instOpen"
          class="absolute right-0 mt-1 w-56 overflow-hidden rounded-lg border border-border bg-surface py-1 shadow-card"
        >
          <p class="px-3 py-1.5 text-xs text-muted">切換機構</p>
          <button
            v-for="i in auth.institutions"
            :key="i.id"
            class="flex w-full items-center justify-between px-3 py-2 text-left text-sm hover:bg-surface-2"
            :class="i.id === auth.currentInstitutionId ? 'font-medium text-primary' : 'text-content'"
            @click="pickInstitution(i.id)"
          >
            <span class="flex items-center gap-2"><Icon name="Building2" :size="14" /> {{ i.name }}</span>
            <Icon v-if="i.id === auth.currentInstitutionId" name="Check" :size="14" />
          </button>
        </div>
      </div>

      <button class="btn-ghost !px-2" :title="isDark ? '切換日間' : '切換夜間'" @click="toggle">
        <Icon :name="isDark ? 'Sun' : 'Moon'" :size="20" />
      </button>

      <!-- 通知鈴鐺 -->
      <div class="relative">
        <button
          class="btn-ghost !px-2"
          title="通知"
          @click="bellOpen = !bellOpen; userOpen = false; searchOpen = false"
        >
          <Icon name="Bell" :size="20" />
        </button>
        <div
          v-if="bellOpen"
          class="absolute right-0 mt-1 w-72 rounded-lg border border-border bg-surface p-4 shadow-card"
        >
          <p class="mb-2 text-sm font-semibold text-content">通知中心</p>
          <p class="text-sm text-muted">目前沒有新通知。</p>
        </div>
      </div>

      <!-- 人頭下拉 -->
      <div class="relative">
        <button
          class="flex items-center gap-2 rounded px-2 py-1 hover:bg-surface-2"
          data-tour="user"
          @click="userOpen = !userOpen; bellOpen = false; searchOpen = false"
        >
          <div
            class="flex h-8 w-8 items-center justify-center rounded-full bg-primary text-sm font-medium text-white"
          >
            {{ (auth.name || '?').slice(0, 1) }}
          </div>
          <span class="hidden text-sm text-content sm:inline">{{ auth.name }}</span>
          <Icon name="ChevronDown" :size="16" class="hidden text-muted sm:inline" />
        </button>
        <div
          v-if="userOpen"
          class="absolute right-0 mt-1 w-48 overflow-hidden rounded-lg border border-border bg-surface py-1 shadow-card"
        >
          <div class="border-b border-border px-3 py-2">
            <p class="text-sm font-medium text-content">{{ auth.name }}</p>
            <p class="text-xs text-muted">{{ auth.employeeNo }}・{{ auth.roleName }}</p>
          </div>
          <button
            class="flex w-full items-center gap-2 px-3 py-2 text-left text-sm text-content hover:bg-surface-2"
            @click="userOpen = false; router.push('/dashboard/personal-settings')"
          >
            <Icon name="UserCog" :size="16" /> 個人設定
          </button>
          <button
            class="flex w-full items-center gap-2 px-3 py-2 text-left text-sm text-danger hover:bg-surface-2"
            @click="logout"
          >
            <Icon name="LogOut" :size="16" /> 登出
          </button>
        </div>
      </div>

      <!-- 閒置倒數 -->
      <div
        class="ml-1 hidden items-center gap-1 rounded-full border border-border px-2 py-1 text-xs sm:flex"
        :class="idleRemaining <= 30 ? 'text-danger' : 'text-muted'"
        title="閒置自動登出倒數"
      >
        <Icon name="Clock" :size="14" />
        {{ idleText }}
      </div>
    </div>

    <!-- 點擊空白關閉下拉 -->
    <div v-if="bellOpen || userOpen || instOpen || searchOpen" class="fixed inset-0 z-[-1]" @click="closeAll" />
  </header>
</template>
