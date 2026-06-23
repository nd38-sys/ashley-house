<script setup>
import { ref, onMounted, computed } from 'vue'
import Icon from '@/components/ui/Icon.vue'
import Modal from '@/components/ui/Modal.vue'
import { useIssueReports, IR_SEVERITY, IR_STATUS, IR_CATEGORY, categoryLabel } from '@/composables/useIssueReports'
import { useIssueTriage } from '@/composables/useIssueTriage'
import { useUpload } from '@/composables/useUpload'
import { useAuthStore } from '@/stores/auth'
import { useToast } from '@/composables/useToast'
import { useConfirm } from '@/composables/useConfirm'

const { list, create, update, remove, computeStats } = useIssueReports()
const { triage } = useIssueTriage()
const { uploadMany } = useUpload()
const auth = useAuthStore()
const toast = useToast()
const { confirm } = useConfirm()

const rows = ref([])
const loading = ref(true)
const stats = computed(() => computeStats(rows.value))

function sevLabel(v) { return IR_SEVERITY.find((s) => s.v === v)?.label || v }
function statLabel(v) { return IR_STATUS.find((s) => s.v === v)?.label || v }
const sevColor = { low: 'bg-muted/15 text-muted', medium: 'bg-info/15 text-info', high: 'bg-warning/15 text-warning', urgent: 'bg-danger/15 text-danger' }
const statColor = { processing: 'bg-warning/15 text-warning', fixed: 'bg-success/15 text-success', wontfix: 'bg-muted/15 text-muted' }

async function load() {
  loading.value = true
  try { rows.value = await list() } catch (e) { toast.error(e.message) } finally { loading.value = false }
}
onMounted(load)

// 建立
const createOpen = ref(false)
const form = ref({ title: '', area: '', severity: 'medium', category: '', steps: '', expected: '', actual: '' })
const files = ref(null)
const saving = ref(false)
function openCreate() {
  form.value = { title: '', area: '', severity: 'medium', category: '', steps: '', expected: '', actual: '' }
  files.value = null
  createOpen.value = true
}
async function submit() {
  if (!form.value.title.trim()) { toast.error('請輸入標題'); return }
  saving.value = true
  try {
    let attachments = []
    if (files.value?.length) attachments = await uploadMany('issue-reports', files.value)
    await create({ ...form.value, category: form.value.category || null, attachments })
    toast.success('已回報問題')
    createOpen.value = false
    await load()
  } catch (e) { toast.error(e.message) } finally { saving.value = false }
}

// 管理
const manageOpen = ref(false)
const manageRow = ref(null)
function openManage(row) { manageRow.value = { ...row }; manageOpen.value = true }
async function runTriage() {
  const r = await triage(manageRow.value)
  manageRow.value.ai_suggestion = r.suggestion
  manageRow.value.ai_category = r.category
  manageRow.value.ai_triaged_at = new Date().toISOString()
}
async function saveManage() {
  try {
    await update(manageRow.value.id, {
      status: manageRow.value.status,
      category: manageRow.value.category || null,
      ai_category: manageRow.value.ai_category || null,
      ai_suggestion: manageRow.value.ai_suggestion || null,
      ai_triaged_at: manageRow.value.ai_triaged_at || null,
    })
    toast.success('已更新')
    manageOpen.value = false
    await load()
  } catch (e) { toast.error(e.message) }
}

// 刪除（僅管理員；直接移除、不可復原）
async function del(row) {
  const ok = await confirm({
    title: '刪除問題單',
    message: `確定刪除「${row.title}」？將直接移除、無法復原。`,
    danger: true,
    confirmText: '刪除',
  })
  if (!ok) return
  try {
    await remove(row.id)
    toast.success('已刪除')
    await load()
  } catch (e) {
    toast.error(e.message)
  }
}
</script>

<template>
  <div>
    <div class="mb-4 flex items-center justify-between">
      <div>
        <h1 class="page-title">問題反饋</h1>
        <p class="text-sm text-muted">回報系統異常，管理員可追蹤處理進度</p>
      </div>
      <div class="flex items-center gap-3">
        <button class="btn-primary" @click="openCreate"><Icon name="Plus" :size="16" /> 回報問題</button>
      </div>
    </div>

    <!-- 4 張統計卡 -->
    <div class="mb-4 grid grid-cols-2 gap-3 lg:grid-cols-4">
      <div class="card p-4">
        <p class="text-xs text-muted">待處理數</p>
        <p class="mt-1 text-2xl font-medium text-warning">{{ stats.pending }}</p>
      </div>
      <div class="card p-4">
        <p class="text-xs text-muted">已解決數</p>
        <p class="mt-1 text-2xl font-medium text-success">{{ stats.resolved }}</p>
      </div>
      <div class="card p-4">
        <p class="text-xs text-muted">平均處理時長（全部）</p>
        <p class="mt-1 text-2xl font-medium text-content">{{ stats.avgAll }}</p>
      </div>
      <div class="card p-4">
        <p class="text-xs text-muted">平均處理時長（近 30 天）</p>
        <p class="mt-1 text-2xl font-medium text-content">{{ stats.avgRecent }}</p>
      </div>
    </div>

    <div class="card overflow-hidden">
      <table class="min-w-full divide-y divide-border">
        <thead class="bg-surface-2">
          <tr>
            <th class="table-th">標題</th>
            <th class="table-th">發生區域</th>
            <th class="table-th">嚴重度</th>
            <th class="table-th">類別</th>
            <th class="table-th">狀態</th>
            <th class="table-th">回報者</th>
            <th class="table-th text-right">操作</th>
          </tr>
        </thead>
        <tbody class="divide-y divide-border">
          <tr v-if="loading"><td colspan="7" class="table-td text-center text-muted">載入中…</td></tr>
          <tr v-else-if="!rows.length"><td colspan="7" class="table-td text-center text-muted">目前沒有問題回報</td></tr>
          <tr v-for="r in rows" :key="r.id" class="hover:bg-surface-2/50">
            <td class="table-td font-medium">{{ r.title }}</td>
            <td class="table-td">{{ r.area || '—' }}</td>
            <td class="table-td"><span class="badge" :class="sevColor[r.severity]">{{ sevLabel(r.severity) }}</span></td>
            <td class="table-td text-muted">{{ categoryLabel(r.category) || '—' }}</td>
            <td class="table-td"><span class="badge" :class="statColor[r.status]">{{ statLabel(r.status) }}</span></td>
            <td class="table-td text-muted">{{ r.creator?.name || '—' }}</td>
            <td class="table-td text-right">
              <div v-if="auth.isAdmin" class="flex justify-end gap-1">
                <button class="btn-ghost !px-2 !py-1 text-xs" @click="openManage(r)">
                  <Icon name="Settings2" :size="14" /> 處理
                </button>
                <button class="btn-ghost !px-2 !py-1 text-xs text-danger" @click="del(r)">
                  <Icon name="Trash2" :size="14" /> 刪除
                </button>
              </div>
              <span v-else class="text-xs text-muted">—</span>
            </td>
          </tr>
        </tbody>
      </table>
    </div>

    <!-- 建立 -->
    <Modal v-model="createOpen" title="回報問題" size="lg">
      <div class="space-y-3">
        <div><label class="label">標題</label><input v-model="form.title" class="input" /></div>
        <div class="grid grid-cols-2 gap-3">
          <div><label class="label">發生區域</label><input v-model="form.area" class="input" /></div>
          <div>
            <label class="label">嚴重程度</label>
            <select v-model="form.severity" class="input">
              <option v-for="s in IR_SEVERITY" :key="s.v" :value="s.v">{{ s.label }}</option>
            </select>
          </div>
        </div>
        <div>
          <label class="label">問題類別</label>
          <select v-model="form.category" class="input">
            <option value="">未分類</option>
            <option v-for="c in IR_CATEGORY" :key="c.v" :value="c.v">{{ c.label }}</option>
          </select>
        </div>
        <div><label class="label">重現步驟</label><textarea v-model="form.steps" rows="3" class="input"></textarea></div>
        <div class="grid grid-cols-2 gap-3">
          <div><label class="label">預期行為</label><textarea v-model="form.expected" rows="2" class="input"></textarea></div>
          <div><label class="label">實際行為</label><textarea v-model="form.actual" rows="2" class="input"></textarea></div>
        </div>
        <div><label class="label">截圖 / 附件（可多選）</label><input type="file" multiple class="text-sm" @change="files = $event.target.files" /></div>
      </div>
      <template #footer>
        <button class="btn-secondary" @click="createOpen = false">取消</button>
        <button class="btn-primary" :disabled="saving" @click="submit">送出</button>
      </template>
    </Modal>

    <!-- 管理 -->
    <Modal v-model="manageOpen" title="處理問題" size="md">
      <div v-if="manageRow" class="space-y-3">
        <p class="font-medium text-content">{{ manageRow.title }}</p>
        <div class="grid grid-cols-2 gap-2 text-sm text-muted">
          <p><b>重現步驟：</b>{{ manageRow.steps || '—' }}</p>
          <p><b>區域：</b>{{ manageRow.area || '—' }}</p>
          <p><b>預期：</b>{{ manageRow.expected || '—' }}</p>
          <p><b>實際：</b>{{ manageRow.actual || '—' }}</p>
        </div>
        <div v-if="manageRow.attachments?.length" class="flex flex-wrap gap-2">
          <a v-for="(a, i) in manageRow.attachments" :key="i" :href="a.url" target="_blank" class="text-xs text-info underline">{{ a.name }}</a>
        </div>
        <div>
          <label class="label">問題類別</label>
          <select v-model="manageRow.category" class="input">
            <option :value="null">未分類</option>
            <option v-for="c in IR_CATEGORY" :key="c.v" :value="c.v">{{ c.label }}</option>
          </select>
        </div>
        <div class="rounded-lg border border-dashed border-border p-3">
          <div class="mb-1 flex items-center justify-between">
            <span class="text-sm font-medium text-content">AI 自動派工建議</span>
            <button class="btn-ghost !px-2 !py-1 text-xs" @click="runTriage"><Icon name="Sparkles" :size="14" /> AI 建議分類</button>
          </div>
          <p class="text-sm text-muted">{{ manageRow.ai_suggestion || '（尚未判讀）' }}</p>
          <button
            v-if="manageRow.ai_category"
            class="btn-ghost mt-1 !px-2 !py-1 text-xs text-primary"
            @click="manageRow.category = manageRow.ai_category"
          >
            採用建議：{{ categoryLabel(manageRow.ai_category) }}
          </button>
        </div>
        <div>
          <label class="label">狀態</label>
          <select v-model="manageRow.status" class="input">
            <option v-for="s in IR_STATUS" :key="s.v" :value="s.v">{{ s.label }}</option>
          </select>
        </div>
      </div>
      <template #footer>
        <button class="btn-secondary" @click="manageOpen = false">取消</button>
        <button class="btn-primary" @click="saveManage">儲存</button>
      </template>
    </Modal>
  </div>
</template>
