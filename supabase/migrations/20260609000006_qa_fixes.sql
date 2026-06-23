-- ============================================================
-- 0016 測試超人修正（不碰稽核模組；皆 CREATE OR REPLACE / 新函式 / 政策調整）
--   修正對抗式找碴發現的問題：
--   1) 自助更新守衛保護 is_archived（一般使用者不可自我封存）
--   2) account_is_admin(帳號)：以「有效角色聯集」判定管理員（給 Edge Function 與保護用）
--   3) 交易式重建角色/機構（去重+驗證+至少一角色+最後一位 admin 保護），消除非原子鎖死風險
--   4) 許願/問題 UPDATE 改為僅 admin（提出者不可繞前端改 admin 專屬欄位）
--   5) set_issue_resolved_at 補 INSERT 路徑（與 set_fr_closed_at 一致）
-- ============================================================

-- 1) 自助更新守衛：把 is_archived 納入受保護欄位
create or replace function public.guard_account_self_update()
returns trigger language plpgsql security definer set search_path = public
as $$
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
       select 1 from public.account_institutions
       where account_id = auth.uid() and institution_id = new.active_institution_id
     ) then
    raise exception '無權限切換到未加入的機構';
  end if;
  return new;
end;
$$;

-- 2) 指定帳號是否為「有效管理員」（啟用中且任一有效角色為系統角色）
create or replace function public.account_is_admin(p_account uuid)
returns boolean
language sql stable security definer set search_path = public
as $$
  select exists (select 1 from public.accounts where id = p_account and status = 'active')
     and exists (
       select 1 from public.roles r
       where r.is_system
         and ( r.id = (select role_id from public.accounts where id = p_account)
               or r.id in (select role_id from public.account_roles where account_id = p_account) )
     );
$$;

-- 3a) 交易式重建角色（僅 service_role 或 admin 可呼叫）
create or replace function public.admin_set_account_roles(p_account uuid, p_role_ids uuid[])
returns void
language plpgsql security definer set search_path = public
as $$
declare v_ids uuid[];
begin
  if not (auth.uid() is null or public.is_admin()) then
    raise exception '無權限';
  end if;
  select array(select distinct x from unnest(coalesce(p_role_ids, '{}'::uuid[])) x) into v_ids;
  if v_ids is null or array_length(v_ids, 1) is null then
    raise exception '每個帳號至少需保留一個角色';
  end if;
  if (select count(*) from public.roles where id = any(v_ids)) <> array_length(v_ids, 1) then
    raise exception '指定的角色不存在';
  end if;
  -- 最後一位系統管理員保護
  if public.account_is_admin(p_account)
     and not exists (select 1 from public.roles where id = any(v_ids) and is_system)
     and not exists (
       select 1 from public.accounts a
       where a.id <> p_account and a.status = 'active'
         and ( exists (select 1 from public.roles r where r.id = a.role_id and r.is_system)
               or exists (select 1 from public.account_roles ar join public.roles r on r.id = ar.role_id
                          where ar.account_id = a.id and r.is_system) )
     ) then
    raise exception '不可移除最後一位系統管理員的管理權';
  end if;
  delete from public.account_roles where account_id = p_account;
  insert into public.account_roles (account_id, role_id) select p_account, unnest(v_ids);
  update public.accounts set role_id = v_ids[1] where id = p_account;
end;
$$;

-- 3b) 交易式重建機構
create or replace function public.admin_set_account_institutions(p_account uuid, p_inst_ids uuid[])
returns void
language plpgsql security definer set search_path = public
as $$
declare v_ids uuid[];
begin
  if not (auth.uid() is null or public.is_admin()) then
    raise exception '無權限';
  end if;
  select array(select distinct x from unnest(coalesce(p_inst_ids, '{}'::uuid[])) x) into v_ids;
  if array_length(v_ids, 1) is not null
     and (select count(*) from public.institutions where id = any(v_ids)) <> array_length(v_ids, 1) then
    raise exception '指定的機構不存在';
  end if;
  delete from public.account_institutions where account_id = p_account;
  if array_length(v_ids, 1) is not null then
    insert into public.account_institutions (account_id, institution_id) select p_account, unnest(v_ids);
  end if;
  update public.accounts
    set active_institution_id = case
      when active_institution_id = any(coalesce(v_ids, '{}'::uuid[])) then active_institution_id
      when array_length(v_ids, 1) is not null then v_ids[1]
      else null end
    where id = p_account;
end;
$$;

-- 4) 許願/問題 UPDATE 改為僅 admin（前端本就只給 admin 操作；杜絕提出者繞 API 改 admin 專屬欄位）
drop policy if exists fr_update on public.feature_requests;
create policy fr_update on public.feature_requests
  for update to authenticated
  using (public.is_admin()) with check (public.is_admin());

drop policy if exists ir_update on public.issue_reports;
create policy ir_update on public.issue_reports
  for update to authenticated
  using (public.is_admin()) with check (public.is_admin());

-- 5) set_issue_resolved_at 也處理 INSERT（與 set_fr_closed_at 一致）
create or replace function public.set_issue_resolved_at()
returns trigger language plpgsql as $$
begin
  if new.status = 'fixed' then
    if tg_op = 'INSERT' or old.status is distinct from 'fixed' then
      new.resolved_at = now();
    end if;
  else
    new.resolved_at = null;
  end if;
  return new;
end;
$$;
drop trigger if exists trg_issue_reports_resolved on public.issue_reports;
create trigger trg_issue_reports_resolved
  before insert or update on public.issue_reports
  for each row execute function public.set_issue_resolved_at();
