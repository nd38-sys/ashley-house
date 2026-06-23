-- ============================================================
-- 0007 附件儲存（許願清單 / 問題反饋 / 代辦事項 的上傳）
--   建立 public 的 attachments bucket：已登入者可上傳，所有人可讀。
-- ============================================================

insert into storage.buckets (id, name, public)
values ('attachments', 'attachments', true)
on conflict (id) do nothing;

-- 已登入者可上傳
create policy "attachments_insert"
  on storage.objects for insert to authenticated
  with check (bucket_id = 'attachments');

-- 公開可讀（public bucket）
create policy "attachments_select"
  on storage.objects for select to public
  using (bucket_id = 'attachments');

-- 只能刪自己上傳的
create policy "attachments_delete_own"
  on storage.objects for delete to authenticated
  using (bucket_id = 'attachments' and owner = auth.uid());
