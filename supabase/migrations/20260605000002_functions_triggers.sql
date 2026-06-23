-- ============================================================
-- 0002 函式與觸發器
--   1) 權限判斷輔助函式（供 RLS policy 使用，SECURITY DEFINER 繞過 RLS）
--   2) updated_at 自動更新
--   3) 稽核日誌：自動寫入（roles / role_permissions / system_settings）
--   4) 稽核日誌：append-only 防改刪（連 service_role 都擋）
--   5) accounts 自助更新防護（一般使用者只能改自己的主題與完成改密碼）
-- ============================================================

-- ---------- 1) 權限輔助函式 ----------

-- 是否為 admin（系統角色且帳號啟用中）
create or replace function public.is_admin()
returns boolean
language sql stable security definer set search_path = public
as $$
  select exists (
    select 1
    from public.accounts a
    join public.roles r on r.id = a.role_id
    where a.id = auth.uid()
      and a.status = 'active'
      and r.is_system = true
  );
$$;

-- 是否對某模組某動作有權限（admin 一律 true）
create or replace function public.has_permission(p_module text, p_action text)
returns boolean
language plpgsql stable security definer set search_path = public
as $$
declare
  v_role   uuid;
  v_active boolean;
  v_ok     boolean;
begin
  select role_id, (status = 'active') into v_role, v_active
  from public.accounts where id = auth.uid();

  if v_role is null or v_active is not true then
    return false;
  end if;

  -- admin 全開
  if exists (select 1 from public.roles where id = v_role and is_system = true) then
    return true;
  end if;

  select case p_action
           when 'view'   then can_view
           when 'create' then can_create
           when 'edit'   then can_edit
           when 'delete' then can_delete
           else false
         end
    into v_ok
  from public.role_permissions
  where role_id = v_role and module_key = p_module;

  return coalesce(v_ok, false);
end;
$$;

-- ---------- 2) updated_at ----------
create or replace function public.set_updated_at()
returns trigger language plpgsql as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger trg_accounts_updated_at
  before update on public.accounts
  for each row execute function public.set_updated_at();

create trigger trg_system_settings_updated_at
  before update on public.system_settings
  for each row execute function public.set_updated_at();

-- ---------- 3) 稽核日誌自動寫入 ----------
-- 角色、權限、環境參數的任何變更，由資料庫自動記錄，不依賴前端。
create or replace function public.log_audit()
returns trigger language plpgsql security definer set search_path = public
as $$
declare
  v_emp    text;
  v_name   text;
  v_action text;
  v_target text;
  rec      jsonb;
begin
  select employee_no, name into v_emp, v_name
  from public.accounts where id = auth.uid();

  if tg_op = 'DELETE' then rec := to_jsonb(old); else rec := to_jsonb(new); end if;

  v_action := lower(tg_op) || '_' || tg_table_name;   -- 如 update_role_permissions
  v_target := coalesce(rec->>'id', rec->>'key', '');

  insert into public.audit_logs(actor_employee_no, actor_name, action, target, detail)
  values (v_emp, v_name, v_action, v_target, rec);

  if tg_op = 'DELETE' then return old; else return new; end if;
end;
$$;

create trigger trg_audit_roles
  after insert or update or delete on public.roles
  for each row execute function public.log_audit();

create trigger trg_audit_role_permissions
  after insert or update or delete on public.role_permissions
  for each row execute function public.log_audit();

create trigger trg_audit_system_settings
  after insert or update or delete on public.system_settings
  for each row execute function public.log_audit();

-- ---------- 4) 稽核日誌 append-only ----------
-- 任何 UPDATE / DELETE 都直接報錯（含 service_role）。只能 INSERT 與 SELECT。
create or replace function public.prevent_audit_mutation()
returns trigger language plpgsql as $$
begin
  raise exception '稽核日誌為唯讀（append-only），禁止修改或刪除';
end;
$$;

create trigger trg_audit_no_update
  before update on public.audit_logs
  for each row execute function public.prevent_audit_mutation();

create trigger trg_audit_no_delete
  before delete on public.audit_logs
  for each row execute function public.prevent_audit_mutation();

-- ---------- 5) accounts 自助更新防護 ----------
-- 一般使用者只能改自己的 theme_preference，以及把 must_change_password 由 true 改成 false。
-- 受保護欄位（員工編號/姓名/角色/狀態）一律禁止自改；管理操作走 Edge Function（service_role）。
create or replace function public.guard_account_self_update()
returns trigger language plpgsql security definer set search_path = public
as $$
begin
  -- service_role / 後端腳本（auth.uid() 為 null）：放行
  if auth.uid() is null then
    return new;
  end if;

  -- admin：放行
  if public.is_admin() then
    return new;
  end if;

  -- 一般使用者：只能動自己的列
  if new.id <> auth.uid() then
    raise exception '無權限修改其他帳號';
  end if;

  if new.employee_no is distinct from old.employee_no
     or new.name      is distinct from old.name
     or new.role_id   is distinct from old.role_id
     or new.status    is distinct from old.status then
    raise exception '無權限變更帳號的受保護欄位';
  end if;

  -- must_change_password 只允許 true -> false
  if new.must_change_password is distinct from old.must_change_password
     and new.must_change_password = true then
    raise exception '無權限設定強制改密碼旗標';
  end if;

  return new;
end;
$$;

create trigger trg_accounts_self_guard
  before update on public.accounts
  for each row execute function public.guard_account_self_update();
