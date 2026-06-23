// 問題反饋資料存取 + 統計
import { supabase } from '@/lib/supabase'

export const IR_SEVERITY = [
  { v: 'low', label: '低' },
  { v: 'medium', label: '中' },
  { v: 'high', label: '高' },
  { v: 'urgent', label: '緊急' },
]
export const IR_STATUS = [
  { v: 'processing', label: '處理中' },
  { v: 'fixed', label: '已修復' },
  { v: 'wontfix', label: '不予處理' },
]
// 問題類別（三選一）
export const IR_CATEGORY = [
  { v: 'user_operation', label: '使用者操作問題' },
  { v: 'program_logic', label: '程式邏輯問題' },
  { v: 'database', label: '資料庫問題' },
]
export function categoryLabel(v) {
  return IR_CATEGORY.find((c) => c.v === v)?.label || ''
}

export function useIssueReports() {
  async function list() {
    const { data, error } = await supabase
      .from('issue_reports')
      .select('*, creator:created_by(employee_no, name)')
      .order('created_at', { ascending: false })
    if (error) throw error
    return data || []
  }

  // 刪除（僅管理員；RLS ir_delete = is_admin()，直接移除、不可復原）
  async function remove(id) {
    const { error } = await supabase.from('issue_reports').delete().eq('id', id)
    if (error) throw error
  }

  async function create(payload) {
    const { data: u } = await supabase.auth.getUser()
    const { error } = await supabase
      .from('issue_reports')
      .insert({ ...payload, created_by: u.user.id })
    if (error) throw error
  }

  async function update(id, payload) {
    const { error } = await supabase.from('issue_reports').update(payload).eq('id', id)
    if (error) throw error
  }

  // 4 張統計卡：待處理數、已解決數、平均處理時長（全部）、平均處理時長（近30天）
  function computeStats(rows) {
    const pending = rows.filter((r) => r.status === 'processing').length
    const fixed = rows.filter((r) => r.status === 'fixed' && r.resolved_at)

    const hoursOf = (r) =>
      (new Date(r.resolved_at).getTime() - new Date(r.created_at).getTime()) / 3.6e6
    const avg = (arr) =>
      arr.length ? arr.reduce((s, r) => s + hoursOf(r), 0) / arr.length : null

    const now = Date.now()
    const recent = fixed.filter(
      (r) => now - new Date(r.resolved_at).getTime() <= 30 * 24 * 3.6e6
    )

    const fmt = (h) =>
      h == null ? '—' : h < 24 ? `${h.toFixed(1)} 小時` : `${(h / 24).toFixed(1)} 天`

    return {
      pending,
      resolved: fixed.length,
      avgAll: fmt(avg(fixed)),
      avgRecent: fmt(avg(recent)),
    }
  }

  return { list, create, update, remove, computeStats }
}
