-- 【高風險越權修補】roles 的 UPDATE 政策(roles_update)只檢查 has_permission('role-permissions','edit')，
-- 未保護 is_system 欄位。導致持有「角色權限編輯權」的非 admin，可對自己持有的角色執行
--   update roles set is_system = true
-- 使 is_admin() 由 false→true，等同自我提權成系統管理員，繞過 account_roles 的「不可指派系統角色」防護。
--
-- 修補：加 BEFORE INSERT/UPDATE 觸發器，非 admin（auth.uid() 非 null 且非 is_admin()）一律禁止寫入/變更 is_system。
-- service_role / seed（auth.uid() 為 null）與系統管理員仍放行。roles 屬 aux/core RLS 模組（非稽核日誌模組），可修改。

create or replace function public.guard_role_is_system()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  -- service_role / seed / 系統管理員：放行
  if auth.uid() is null or public.is_admin() then
    return new;
  end if;
  -- 非 admin：禁止新建系統角色、或把既有角色翻成/移出系統角色
  if (tg_op = 'INSERT' and coalesce(new.is_system, false) = true)
     or (tg_op = 'UPDATE' and new.is_system is distinct from old.is_system) then
    raise exception '無權限變更角色的系統(管理員)旗標';
  end if;
  return new;
end;
$$;

drop trigger if exists trg_guard_role_is_system on public.roles;
create trigger trg_guard_role_is_system
  before insert or update on public.roles
  for each row execute function public.guard_role_is_system();
