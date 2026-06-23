// 稽核日誌（唯讀）。只有 admin 能讀（RLS）；顯示最近 200 筆。
import { supabase } from '@/lib/supabase'
import { MODULES } from '@/config/modules'

export function useAuditLogs() {
  async function list({ actor = '', action = '' } = {}) {
    let q = supabase
      .from('audit_logs')
      .select('*')
      .order('created_at', { ascending: false })
      .limit(200)
    if (actor.trim()) q = q.ilike('actor_employee_no', `%${actor.trim()}%`)
    if (action.trim()) q = q.ilike('action', `%${action.trim()}%`)
    const { data, error } = await q
    if (error) throw error
    return data || []
  }

  // 角色 id -> 名稱（用來把「對象」的 UUID 翻成可讀名稱）
  async function roleMap() {
    const { data } = await supabase.from('roles').select('id, name')
    const m = {}
    ;(data || []).forEach((r) => (m[r.id] = r.name))
    return m
  }

  return { list, roleMap }
}

// ── 動作翻譯（特定動作優先；其餘用「動作_資料表」自動組中文）──
const SPECIFIC = {
  create_account: '建立帳號',
  reset_password: '重設密碼',
  disable_account: '停用帳號',
  enable_account: '啟用帳號',
  update_account: '編輯帳號',
  archive_account: '封存帳號',
  unarchive_account: '取消封存帳號',
}
const OP = { insert: '新增', update: '修改', delete: '刪除' }
const TABLE = {
  roles: '角色',
  role_permissions: '權限',
  system_settings: '環境參數',
  manual_cases: '使用手冊',
  system_docs: '系統文件',
  dev_history: '開發歷程',
  menu_items: '選單項目',
  feature_requests: '許願單',
  issue_reports: '問題單',
  accounts: '帳號',
  institutions: '機構',
  departments: '部門',
  account_roles: '帳號角色',
  account_institutions: '帳號機構',
}
export function actionLabel(action) {
  if (!action) return '—'
  if (SPECIFIC[action]) return SPECIFIC[action]
  const i = action.indexOf('_')
  if (i > 0) {
    const op = action.slice(0, i)
    const tbl = action.slice(i + 1)
    if (OP[op] && TABLE[tbl]) return OP[op] + TABLE[tbl]
  }
  return action
}

// ── 對象描述：把 UUID/代碼翻成人看得懂的內容 ──
const SETTING = {
  idle_timeout_seconds: '閒置自動登出秒數',
  default_theme: '預設日夜模式',
  onboarding_tour_enabled: '新手導覽',
  menu_order: '選單順序',
}
const moduleLabel = (k) => MODULES.find((m) => m.key === k)?.label || k

export function describeTarget(entry, roleMap = {}) {
  const a = entry.action || ''
  const d = entry.detail || {}
  if (a.endsWith('_roles')) return d.name ? `角色「${d.name}」` : entry.target || '—'
  if (a.endsWith('_role_permissions'))
    return `${roleMap[d.role_id] || '某角色'} 的「${moduleLabel(d.module_key)}」權限`
  if (a.endsWith('_system_settings')) return SETTING[entry.target] || entry.target || '—'
  if (a.endsWith('_account')) return entry.target ? `帳號 ${entry.target}` : '—'
  if (a.endsWith('_manual_cases')) return d.scenario ? `手冊「${d.scenario}」` : '使用手冊'
  if (a.endsWith('_system_docs')) return d.title ? `文件「${d.title}」` : '系統文件'
  return entry.target || '—'
}
