// 使用手冊資料存取（所有登入者可看；admin 可寫）
import { supabase } from '@/lib/supabase'

export function useManual() {
  async function list() {
    const { data, error } = await supabase
      .from('manual_cases')
      .select('*')
      .order('category', { ascending: true })
      .order('sort_order', { ascending: true })
    if (error) throw error
    return data || []
  }
  async function create(payload) {
    const { error } = await supabase.from('manual_cases').insert(payload)
    if (error) throw error
  }
  async function update(id, payload) {
    const { error } = await supabase.from('manual_cases').update(payload).eq('id', id)
    if (error) throw error
  }
  async function remove(id) {
    const { error } = await supabase.from('manual_cases').delete().eq('id', id)
    if (error) throw error
  }
  return { list, create, update, remove }
}
