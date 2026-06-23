// 系統文件資料存取（僅 admin）
import { supabase } from '@/lib/supabase'

export function useSystemDocs() {
  async function list() {
    const { data, error } = await supabase
      .from('system_docs')
      .select('*')
      .order('section', { ascending: true })
      .order('sort_order', { ascending: true })
    if (error) throw error
    return data || []
  }
  async function create(payload) {
    const { error } = await supabase.from('system_docs').insert(payload)
    if (error) throw error
  }
  async function update(id, payload) {
    const { error } = await supabase.from('system_docs').update(payload).eq('id', id)
    if (error) throw error
  }
  async function remove(id) {
    const { error } = await supabase.from('system_docs').delete().eq('id', id)
    if (error) throw error
  }
  return { list, create, update, remove }
}

// 系統資料表清單（供「匯出 JSON」與文件參考）
export const DB_TABLES = [
  'accounts', 'roles', 'role_permissions', 'audit_logs', 'system_settings',
  'feature_requests', 'issue_reports', 'dev_todos', 'dev_history',
  'manual_cases', 'system_docs', 'menu_items',
]
