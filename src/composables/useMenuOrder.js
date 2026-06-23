// 核心選單順序（存於 system_settings；★依「系統代號」分開存，各子系統互不干擾，也不會動到母系統）
//   值形如 { groups: [群組名...], items: { 群組名: [moduleKey...] } }
import { supabase } from '@/lib/supabase'

// 系統代號：每個子系統在 .env 設 VITE_SYSTEM_KEY（例：accounting）。沒設則用預設。
const SYSTEM_KEY = import.meta.env.VITE_SYSTEM_KEY || 'sub-template'
const KEY = `menu_order:${SYSTEM_KEY}` // 與母系統的 'menu_order' 區隔，互不覆蓋

export function useMenuOrder() {
  async function get() {
    const { data, error } = await supabase
      .from('system_settings')
      .select('value')
      .eq('key', KEY)
      .maybeSingle()
    if (error) throw error
    return data?.value || null
  }

  async function save(order) {
    const { error } = await supabase
      .from('system_settings')
      .upsert({ key: KEY, value: order }, { onConflict: 'key' })
    if (error) throw error
  }

  return { get, save }
}
