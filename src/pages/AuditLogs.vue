<script setup>
import { ref, onMounted } from 'vue'
import Icon from '@/components/ui/Icon.vue'
import Modal from '@/components/ui/Modal.vue'
import { useAuditLogs, actionLabel, describeTarget } from '@/composables/useAuditLogs'
import { useToast } from '@/composables/useToast'

const { list, roleMap } = useAuditLogs()
const toast = useToast()

const rows = ref([])
const roles = ref({})
const loading = ref(true)
const fActor = ref('')
const fAction = ref('')

const detailOpen = ref(false)
const detailRow = ref(null)

async function load() {
  loading.value = true
  try {
    ;[rows.value, roles.value] = [
      await list({ actor: fActor.value, action: fAction.value }),
      await roleMap(),
    ]
  } catch (e) {
    toast.error(e.message)
  } finally {
    loading.value = false
  }
}
onMounted(load)

function fmt(ts) {
  return new Date(ts).toLocaleString('zh-TW', { hour12: false })
}
function openDetail(row) {
  detailRow.value = row
  detailOpen.value = true
}
</script>

<template>
  <div>
    <div class="mb-4">
      <h1 class="page-title">稽核日誌</h1>
      <p class="text-sm text-muted">
        系統自動記錄所有管理操作。本頁<b>唯讀</b>：僅供查看，無法修改或刪除（顯示最近 200 筆）。
      </p>
    </div>

    <div class="mb-3 flex flex-wrap gap-2">
      <input v-model="fActor" class="input max-w-[180px]" placeholder="操作人（員工編號）" @keyup.enter="load" />
      <input v-model="fAction" class="input max-w-[180px]" placeholder="動作關鍵字" @keyup.enter="load" />
      <button class="btn-secondary" @click="load"><Icon name="Search" :size="16" /> 篩選</button>
      <button class="btn-ghost" @click="fActor = ''; fAction = ''; load()">清除</button>
    </div>

    <div class="card overflow-hidden">
      <table class="min-w-full divide-y divide-border">
        <thead class="bg-surface-2">
          <tr>
            <th class="table-th">時間</th>
            <th class="table-th">操作人</th>
            <th class="table-th">動作</th>
            <th class="table-th">對象</th>
            <th class="table-th">細節</th>
          </tr>
        </thead>
        <tbody class="divide-y divide-border">
          <tr v-if="loading"><td colspan="5" class="table-td text-center text-muted">載入中…</td></tr>
          <tr v-else-if="!rows.length"><td colspan="5" class="table-td text-center text-muted">沒有紀錄</td></tr>
          <tr v-for="r in rows" :key="r.id" class="hover:bg-surface-2/50">
            <td class="table-td whitespace-nowrap text-muted">{{ fmt(r.created_at) }}</td>
            <td class="table-td">{{ r.actor_name || '—' }}<span class="text-muted"> ({{ r.actor_employee_no || '系統' }})</span></td>
            <td class="table-td"><span class="badge bg-primary/10 text-primary">{{ actionLabel(r.action) }}</span></td>
            <td class="table-td">{{ describeTarget(r, roles) }}</td>
            <td class="table-td">
              <button class="text-xs text-info hover:underline" @click="openDetail(r)">查看</button>
            </td>
          </tr>
        </tbody>
      </table>
    </div>

    <Modal v-model="detailOpen" title="細節" size="md">
      <pre class="max-h-96 overflow-auto rounded bg-surface-2 p-3 text-xs text-content">{{ JSON.stringify(detailRow?.detail, null, 2) }}</pre>
    </Modal>
  </div>
</template>
