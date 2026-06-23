// 代辦事項資料存取（RLS：dev-todos 權限）
import { supabase } from '@/lib/supabase'

export const TODO_PRIORITY = [
  { v: 'low', label: '低' },
  { v: 'medium', label: '中' },
  { v: 'high', label: '高' },
]

export function useDevTodos() {
  async function list() {
    const { data, error } = await supabase
      .from('dev_todos')
      .select('*')
      .order('is_done', { ascending: true })
      .order('created_at', { ascending: false })
    if (error) throw error
    return data || []
  }
  async function create(payload) {
    const { data: u } = await supabase.auth.getUser()
    const { error } = await supabase.from('dev_todos').insert({ ...payload, created_by: u.user.id })
    if (error) throw error
  }
  async function update(id, payload) {
    const { error } = await supabase.from('dev_todos').update(payload).eq('id', id)
    if (error) throw error
  }
  async function remove(id) {
    const { error } = await supabase.from('dev_todos').delete().eq('id', id)
    if (error) throw error
  }
  return { list, create, update, remove }
}
