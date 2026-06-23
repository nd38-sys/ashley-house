<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import Icon from '@/components/ui/Icon.vue'
import { useAuthStore } from '@/stores/auth'
import { MODULES, buildOrderedGroups } from '@/config/modules'
import { useMenuOrder } from '@/composables/useMenuOrder'
import { APP_VERSION } from '@/lib/supabase'

const props = defineProps({
  open: { type: Boolean, default: true },
  mobileOpen: { type: Boolean, default: false },
})
const emit = defineEmits(['close-mobile'])

const route = useRoute()
const router = useRouter()
const auth = useAuthStore()

const { get: getMenuOrder } = useMenuOrder()
const menuOrder = ref(null)
const home = MODULES.find((m) => m.key === 'home')
// 依「選單管理」儲存的順序分組顯示（沒設過就用預設順序）；不含母系統的動態外掛選單
const groups = computed(() =>
  buildOrderedGroups(menuOrder.value)
    .map((g) => ({ name: g.name, items: g.items.filter((m) => auth.canView(m.key)) }))
    .filter((g) => g.items.length)
)
onMounted(async () => {
  try { menuOrder.value = await getMenuOrder() } catch (e) { menuOrder.value = null }
})

function isActive(path) {
  return route.path === path
}
function navStatic(path) {
  router.push(path)
  emit('close-mobile')
}
</script>

<template>
  <!-- 手機遮罩 -->
  <div
    v-if="mobileOpen"
    class="fixed inset-0 z-30 bg-black/40 lg:hidden"
    @click="emit('close-mobile')"
  />

  <aside
    class="z-40 flex shrink-0 flex-col bg-sidebar-bg transition-all duration-200"
    :class="[
      open ? 'w-60' : 'w-16',
      'fixed inset-y-0 left-0 lg:static lg:translate-x-0',
      mobileOpen ? 'translate-x-0' : '-translate-x-full',
    ]"
  >
    <nav class="flex-1 overflow-y-auto px-2 py-3 no-scrollbar">
      <!-- 首頁 -->
      <button
        data-tour="home"
        class="my-1 flex h-[46px] w-full items-center gap-3 rounded-2xl text-sm font-medium transition"
        :class="[
          isActive(home.path)
            ? 'bg-secondary font-medium text-content'
            : 'text-sidebar-content hover:bg-surface-2',
          open ? 'px-3.5' : 'justify-center',
        ]"
        :title="home.label"
        @click="navStatic(home.path)"
      >
        <Icon :name="home.icon" :size="20" class="shrink-0" />
        <span v-if="open">{{ home.label }}</span>
      </button>

      <!-- 各分組（子系統自己的功能） -->
      <div v-for="g in groups" :key="g.name" class="mt-3">
        <p v-if="open" class="px-3 pb-1 text-xs font-semibold uppercase tracking-wider text-muted">
          {{ g.name }}
        </p>
        <button
          v-for="m in g.items"
          :key="m.key"
          class="my-1 flex h-[46px] w-full items-center gap-3 rounded-2xl text-sm transition"
          :class="[
            isActive(m.path)
              ? 'bg-secondary font-medium text-content'
              : 'text-sidebar-content hover:bg-surface-2',
            open ? 'px-3.5' : 'justify-center',
          ]"
          :title="m.label"
          @click="navStatic(m.path)"
        >
          <Icon :name="m.icon" :size="20" class="shrink-0" />
          <span v-if="open">{{ m.label }}</span>
        </button>
      </div>
    </nav>

    <!-- 底部：版本號 -->
    <div class="border-t border-border px-3 py-3 text-xs text-muted">
      <span v-if="open">版本 v{{ APP_VERSION }}</span>
      <span v-else>v{{ APP_VERSION }}</span>
    </div>
  </aside>
</template>
