<script setup>
import { ref, onMounted } from 'vue'
import Icon from '@/components/ui/Icon.vue'
import Modal from '@/components/ui/Modal.vue'
import { useDevTodos, TODO_PRIORITY } from '@/composables/useDevTodos'
import { useFormat } from '@/composables/useFormat'
import { useToast } from '@/composables/useToast'
import { useConfirm } from '@/composables/useConfirm'

const { list, create, update, remove } = useDevTodos()
const { fmtDateTime: fmt } = useFormat()
const toast = useToast()
const { confirm } = useConfirm()

const rows = ref([])
const loading = ref(true)
const prColor = { low: 'bg-muted/15 text-muted', medium: 'bg-info/15 text-info', high: 'bg-danger/15 text-danger' }
function prLabel(v) { return TODO_PRIORITY.find((p) => p.v === v)?.label || v }

async function load() {
  loading.value = true
  try { rows.value = await list() } catch (e) { toast.error(e.message) } finally { loading.value = false }
}
onMounted(load)

const open = ref(false)
const form = ref({ title: '', category: '', priority: 'medium', description: '' })
const saving = ref(false)
function openCreate() { form.value = { title: '', category: '', priority: 'medium', description: '' }; open.value = true }
async function submit() {
  if (!form.value.title.trim()) { toast.error('請輸入標題'); return }
  saving.value = true
  try { await create({ ...form.value }); toast.success('已新增代辦'); open.value = false; await load() }
  catch (e) { toast.error(e.message) } finally { saving.value = false }
}
async function toggle(row) {
  try { await update(row.id, { is_done: !row.is_done }); await load() } catch (e) { toast.error(e.message) }
}
async function del(row) {
  const ok = await confirm({ title: '刪除代辦', message: `確定刪除「${row.title}」？`, danger: true, confirmText: '刪除' })
  if (!ok) return
  try { await remove(row.id); toast.success('已刪除'); await load() } catch (e) { toast.error(e.message) }
}
// fmt 由 useFormat() 提供（全域格式）
</script>

<template>
  <div>
    <div class="mb-4 flex items-center justify-between">
      <div>
        <h1 class="page-title">代辦事項</h1>
        <p class="text-sm text-muted">開發團隊內部待辦清單，完成時自動記錄時間</p>
      </div>
      <button class="btn-primary" @click="openCreate"><Icon name="Plus" :size="16" /> 新增代辦</button>
    </div>

    <div class="space-y-2">
      <p v-if="loading" class="text-center text-muted">載入中…</p>
      <p v-else-if="!rows.length" class="card p-8 text-center text-muted">目前沒有代辦事項</p>
      <div v-for="r in rows" :key="r.id" class="card flex items-start gap-3 p-3">
        <button class="mt-0.5" @click="toggle(r)">
          <Icon :name="r.is_done ? 'CheckCircle2' : 'Circle'" :size="20" :class="r.is_done ? 'text-success' : 'text-muted'" />
        </button>
        <div class="flex-1">
          <div class="flex items-center gap-2">
            <span class="font-medium text-content" :class="{ 'line-through text-muted': r.is_done }">{{ r.title }}</span>
            <span class="badge" :class="prColor[r.priority]">{{ prLabel(r.priority) }}</span>
            <span v-if="r.category" class="badge bg-surface-2 text-muted">{{ r.category }}</span>
          </div>
          <p v-if="r.description" class="mt-1 whitespace-pre-line text-sm text-muted">{{ r.description }}</p>
          <p v-if="r.is_done && r.completed_at" class="mt-1 text-xs text-success">完成於 {{ fmt(r.completed_at) }}</p>
        </div>
        <button class="btn-ghost !px-2 !py-1 text-danger" @click="del(r)"><Icon name="Trash2" :size="16" /></button>
      </div>
    </div>

    <Modal v-model="open" title="新增代辦">
      <div class="space-y-3">
        <div><label class="label">標題</label><input v-model="form.title" class="input" /></div>
        <div class="grid grid-cols-2 gap-3">
          <div><label class="label">分類</label><input v-model="form.category" class="input" /></div>
          <div>
            <label class="label">優先度</label>
            <select v-model="form.priority" class="input">
              <option v-for="p in TODO_PRIORITY" :key="p.v" :value="p.v">{{ p.label }}</option>
            </select>
          </div>
        </div>
        <div><label class="label">描述</label><textarea v-model="form.description" rows="3" class="input"></textarea></div>
      </div>
      <template #footer>
        <button class="btn-secondary" @click="open = false">取消</button>
        <button class="btn-primary" :disabled="saving" @click="submit">新增</button>
      </template>
    </Modal>
  </div>
</template>
