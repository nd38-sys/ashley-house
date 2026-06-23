-- 批次低風險修補（全面稽核建議）。非稽核日誌模組，可修改。

-- 1) 機構切換守衛：除「必須是已加入的機構」外，再要求該機構為啟用中(is_active)，與前端清單(auth.js 已過濾停用機構)一致。
create or replace function public.guard_account_self_update()
returns trigger
language plpgsql
security definer
set search_path to 'public'
as $function$
begin
  if auth.uid() is null then return new; end if;          -- service_role
  if public.is_admin() then return new; end if;            -- admin
  if new.id <> auth.uid() then
    raise exception '無權限修改其他帳號';
  end if;
  if new.employee_no is distinct from old.employee_no
     or new.name        is distinct from old.name
     or new.role_id     is distinct from old.role_id
     or new.status      is distinct from old.status
     or new.is_archived is distinct from old.is_archived then
    raise exception '無權限變更帳號的受保護欄位';
  end if;
  if new.must_change_password is distinct from old.must_change_password
     and new.must_change_password = true then
    raise exception '無權限設定強制改密碼旗標';
  end if;
  if new.active_institution_id is distinct from old.active_institution_id
     and new.active_institution_id is not null
     and not exists (
       select 1 from public.account_institutions ai
       join public.institutions i on i.id = ai.institution_id
       where ai.account_id = auth.uid()
         and ai.institution_id = new.active_institution_id
         and i.is_active
     ) then
    raise exception '無權限切換到未加入或已停用的機構';
  end if;
  return new;
end;
$function$;

-- 2) 清掉 access:'all' 模組殘留的 role_permissions 列。
--    user-manual / feature-requests / issue-reports 本就人人可見，這些列無作用，
--    且會讓「角色權限」矩陣顯示勾了也不生效的開關，誤導管理員。
delete from public.role_permissions
 where module_key in ('user-manual', 'feature-requests', 'issue-reports');
