// 開發歷程資料存取（RLS：dev-history 權限）
import { supabase } from '@/lib/supabase'

export function useDevHistory() {
  async function list() {
    const { data, error } = await supabase
      .from('dev_history')
      .select('*')
      .order('event_date', { ascending: false })
      .order('created_at', { ascending: false })
    if (error) throw error
    return data || []
  }
  async function create(payload) {
    const { data: u } = await supabase.auth.getUser()
    const { error } = await supabase.from('dev_history').insert({ ...payload, created_by: u.user.id })
    if (error) throw error
  }
  async function remove(id) {
    const { error } = await supabase.from('dev_history').delete().eq('id', id)
    if (error) throw error
  }
  return { list, create, remove }
}
