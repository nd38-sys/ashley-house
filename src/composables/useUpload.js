// 附件上傳到 Supabase Storage（attachments bucket）。回傳 {name,url,path}。
import { supabase } from '@/lib/supabase'

export function useUpload() {
  async function upload(folder, file) {
    const safe = file.name.replace(/[^\w.\-]/g, '_')
    const path = `${folder}/${Date.now()}_${safe}`
    const { error } = await supabase.storage.from('attachments').upload(path, file)
    if (error) throw error
    const { data } = supabase.storage.from('attachments').getPublicUrl(path)
    return { name: file.name, url: data.publicUrl, path }
  }

  async function uploadMany(folder, fileList) {
    const out = []
    for (const f of Array.from(fileList || [])) out.push(await upload(folder, f))
    return out
  }

  return { upload, uploadMany }
}
