<script setup>
import { ref, onMounted } from 'vue'
import Icon from '@/components/ui/Icon.vue'
import { useToast } from '@/composables/useToast'
import { useMenuOrder } from '@/composables/useMenuOrder'
import { buildOrderedGroups } from '@/config/modules'

const toast = useToast()
const { get: getMenuOrder, save: saveMenuOrder } = useMenuOrder()
const coreGroups = ref([])
const saving = ref(false)
const dragItem = ref(null)

async function load() {
  let stored = null
  try { stored = await getMenuOrder() } catch (e) { stored = null }
  coreGroups.value = buildOrderedGroups(stored)
}
onMounted(load)

function onItemDragStart(gi, ii) { dragItem.value = { gi, ii } }
function onItemDrop(gi, ii) {
  const d = dragItem.value
  dragItem.value = null
  if (!d || d.gi !== gi) return // 僅同群組內排序
  const arr = coreGroups.value[gi].items
  const [m] = arr.splice(d.ii, 1)
  arr.splice(ii, 0, m)
}
function moveGroup(gi, dir) {
  const ni = gi + dir
  if (ni < 0 || ni >= coreGroups.value.length) return
  const arr = coreGroups.value
  const [g] = arr.splice(gi, 1)
  arr.splice(ni, 0, g)
}
async function saveOrder() {
  saving.value = true
  try {
    const order = {
      groups: coreGroups.value.map((g) => g.name),
      items: Object.fromEntries(coreGroups.value.map((g) => [g.name, g.items.map((m) => m.key)])),
    }
    await saveMenuOrder(order)
    toast.success('選單順序已儲存（重新整理後生效）')
  } catch (e) {
    toast.error(e.message)
  } finally {
    saving.value = false
  }
}
</script>

<template>
  <div>
    <div class="mb-4">
      <h1 class="page-title">選單管理</h1>
      <p class="text-sm text-muted">
        調整側邊欄顯示順序：群組內可拖曳項目、用箭頭調整群組順序。只改顯示順序，不影響功能與權限；儲存後重新整理生效。
      </p>
    </div>

    <div class="card p-4">
      <div class="mb-3 flex items-center justify-between gap-3">
        <h2 class="section-title">核心選單順序</h2>
        <button class="btn-primary shrink-0" :disabled="saving" @click="saveOrder">
          <Icon name="Save" :size="16" /> 儲存順序
        </button>
      </div>
      <div class="grid gap-3 md:grid-cols-2">
        <div v-for="(g, gi) in coreGroups" :key="g.name" class="rounded-lg border border-border p-3">
          <div class="mb-2 flex items-center justify-between">
            <span class="text-sm font-semibold text-content">{{ g.name }}</span>
            <span class="flex gap-1">
              <button class="btn-ghost !p-1" :disabled="gi === 0" title="上移群組" @click="moveGroup(gi, -1)">
                <Icon name="ChevronUp" :size="16" />
              </button>
              <button class="btn-ghost !p-1" :disabled="gi === coreGroups.length - 1" title="下移群組" @click="moveGroup(gi, 1)">
                <Icon name="ChevronDown" :size="16" />
              </button>
            </span>
          </div>
          <ul class="space-y-1">
            <li
              v-for="(m, ii) in g.items"
              :key="m.key"
              draggable="true"
              class="flex cursor-grab items-center gap-2 rounded-lg border border-border bg-surface-2 px-2 py-1.5 text-sm active:cursor-grabbing"
              @dragstart="onItemDragStart(gi, ii)"
              @dragover.prevent
              @drop="onItemDrop(gi, ii)"
            >
              <Icon name="GripVertical" :size="14" class="text-muted" />
              <Icon :name="m.icon" :size="16" class="text-muted" />
              {{ m.label }}
            </li>
          </ul>
        </div>
      </div>
    </div>
  </div>
</template>
