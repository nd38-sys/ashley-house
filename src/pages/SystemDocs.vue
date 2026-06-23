<script setup>
import { ref, onMounted, computed } from 'vue'
import Icon from '@/components/ui/Icon.vue'
import Modal from '@/components/ui/Modal.vue'
import { useSystemDocs, DB_TABLES } from '@/composables/useSystemDocs'
import { MODULES } from '@/config/modules'
import { APP_VERSION } from '@/lib/supabase'
import { useToast } from '@/composables/useToast'
import { useConfirm } from '@/composables/useConfirm'
import { useAuthStore } from '@/stores/auth'

const { list, create, update, remove } = useSystemDocs()
const auth = useAuthStore()
const toast = useToast()
const { confirm } = useConfirm()

const rows = ref([])
const loading = ref(true)
const grouped = computed(() => {
  const g = {}
  rows.value.forEach((r) => {
    if (!g[r.section]) g[r.section] = []
    g[r.section].push(r)
  })
  return g
})

async function load() {
  loading.value = true
  try { rows.value = await list() } catch (e) { toast.error(e.message) } finally { loading.value = false }
}
onMounted(load)

// 編輯
const open = ref(false)
const editing = ref(null)
const form = ref({ section: '', title: '', content: '', sort_order: 0 })
function openNew() { editing.value = null; form.value = { section: '', title: '', content: '', sort_order: 0 }; open.value = true }
function openEdit(d) { editing.value = d; form.value = { section: d.section, title: d.title, content: d.content || '', sort_order: d.sort_order }; open.value = true }
async function submit() {
  if (!form.value.section.trim() || !form.value.title.trim()) { toast.error('請輸入章節與標題'); return }
  try {
    if (editing.value) await update(editing.value.id, { ...form.value })
    else await create({ ...form.value })
    toast.success('已儲存')
    open.value = false
    await load()
  } catch (e) { toast.error(e.message) }
}
async function del(d) {
  const ok = await confirm({ title: '刪除文件', message: `確定刪除「${d.title}」？`, danger: true, confirmText: '刪除' })
  if (!ok) return
  try { await remove(d.id); toast.success('已刪除'); await load() } catch (e) { toast.error(e.message) }
}

// 匯出 JSON
function exportJSON() {
  const payload = {
    system: '愛愛院共用空系統',
    app_version: APP_VERSION,
    routes: MODULES.map((m) => ({ key: m.key, label: m.label, path: m.path, access: m.access })),
    tables: DB_TABLES,
    docs: rows.value.map((r) => ({ section: r.section, title: r.title, content: r.content })),
  }
  const date = new Date().toISOString().slice(0, 10)
  const blob = new Blob([JSON.stringify(payload, null, 2)], { type: 'application/json' })
  const a = document.createElement('a')
  a.href = URL.createObjectURL(blob)
  a.download = `系統文件_${date}.json`
  a.click()
  toast.success('已匯出 JSON')
}
</script>

<template>
  <div>
    <div class="mb-4 flex items-center justify-between">
      <div>
        <h1 class="page-title">系統文件</h1>
        <p class="text-sm text-muted">給開發者與 AI 看的技術文件（路由、資料表、業務規則…）</p>
      </div>
      <div class="flex gap-2">
        <button class="btn-secondary" @click="exportJSON"><Icon name="FileJson" :size="16" /> 匯出 JSON</button>
        <button v-if="auth.can('system-docs','create')" class="btn-primary" @click="openNew"><Icon name="Plus" :size="16" /> 新增文件</button>
      </div>
    </div>

    <p v-if="loading" class="text-center text-muted">載入中…</p>
    <div v-else class="space-y-5">
      <div v-for="(docs, section) in grouped" :key="section">
        <h2 class="mb-2 text-sm font-semibold uppercase tracking-wider text-muted">{{ section }}</h2>
        <div class="space-y-2">
          <div v-for="d in docs" :key="d.id" class="card p-4">
            <div class="flex items-start justify-between">
              <h3 class="font-semibold text-content">{{ d.title }}</h3>
              <div class="flex gap-1">
                <button v-if="auth.can('system-docs','edit')" class="btn-ghost !px-2 !py-1 text-xs" @click="openEdit(d)"><Icon name="Pencil" :size="14" /></button>
                <button v-if="auth.can('system-docs','delete')" class="btn-ghost !px-2 !py-1 text-xs text-danger" @click="del(d)"><Icon name="Trash2" :size="14" /></button>
              </div>
            </div>
            <pre v-if="d.content" class="mt-2 whitespace-pre-wrap text-sm text-muted">{{ d.content }}</pre>
          </div>
        </div>
      </div>
      <p v-if="!rows.length" class="card p-8 text-center text-muted">尚無系統文件</p>
    </div>

    <Modal v-model="open" :title="editing ? '編輯文件' : '新增文件'" size="lg">
      <div class="space-y-3">
        <div class="grid grid-cols-3 gap-3">
          <div><label class="label">章節</label><input v-model="form.section" class="input" placeholder="路由 / 資料表 / 業務規則…" /></div>
          <div class="col-span-2"><label class="label">標題</label><input v-model="form.title" class="input" /></div>
        </div>
        <div><label class="label">內容</label><textarea v-model="form.content" rows="8" class="input font-mono"></textarea></div>
        <div><label class="label">排序</label><input v-model.number="form.sort_order" type="number" class="input max-w-[120px]" /></div>
      </div>
      <template #footer>
        <button class="btn-secondary" @click="open = false">取消</button>
        <button class="btn-primary" @click="submit">儲存</button>
      </template>
    </Modal>
  </div>
</template>
