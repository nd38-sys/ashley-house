-- ============================================================
-- 0017 全域格式存檔權限對齊
--   問題：全域格式頁以 'format-settings' 權限把關，但存檔寫 system_settings（RLS 需 'system-settings'），
--         造成「只給 format-settings」的人開得了頁卻存不了。
--   解法：提供 SECURITY DEFINER RPC，依 'format-settings' 編輯權（或 admin）授權後寫入 global_format，
--         讓該模組的權限真正可用且不需 system-settings 全權。寫入仍經 system_settings 稽核觸發器留痕。
-- ============================================================
create or replace function public.set_global_format(p_value jsonb)
returns void
language plpgsql security definer set search_path = public
as $$
begin
  if not (public.is_admin() or public.has_permission('format-settings', 'edit')) then
    raise exception '無權限';
  end if;
  insert into public.system_settings (key, value) values ('global_format', p_value)
  on conflict (key) do update set value = excluded.value;
end;
$$;
