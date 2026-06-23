<script setup>
import { ref, onMounted } from 'vue'
import Icon from '@/components/ui/Icon.vue'
import Modal from '@/components/ui/Modal.vue'
import { useDevHistory } from '@/composables/useDevHistory'
import { useToast } from '@/composables/useToast'
import { useConfirm } from '@/composables/useConfirm'

const { list, create, remove } = useDevHistory()
const toast = useToast()
const { confirm } = useConfirm()

const rows = ref([])
const loading = ref(true)
async function load() {
  loading.value = true
  try { rows.value = await list() } catch (e) { toast.error(e.message) } finally { loading.value = false }
}
onMounted(load)

const open = ref(false)
const form = ref({ title: '', event_date: '', category: '', tagsText: '', source_project: '', user_need: '', ai_action: '', tech_note: '' })
const saving = ref(false)
function openCreate() {
  const today = new Date().toISOString().slice(0, 10)
  form.value = { title: '', event_date: today, category: '', tagsText: '', source_project: '', user_need: '', ai_action: '', tech_note: '' }
  open.value = true
}
async function submit() {
  if (!form.value.title.trim()) { toast.error('請輸入標題'); return }
  saving.value = true
  try {
    const tags = form.value.tagsText.split(',').map((s) => s.trim()).filter(Boolean)
    const { tagsText, ...rest } = form.value
    await create({ ...rest, tags })
    toast.success('已新增歷程')
    open.value = false
    await load()
  } catch (e) { toast.error(e.message) } finally { saving.value = false }
}
async function del(row) {
  const ok = await confirm({ title: '刪除歷程', message: `確定刪除「${row.title}」？`, danger: true, confirmText: '刪除' })
  if (!ok) return
  try { await remove(row.id); toast.success('已刪除'); await load() } catch (e) { toast.error(e.message) }
}
</script>

<template>
  <div>
    <div class="mb-4 flex items-center justify-between">
      <div>
        <h1 class="page-title">開發歷程</h1>
        <p class="text-sm text-muted">由 AI 在每次重大改動後自動記錄；亦可手動補充。做為追溯依據與 AI 訓練語料。</p>
      </div>
      <button class="btn-primary" @click="openCreate"><Icon name="Plus" :size="16" /> 新增歷程</button>
    </div>

    <p v-if="loading" class="text-center text-muted">載入中…</p>
    <p v-else-if="!rows.length" class="card p-8 text-center text-muted">目前沒有開發歷程</p>
    <div v-else class="space-y-3">
      <div v-for="r in rows" :key="r.id" class="card p-4">
        <div class="flex items-start justify-between">
          <div>
            <div class="flex flex-wrap items-center gap-2">
              <span class="font-semibold text-content">{{ r.title }}</span>
              <span class="text-xs text-muted">{{ r.event_date }}</span>
              <span v-if="r.category" class="badge bg-primary/10 text-primary">{{ r.category }}</span>
              <span v-if="r.source_project" class="badge bg-surface-2 text-muted">{{ r.source_project }}</span>
            </div>
            <div v-if="r.tags?.length" class="mt-1 flex flex-wrap gap-1">
              <span v-for="t in r.tags" :key="t" class="badge bg-info/10 text-info">#{{ t }}</span>
            </div>
          </div>
          <button class="btn-ghost !px-2 !py-1 text-danger" @click="del(r)"><Icon name="Trash2" :size="16" /></button>
        </div>
        <div class="mt-2 grid gap-2 text-sm sm:grid-cols-3">
          <div v-if="r.user_need"><p class="text-xs font-semibold text-muted">使用者需求</p><p class="whitespace-pre-line text-content">{{ r.user_need }}</p></div>
          <div v-if="r.ai_action"><p class="text-xs font-semibold text-muted">AI/工程師動作</p><p class="whitespace-pre-line text-content">{{ r.ai_action }}</p></div>
          <div v-if="r.tech_note"><p class="text-xs font-semibold text-muted">技術備註</p><p class="whitespace-pre-line text-content">{{ r.tech_note }}</p></div>
        </div>
      </div>
    </div>

    <Modal v-model="open" title="新增開發歷程" size="lg">
      <div class="space-y-3">
        <div class="grid grid-cols-2 gap-3">
          <div><label class="label">標題</label><input v-model="form.title" class="input" /></div>
          <div><label class="label">日期</label><input v-model="form.event_date" type="date" class="input" /></div>
        </div>
        <div class="grid grid-cols-3 gap-3">
          <div><label class="label">分類</label><input v-model="form.category" class="input" /></div>
          <div><label class="label">標籤（逗號分隔）</label><input v-model="form.tagsText" class="input" /></div>
          <div><label class="label">來源專案</label><input v-model="form.source_project" class="input" /></div>
        </div>
        <div><label class="label">使用者需求</label><textarea v-model="form.user_need" rows="2" class="input"></textarea></div>
        <div><label class="label">AI/工程師動作</label><textarea v-model="form.ai_action" rows="2" class="input"></textarea></div>
        <div><label class="label">技術備註</label><textarea v-model="form.tech_note" rows="2" class="input"></textarea></div>
      </div>
      <template #footer>
        <button class="btn-secondary" @click="open = false">取消</button>
        <button class="btn-primary" :disabled="saving" @click="submit">新增</button>
      </template>
    </Modal>
  </div>
</template>
