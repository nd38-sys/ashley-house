<script setup>
// 輕量首登導覽：四片暗幕圈出目標元件 + 彩色外框 + 說明卡。無外部套件、無巨大陰影（效能佳）。
// steps: [{ selector: '[data-tour="x"]' | null, title, text }]；selector 為 null 時全暗、卡片置中。
import { ref, computed, onMounted, onUnmounted, nextTick } from 'vue'

const props = defineProps({ steps: { type: Array, required: true } })
const emit = defineEmits(['done'])

const idx = ref(0)
const rect = ref(null)
const current = computed(() => props.steps[idx.value] || {})
const PAD = 6

function measure() {
  const sel = current.value.selector
  const el = sel ? document.querySelector(sel) : null
  if (el) {
    try { el.scrollIntoView({ block: 'center', inline: 'center' }) } catch (e) { /* ignore */ }
    const r = el.getBoundingClientRect()
    rect.value = { top: r.top, left: r.left, width: r.width, height: r.height }
  } else {
    rect.value = null
  }
}
function next() {
  if (idx.value < props.steps.length - 1) { idx.value++; nextTick(measure) }
  else finish()
}
function prev() { if (idx.value > 0) { idx.value--; nextTick(measure) } }
function finish() { emit('done') }
function onKey(e) { if (e.key === 'Escape') finish() }

onMounted(() => { nextTick(measure); window.addEventListener('resize', measure); window.addEventListener('keydown', onKey) })
onUnmounted(() => { window.removeEventListener('resize', measure); window.removeEventListener('keydown', onKey) })

// 四片暗幕（圈出 spotlight）
const masks = computed(() => {
  const r = rect.value
  if (!r) return null
  return {
    top: { left: '0', right: '0', top: '0', height: Math.max(0, r.top - PAD) + 'px' },
    bottom: { left: '0', right: '0', top: r.top + r.height + PAD + 'px', bottom: '0' },
    left: { top: r.top - PAD + 'px', left: '0', width: Math.max(0, r.left - PAD) + 'px', height: r.height + PAD * 2 + 'px' },
    right: { top: r.top - PAD + 'px', left: r.left + r.width + PAD + 'px', right: '0', height: r.height + PAD * 2 + 'px' },
  }
})
const spotStyle = computed(() => {
  const r = rect.value
  if (!r) return { display: 'none' }
  return { top: r.top - PAD + 'px', left: r.left - PAD + 'px', width: r.width + PAD * 2 + 'px', height: r.height + PAD * 2 + 'px' }
})
const tipStyle = computed(() => {
  const r = rect.value
  const W = 300
  if (!r) return { top: '50%', left: '50%', transform: 'translate(-50%,-50%)' }
  const left = Math.min(Math.max(r.left, 12), window.innerWidth - W - 12)
  const below = r.top + r.height + 12
  if (window.innerHeight - below > 200) return { top: below + 'px', left: left + 'px' }
  return { top: Math.max(12, r.top - 200) + 'px', left: left + 'px' }
})
</script>

<template>
  <div class="fixed inset-0 z-[100]">
    <!-- 暗幕：有目標→四片圈出；無目標→全暗 -->
    <template v-if="masks">
      <div class="absolute bg-black/60" :style="masks.top"></div>
      <div class="absolute bg-black/60" :style="masks.bottom"></div>
      <div class="absolute bg-black/60" :style="masks.left"></div>
      <div class="absolute bg-black/60" :style="masks.right"></div>
      <div class="pointer-events-none absolute rounded-xl ring-2 ring-primary transition-all duration-200" :style="spotStyle"></div>
    </template>
    <div v-else class="absolute inset-0 bg-black/60"></div>

    <!-- 說明卡 -->
    <div class="absolute w-[300px] rounded-xl border border-border bg-surface p-4 shadow-card" :style="tipStyle">
      <p class="mb-1 text-xs text-muted">導覽 {{ idx + 1 }} / {{ steps.length }}</p>
      <h3 class="mb-1 text-base font-semibold text-content">{{ current.title }}</h3>
      <p class="mb-3 text-sm text-muted">{{ current.text }}</p>
      <div class="flex items-center justify-between">
        <button class="text-xs text-muted hover:text-content" @click="finish">跳過</button>
        <div class="flex gap-2">
          <button v-if="idx > 0" class="btn-secondary !px-3 !py-1 text-xs" @click="prev">上一步</button>
          <button class="btn-primary !px-3 !py-1 text-xs" @click="next">
            {{ idx === steps.length - 1 ? '完成' : '下一步' }}
          </button>
        </div>
      </div>
    </div>
  </div>
</template>
