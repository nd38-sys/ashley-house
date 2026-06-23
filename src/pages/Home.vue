<script setup>
import { ref, computed } from 'vue'
import { useRouter } from 'vue-router'
import Icon from '@/components/ui/Icon.vue'
import { useAuthStore } from '@/stores/auth'
import { MODULES, GROUP_ORDER } from '@/config/modules'

const router = useRouter()
const auth = useAuthStore()

const DEPT_ICON = {
  我的功能: 'Sparkles',
  使用教學: 'BookOpen',
  系統開發: 'Code2',
  權限: 'KeyRound',
  系統設定: 'Settings',
}

const selected = ref(null) // 目前點進的分類；null = 總覽

// 依「角色權限」自動推導出本子系統可用的功能分類（從模組註冊表）
const departments = computed(() => {
  const groups = {}
  for (const m of MODULES) {
    if (m.key === 'home' || !m.group || !auth.canView(m.key)) continue
    if (!groups[m.group]) groups[m.group] = []
    groups[m.group].push({ key: m.key, label: m.label, icon: m.icon, path: m.path })
  }
  const rank = (n) => {
    const i = GROUP_ORDER.indexOf(n)
    return i < 0 ? 999 : i
  }
  return Object.keys(groups)
    .sort((a, b) => rank(a) - rank(b))
    .map((name) => ({ id: 'g:' + name, name, icon: DEPT_ICON[name] || 'LayoutGrid', items: groups[name] }))
})

const currentDept = computed(() => departments.value.find((d) => d.id === selected.value) || null)

function openDept(id) {
  selected.value = id
}
function back() {
  selected.value = null
}
function go(item) {
  if (item.path) router.push(item.path)
}
</script>

<template>
  <div>
    <div class="mb-6">
      <h1 class="text-2xl font-medium text-content">歡迎回來，{{ auth.name }}</h1>
      <p class="mt-1 text-sm text-muted">
        角色：{{ auth.roleName }}・員工編號：{{ auth.employeeNo }}<span v-if="auth.institutionName">・機構：{{ auth.institutionName }}</span>
      </p>
    </div>

    <template v-if="!currentDept">
      <div class="grid grid-cols-2 gap-4 sm:grid-cols-3 lg:grid-cols-4">
        <button
          v-for="d in departments"
          :key="d.id"
          class="card flex flex-col items-center gap-3 p-6 text-center transition hover:border-primary/50 hover:shadow-md"
          @click="openDept(d.id)"
        >
          <div class="flex h-16 w-16 items-center justify-center rounded-2xl bg-primary/10 text-content">
            <Icon :name="d.icon" :size="32" />
          </div>
          <span class="text-base font-semibold text-content">{{ d.name }}</span>
          <span class="text-xs text-muted">{{ d.items.length }} 項功能</span>
        </button>
      </div>
      <div v-if="!departments.length" class="card mt-4 p-8 text-center text-muted">
        目前沒有可用的功能，請聯絡 MIS（母系統）設定權限。
      </div>
    </template>

    <template v-else>
      <button class="btn-ghost mb-4" @click="back"><Icon name="ChevronLeft" :size="16" /> 返回</button>
      <div class="mb-4 flex items-center gap-3">
        <div class="flex h-11 w-11 items-center justify-center rounded-xl bg-primary/10 text-content">
          <Icon :name="currentDept.icon" :size="24" />
        </div>
        <h2 class="text-xl font-semibold text-content">{{ currentDept.name }}</h2>
      </div>
      <div class="grid grid-cols-2 gap-3 sm:grid-cols-3 lg:grid-cols-4">
        <button
          v-for="m in currentDept.items"
          :key="m.key"
          class="card flex flex-col items-start gap-3 p-4 text-left transition hover:border-primary/50 hover:shadow-md"
          @click="go(m)"
        >
          <div class="flex h-10 w-10 items-center justify-center rounded-lg bg-primary/10 text-content">
            <Icon :name="m.icon" :size="22" />
          </div>
          <span class="text-sm font-medium text-content">{{ m.label }}</span>
        </button>
      </div>
    </template>
  </div>
</template>
