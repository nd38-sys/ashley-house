<script setup>
import { ref, onMounted, computed } from 'vue'
import Icon from '@/components/ui/Icon.vue'
import Modal from '@/components/ui/Modal.vue'
import { useManual } from '@/composables/useManual'
import { MODULES } from '@/config/modules'
import { useAuthStore } from '@/stores/auth'
import { useToast } from '@/composables/useToast'
import { useConfirm } from '@/composables/useConfirm'

const { list, create, update, remove } = useManual()
const auth = useAuthStore()
const toast = useToast()
const { confirm } = useConfirm()

const rows = ref([])
const loading = ref(true)
const activeCategory = ref('')

// 依權限過濾：module_key 為空＝通用（人人可見）；否則需該模組的檢視權限
const visibleRows = computed(() =>
  rows.value.filter((r) => auth.isAdmin || !r.module_key || auth.canView(r.module_key))
)
const categories = computed(() => [...new Set(visibleRows.value.map((r) => r.category))])
const cases = computed(() => visibleRows.value.filter((r) => r.category === activeCategory.value))

const tipColor = {
  blue: 'border-info/40 bg-info/10 text-info',
  red: 'border-danger/40 bg-danger/10 text-danger',
  grey: 'border-border bg-surface-2 text-muted',
}
const tipIcon = { blue: 'Info', red: 'AlertTriangle', grey: 'HelpCircle' }

async function load() {
  loading.value = true
  try {
    rows.value = await list()
    if (!categories.value.includes(activeCategory.value)) activeCategory.value = categories.value[0] || ''
  } catch (e) { toast.error(e.message) } finally { loading.value = false }
}
onMounted(load)

// 編輯（admin）
const open = ref(false)
const editing = ref(null)
const form = ref({ category: '', role_tag: '', scenario: '', steps: '', tipsText: '', module_key: '' })
function openNew() {
  editing.value = null
  form.value = { category: activeCategory.value || '', role_tag: '', scenario: '', steps: '', tipsText: '', module_key: '' }
  open.value = true
}
function openEdit(c) {
  editing.value = c
  form.value = {
    category: c.category,
    role_tag: c.role_tag || '',
    scenario: c.scenario || '',
    steps: c.steps || '',
    tipsText: (c.tips || []).map((t) => `${t.type}: ${t.text}`).join('\n'),
    module_key: c.module_key || '',
  }
  open.value = true
}
function parseTips(text) {
  return text.split('\n').map((l) => l.trim()).filter(Boolean).map((l) => {
    const m = l.match(/^(blue|red|grey)\s*:\s*(.+)$/i)
    return m ? { type: m[1].toLowerCase(), text: m[2] } : { type: 'grey', text: l }
  })
}
async function submit() {
  if (!form.value.category.trim()) { toast.error('請輸入分類'); return }
  const payload = {
    category: form.value.category,
    role_tag: form.value.role_tag,
    scenario: form.value.scenario,
    steps: form.value.steps,
    tips: parseTips(form.value.tipsText),
    module_key: form.value.module_key || null,
  }
  try {
    if (editing.value) await update(editing.value.id, payload)
    else await create(payload)
    toast.success('已儲存')
    open.value = false
    await load()
  } catch (e) { toast.error(e.message) }
}
async function del(c) {
  const ok = await confirm({ title: '刪除案例', message: `確定刪除「${c.scenario || c.category}」？`, danger: true, confirmText: '刪除' })
  if (!ok) return
  try { await remove(c.id); toast.success('已刪除'); await load() } catch (e) { toast.error(e.message) }
}
</script>

<template>
  <div>
    <div class="mb-4 flex items-center justify-between">
      <div>
        <h1 class="page-title">使用手冊</h1>
        <p class="text-sm text-muted">案例式操作說明</p>
      </div>
      <button v-if="auth.isAdmin" class="btn-primary" @click="openNew"><Icon name="Plus" :size="16" /> 新增案例</button>
    </div>

    <div class="grid grid-cols-1 gap-4 lg:grid-cols-4">
      <!-- 分類 -->
      <div class="card p-3 lg:col-span-1">
        <p class="mb-2 text-sm font-semibold text-content">分類</p>
        <p v-if="!categories.length" class="text-sm text-muted">尚無內容</p>
        <button
          v-for="c in categories"
          :key="c"
          class="block w-full rounded px-3 py-2 text-left text-sm transition"
          :class="activeCategory === c ? 'bg-primary/10 text-primary' : 'text-content hover:bg-surface-2'"
          @click="activeCategory = c"
        >
          {{ c }}
        </button>
      </div>

      <!-- 案例 -->
      <div class="space-y-3 lg:col-span-3">
        <p v-if="loading" class="text-center text-muted">載入中…</p>
        <p v-else-if="!cases.length" class="card p-8 text-center text-muted">此分類尚無案例</p>
        <div v-for="c in cases" :key="c.id" class="card p-5">
          <div class="mb-2 flex items-start justify-between">
            <div class="flex items-center gap-2">
              <span v-if="c.role_tag" class="badge bg-primary/10 text-primary">{{ c.role_tag }}</span>
              <h3 class="font-semibold text-content">{{ c.scenario }}</h3>
            </div>
            <div v-if="auth.isAdmin" class="flex gap-1">
              <button class="btn-ghost !px-2 !py-1 text-xs" @click="openEdit(c)"><Icon name="Pencil" :size="14" /></button>
              <button class="btn-ghost !px-2 !py-1 text-xs text-danger" @click="del(c)"><Icon name="Trash2" :size="14" /></button>
            </div>
          </div>
          <pre v-if="c.steps" class="mb-3 whitespace-pre-wrap rounded bg-surface-2 p-3 text-sm text-content">{{ c.steps }}</pre>
          <div v-for="(t, i) in c.tips" :key="i" class="mb-2 flex items-start gap-2 rounded border px-3 py-2 text-sm" :class="tipColor[t.type] || tipColor.grey">
            <Icon :name="tipIcon[t.type] || 'HelpCircle'" :size="16" class="mt-0.5 shrink-0" />
            <span>{{ t.text }}</span>
          </div>
        </div>
      </div>
    </div>

    <Modal v-model="open" :title="editing ? '編輯案例' : '新增案例'" size="lg">
      <div class="space-y-3">
        <div class="grid grid-cols-2 gap-3">
          <div><label class="label">分類</label><input v-model="form.category" class="input" /></div>
          <div><label class="label">角色標籤</label><input v-model="form.role_tag" class="input" placeholder="如 MIS、護理師" /></div>
        </div>
        <div>
          <label class="label">對應模組（決定誰看得到；不選＝通用，人人可見）</label>
          <select v-model="form.module_key" class="input">
            <option value="">（通用，人人可見）</option>
            <option v-for="m in MODULES.filter((x) => x.key !== 'home')" :key="m.key" :value="m.key">{{ m.label }}</option>
          </select>
        </div>
        <div><label class="label">情境描述</label><input v-model="form.scenario" class="input" /></div>
        <div><label class="label">操作步驟（可含路徑代碼）</label><textarea v-model="form.steps" rows="5" class="input font-mono"></textarea></div>
        <div>
          <label class="label">三色提示（每行一則，格式 blue:/red:/grey: 開頭）</label>
          <textarea v-model="form.tipsText" rows="3" class="input" placeholder="blue: 提醒文字&#10;red: 警告文字&#10;grey: Q&A"></textarea>
        </div>
      </div>
      <template #footer>
        <button class="btn-secondary" @click="open = false">取消</button>
        <button class="btn-primary" @click="submit">儲存</button>
      </template>
    </Modal>
  </div>
</template>
