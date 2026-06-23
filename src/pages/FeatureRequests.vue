<script setup>
import { ref, onMounted } from 'vue'
import Icon from '@/components/ui/Icon.vue'
import Modal from '@/components/ui/Modal.vue'
import { useFeatureRequests, FR_STATUS } from '@/composables/useFeatureRequests'
import { useFormat } from '@/composables/useFormat'
import { useUpload } from '@/composables/useUpload'
import { useAuthStore } from '@/stores/auth'
import { useToast } from '@/composables/useToast'
import { useConfirm } from '@/composables/useConfirm'

const { list, create, update, remove } = useFeatureRequests()
const { fmtDate } = useFormat()
const { uploadMany } = useUpload()
const auth = useAuthStore()
const toast = useToast()
const { confirm } = useConfirm()

const rows = ref([])
const loading = ref(true)
function statusLabel(v) {
  return FR_STATUS.find((s) => s.v === v)?.label || v
}
const statusColor = {
  pending: 'bg-muted/15 text-muted',
  evaluating: 'bg-info/15 text-info',
  preparing: 'bg-info/15 text-info',
  in_progress: 'bg-warning/15 text-warning',
  done: 'bg-success/15 text-success',
  rejected: 'bg-danger/15 text-danger',
}
// 提出日(created_at)/結案日(closed_at) 由 useFormat 的 fmtDate 顯示（全域格式）

async function load() {
  loading.value = true
  try {
    rows.value = await list()
  } catch (e) {
    toast.error(e.message)
  } finally {
    loading.value = false
  }
}
onMounted(load)

// 建立
const createOpen = ref(false)
const form = ref({ title: '', side: 'back', request_type: '新功能', block_name: '', description: '' })
const files = ref(null)
const saving = ref(false)
function openCreate() {
  form.value = { title: '', side: 'back', request_type: '新功能', block_name: '', description: '' }
  files.value = null
  createOpen.value = true
}
async function submit() {
  if (!form.value.title.trim()) {
    toast.error('請輸入標題')
    return
  }
  saving.value = true
  try {
    let attachments = []
    if (files.value?.length) attachments = await uploadMany('feature-requests', files.value)
    await create({ ...form.value, attachments })
    toast.success('已送出需求')
    createOpen.value = false
    await load()
  } catch (e) {
    toast.error(e.message)
  } finally {
    saving.value = false
  }
}

// 管理（admin）
const manageOpen = ref(false)
const manageRow = ref(null)
function openManage(row) {
  manageRow.value = { ...row }
  manageOpen.value = true
}
async function saveManage() {
  try {
    await update(manageRow.value.id, {
      status: manageRow.value.status,
      admin_note: manageRow.value.admin_note,
    })
    toast.success('已更新')
    manageOpen.value = false
    await load()
  } catch (e) {
    toast.error(e.message)
  }
}

// 刪除（僅管理員；直接移除、不可復原）
async function del(row) {
  const ok = await confirm({
    title: '刪除需求單',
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
        <h1 class="page-title">許願清單</h1>
        <p class="text-sm text-muted">提出系統需求；可追蹤處理狀態</p>
      </div>
      <div class="flex items-center gap-3">
        <button class="btn-primary" @click="openCreate"><Icon name="Plus" :size="16" /> 我要許願</button>
      </div>
    </div>

    <div class="card overflow-hidden">
      <table class="min-w-full divide-y divide-border">
        <thead class="bg-surface-2">
          <tr>
            <th class="table-th">標題</th>
            <th class="table-th">類型</th>
            <th class="table-th">區塊</th>
            <th class="table-th">狀態</th>
            <th class="table-th">提出者</th>
            <th class="table-th">提出日</th>
            <th class="table-th">結案日</th>
            <th class="table-th text-right">操作</th>
          </tr>
        </thead>
        <tbody class="divide-y divide-border">
          <tr v-if="loading"><td colspan="8" class="table-td text-center text-muted">載入中…</td></tr>
          <tr v-else-if="!rows.length"><td colspan="8" class="table-td text-center text-muted">目前沒有需求單</td></tr>
          <tr v-for="r in rows" :key="r.id" class="hover:bg-surface-2/50">
            <td class="table-td font-medium">{{ r.title }}</td>
            <td class="table-td">{{ r.request_type }}<span class="text-muted"> / {{ r.side === 'front' ? '前台' : '後台' }}</span></td>
            <td class="table-td">{{ r.block_name || '—' }}</td>
            <td class="table-td"><span class="badge" :class="statusColor[r.status]">{{ statusLabel(r.status) }}</span></td>
            <td class="table-td text-muted">{{ r.creator?.name || '—' }}</td>
            <td class="table-td text-muted">{{ fmtDate(r.created_at) }}</td>
            <td class="table-td text-muted">{{ fmtDate(r.closed_at) }}</td>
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
    <Modal v-model="createOpen" title="提出需求" size="lg">
      <div class="space-y-3">
        <div><label class="label">標題</label><input v-model="form.title" class="input" /></div>
        <div class="grid grid-cols-2 gap-3">
          <div>
            <label class="label">前台 / 後台</label>
            <select v-model="form.side" class="input">
              <option value="back">後台</option>
              <option value="front">前台</option>
            </select>
          </div>
          <div>
            <label class="label">需求類型</label>
            <select v-model="form.request_type" class="input">
              <option>新功能</option><option>改善</option><option>問題修復</option>
            </select>
          </div>
        </div>
        <div><label class="label">區塊名稱</label><input v-model="form.block_name" class="input" /></div>
        <div><label class="label">詳細說明</label><textarea v-model="form.description" rows="4" class="input"></textarea></div>
        <div><label class="label">附件（可多選）</label><input type="file" multiple class="text-sm" @change="files = $event.target.files" /></div>
      </div>
      <template #footer>
        <button class="btn-secondary" @click="createOpen = false">取消</button>
        <button class="btn-primary" :disabled="saving" @click="submit">送出</button>
      </template>
    </Modal>

    <!-- 管理 -->
    <Modal v-model="manageOpen" title="處理需求" size="md">
      <div v-if="manageRow" class="space-y-3">
        <p class="font-medium text-content">{{ manageRow.title }}</p>
        <p class="whitespace-pre-line text-sm text-muted">{{ manageRow.description }}</p>
        <div v-if="manageRow.attachments?.length" class="flex flex-wrap gap-2">
          <a v-for="(a, i) in manageRow.attachments" :key="i" :href="a.url" target="_blank" class="text-xs text-info underline">{{ a.name }}</a>
        </div>
        <div>
          <label class="label">狀態</label>
          <select v-model="manageRow.status" class="input">
            <option v-for="s in FR_STATUS" :key="s.v" :value="s.v">{{ s.label }}</option>
          </select>
        </div>
        <div><label class="label">管理員備註</label><textarea v-model="manageRow.admin_note" rows="3" class="input"></textarea></div>
      </div>
      <template #footer>
        <button class="btn-secondary" @click="manageOpen = false">取消</button>
        <button class="btn-primary" @click="saveManage">儲存</button>
      </template>
    </Modal>
  </div>
</template>
