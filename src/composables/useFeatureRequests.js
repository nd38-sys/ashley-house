// 許願清單資料存取（RLS：登入者看自己、admin 看全部）
import { supabase } from '@/lib/supabase'

export const FR_STATUS = [
  { v: 'pending', label: '待處理' },
  { v: 'evaluating', label: '評估中' },
  { v: 'preparing', label: '準備中' },
  { v: 'in_progress', label: '進行中' },
  { v: 'done', label: '已完成' },
  { v: 'rejected', label: '不採用' },
]

export function useFeatureRequests() {
  async function list() {
    const { data, error } = await supabase
      .from('feature_requests')
      .select('*, creator:created_by(employee_no, name)')
      .order('created_at', { ascending: false })
    if (error) throw error
    return data || []
  }

  async function create(payload) {
    const { data: u } = await supabase.auth.getUser()
    const { error } = await supabase
      .from('feature_requests')
      .insert({ ...payload, created_by: u.user.id })
    if (error) throw error
  }

  async function update(id, payload) {
    const { error } = await supabase.from('feature_requests').update(payload).eq('id', id)
    if (error) throw error
  }

  async function remove(id) {
    const { error } = await supabase.from('feature_requests').delete().eq('id', id)
    if (error) throw error
  }

  return { list, create, update, remove }
}
