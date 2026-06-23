-- ============================================================
-- 0011 多機構 + 部門 + 多角色（權限核心升級）
--   設計原則（安全第一）：
--   - has_permission(模組,動作) 的「對外簽章」完全不變 → 既有 ~10 條 RLS、前端零改動。
--   - 角色改成「一帳號可多角色」：account_roles 多對多。
--     有效角色集合 = 主要角色(accounts.role_id) ∪ account_roles 附加角色。
--     登入後權限 = 所有有效角色的「聯集(OR)」。
--   - is_admin()/has_permission() 改讀「有效角色集合」；因集合一定含主要角色 role_id，
--     既有資料(只有 role_id、account_roles 空) 行為與升級前「完全相同」→ 向後相容、admin 不會鎖死。
--   - 機構：account_institutions 多對多；accounts.active_institution_id = 目前所在機構。
--     提供 current_institution_id()/same_institution() 供未來業務表做資料隔離 RLS。
--   - 稽核模組(log_audit/prevent_audit_mutation/audit_logs/既有 trg_audit_*) 完全不碰；
--     新表只「呼叫」現成 log_audit() 掛稽核，符合 CLAUDE.md 新模組稽核規則。
--   - 本檔以「新 migration」方式 CREATE OR REPLACE 既有函式，未就地改 0002/0003（符合 migration 規範）。
-- ============================================================

-- ---------- 1) 機構 ----------
create table public.institutions (
  id          uuid primary key default gen_random_uuid(),
  name        text not null unique,
  code        text unique,
  is_active   boolean not null default true,
  sort_order  int not null default 0,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

-- ---------- 2) 部門（大部門：HR/財務/照護…，MIS 可隨時增刪） ----------
create table public.departments (
  id          uuid primary key default gen_random_uuid(),
  name        text not null unique,
  icon        text,
  description text,
  is_active   boolean not null default true,
  sort_order  int not null default 0,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

-- ---------- 3) 帳號 × 角色（多對多；一人可多角色，權限聯集） ----------
create table public.account_roles (
  account_id uuid not null references public.accounts(id) on delete cascade,
  role_id    uuid not null references public.roles(id)    on delete restrict,
  created_at timestamptz not null default now(),
  primary key (account_id, role_id)
);
create index idx_account_roles_account on public.account_roles(account_id);
create index idx_account_roles_role    on public.account_roles(role_id);

-- ---------- 4) 帳號 × 機構（多對多） ----------
create table public.account_institutions (
  account_id     uuid not null references public.accounts(id)     on delete cascade,
  institution_id uuid not null references public.institutions(id) on delete restrict,
  created_at     timestamptz not null default now(),
  primary key (account_id, institution_id)
);
create index idx_account_institutions_account on public.account_institutions(account_id);

-- ---------- 5) accounts 增加「目前所在機構」 ----------
alter table public.accounts
  add column active_institution_id uuid references public.institutions(id) on delete set null;

-- updated_at 觸發器（沿用現成 set_updated_at）
create trigger trg_institutions_updated_at
  before update on public.institutions
  for each row execute function public.set_updated_at();
create trigger trg_departments_updated_at
  before update on public.departments
  for each row execute function public.set_updated_at();

-- ---------- 6) 回填：把現有帳號的主要角色寫進 account_roles ----------
-- （升級前資料的相容處理；fresh `db reset` 時 accounts 為空＝no-op。放在稽核觸發器建立「之前」避免噪音。）
insert into public.account_roles (account_id, role_id)
  select id, role_id from public.accounts where role_id is not null
  on conflict do nothing;

-- ---------- 7) 有效角色集合（主要角色 ∪ 附加角色），SECURITY DEFINER 繞 RLS、防遞迴 ----------
create or replace function public.current_role_ids()
returns setof uuid
language sql stable security definer set search_path = public
as $$
  select role_id from public.accounts
    where id = auth.uid() and role_id is not null
  union
  select role_id from public.account_roles
    where account_id = auth.uid();
$$;

-- ---------- 8) 重寫 is_admin（讀「有效角色集合」；集合含主要角色 → 向後相容、不鎖死） ----------
create or replace function public.is_admin()
returns boolean
language sql stable security definer set search_path = public
as $$
  select exists (
           select 1 from public.accounts
           where id = auth.uid() and status = 'active'
         )
     and exists (
           select 1 from public.roles r
           where r.id in (select public.current_role_ids())
             and r.is_system = true
         );
$$;

-- ---------- 9) 重寫 has_permission（簽章不變；聯集所有有效角色） ----------
create or replace function public.has_permission(p_module text, p_action text)
returns boolean
language plpgsql stable security definer set search_path = public
as $$
declare
  v_active boolean;
begin
  select (status = 'active') into v_active
  from public.accounts where id = auth.uid();
  if v_active is not true then
    return false;
  end if;

  -- admin（任一有效角色為系統角色）一律全開
  if public.is_admin() then
    return true;
  end if;

  -- 聯集：任一有效角色對此模組此動作有權限即 true
  return exists (
    select 1 from public.role_permissions rp
    where rp.role_id in (select public.current_role_ids())
      and rp.module_key = p_module
      and case p_action
            when 'view'   then rp.can_view
            when 'create' then rp.can_create
            when 'edit'   then rp.can_edit
            when 'delete' then rp.can_delete
            else false
          end
  );
end;
$$;

-- ---------- 10) 機構情境輔助（給未來業務表 RLS 用） ----------
create or replace function public.current_institution_id()
returns uuid
language sql stable security definer set search_path = public
as $$
  select active_institution_id from public.accounts where id = auth.uid();
$$;

create or replace function public.same_institution(p_institution uuid)
returns boolean
language sql stable security definer set search_path = public
as $$
  select public.is_admin()
      or p_institution is not distinct from public.current_institution_id();
$$;

-- ---------- 11) accounts 自助更新防護：維持原規則 + 切換機構僅限「已加入的機構」 ----------
create or replace function public.guard_account_self_update()
returns trigger language plpgsql security definer set search_path = public
as $$
begin
  if auth.uid() is null then
    return new;          -- service_role / 後端腳本
  end if;
  if public.is_admin() then
    return new;          -- admin
  end if;
  if new.id <> auth.uid() then
    raise exception '無權限修改其他帳號';
  end if;
  if new.employee_no is distinct from old.employee_no
     or new.name    is distinct from old.name
     or new.role_id is distinct from old.role_id
     or new.status  is distinct from old.status then
    raise exception '無權限變更帳號的受保護欄位';
  end if;
  if new.must_change_password is distinct from old.must_change_password
     and new.must_change_password = true then
    raise exception '無權限設定強制改密碼旗標';
  end if;
  -- 切換機構：只能切到「自己有加入」的機構（右上角切換機構用）
  if new.active_institution_id is distinct from old.active_institution_id
     and new.active_institution_id is not null
     and not exists (
       select 1 from public.account_institutions
       where account_id = auth.uid()
         and institution_id = new.active_institution_id
     ) then
    raise exception '無權限切換到未加入的機構';
  end if;
  return new;
end;
$$;

-- ---------- 12) 新表 RLS ----------
alter table public.institutions         enable row level security;
alter table public.departments          enable row level security;
alter table public.account_roles        enable row level security;
alter table public.account_institutions enable row level security;

-- institutions：名稱非敏感、所有登入者可讀（切換器/顯示）；管理需 'institutions' 權限
create policy institutions_select on public.institutions
  for select to authenticated using (true);
create policy institutions_insert on public.institutions
  for insert to authenticated with check (public.has_permission('institutions','create'));
create policy institutions_update on public.institutions
  for update to authenticated
    using (public.has_permission('institutions','edit'))
    with check (public.has_permission('institutions','edit'));
create policy institutions_delete on public.institutions
  for delete to authenticated using (public.has_permission('institutions','delete'));

-- departments：同上，管理需 'departments' 權限
create policy departments_select on public.departments
  for select to authenticated using (true);
create policy departments_insert on public.departments
  for insert to authenticated with check (public.has_permission('departments','create'));
create policy departments_update on public.departments
  for update to authenticated
    using (public.has_permission('departments','edit'))
    with check (public.has_permission('departments','edit'));
create policy departments_delete on public.departments
  for delete to authenticated using (public.has_permission('departments','delete'));

-- account_roles：本人可讀自己的角色（建選單用）或有 accounts 檢視權限者。
-- ★ 指派角色＝發放權限，故「寫入」需『角色權限(role-permissions)』編輯權，而非較廣的 accounts 編輯權，
--   避免帳號管理員自行/替人發放任意角色（含 admin）造成提權。
create policy account_roles_select on public.account_roles
  for select to authenticated
    using (account_id = auth.uid() or public.has_permission('accounts','view'));
create policy account_roles_insert on public.account_roles
  for insert to authenticated with check (public.has_permission('role-permissions','edit'));
create policy account_roles_delete on public.account_roles
  for delete to authenticated using (public.has_permission('role-permissions','edit'));

-- account_institutions：本人可讀自己的；指派（管理他人歸屬）需 accounts 編輯權；自己的歸屬不可自改（見 12b）。
create policy account_institutions_select on public.account_institutions
  for select to authenticated
    using (account_id = auth.uid() or public.has_permission('accounts','view'));
create policy account_institutions_insert on public.account_institutions
  for insert to authenticated with check (public.has_permission('accounts','edit'));
create policy account_institutions_delete on public.account_institutions
  for delete to authenticated using (public.has_permission('accounts','edit'));

-- ---------- 12b) 防越權硬性防護（即使有上述權限，非 admin 仍受限） ----------
-- 角色指派：非 admin 不可「改自己的角色」或「指派系統(admin)角色」→ 杜絕自我提權/竊取 admin。
create or replace function public.guard_account_roles()
returns trigger language plpgsql security definer set search_path = public
as $$
declare
  v_account uuid := coalesce(new.account_id, old.account_id);
  v_role    uuid := coalesce(new.role_id, old.role_id);
begin
  if auth.uid() is null or public.is_admin() then
    if tg_op = 'DELETE' then return old; else return new; end if;
  end if;
  if v_account = auth.uid() then
    raise exception '無權限變更自己的角色';
  end if;
  if exists (select 1 from public.roles where id = v_role and is_system = true) then
    raise exception '無權限指派系統管理員角色';
  end if;
  if tg_op = 'DELETE' then return old; else return new; end if;
end;
$$;
create trigger trg_guard_account_roles
  before insert or delete on public.account_roles
  for each row execute function public.guard_account_roles();

-- 機構歸屬：非 admin 不可變更「自己的」機構歸屬 → 杜絕自行擴張可見資料範圍（再切換進去）。
create or replace function public.guard_account_institutions()
returns trigger language plpgsql security definer set search_path = public
as $$
declare
  v_account uuid := coalesce(new.account_id, old.account_id);
begin
  if auth.uid() is null or public.is_admin() then
    if tg_op = 'DELETE' then return old; else return new; end if;
  end if;
  if v_account = auth.uid() then
    raise exception '無權限變更自己的機構歸屬';
  end if;
  if tg_op = 'DELETE' then return old; else return new; end if;
end;
$$;
create trigger trg_guard_account_institutions
  before insert or delete on public.account_institutions
  for each row execute function public.guard_account_institutions();

-- ---------- 13) 新表掛稽核（呼叫現成 log_audit；符合 CLAUDE.md 新模組稽核規則） ----------
create trigger trg_audit_institutions
  after insert or update or delete on public.institutions
  for each row execute function public.log_audit();
create trigger trg_audit_departments
  after insert or update or delete on public.departments
  for each row execute function public.log_audit();
create trigger trg_audit_account_roles
  after insert or update or delete on public.account_roles
  for each row execute function public.log_audit();
create trigger trg_audit_account_institutions
  after insert or update or delete on public.account_institutions
  for each row execute function public.log_audit();

-- ---------- 14) 更新「依賴單一角色」的兩條既有 RLS（改用有效角色集合） ----------
-- 多角色的人必須讀得到「自己所有角色」的權限，否則選單/路由守衛會缺項。
drop policy if exists role_permissions_select on public.role_permissions;
create policy role_permissions_select on public.role_permissions
  for select to authenticated
    using (
      public.is_admin()
      or role_id in (select public.current_role_ids())
    );

-- 選單可見性：visible_roles 命中「任一」有效角色即可見。
drop policy if exists menu_select on public.menu_items;
create policy menu_select on public.menu_items
  for select to authenticated
    using (
      public.is_admin()
      or (
        is_enabled = true
        and (
          jsonb_array_length(coalesce(visible_roles, '[]'::jsonb)) = 0
          or exists (
            select 1 from public.current_role_ids() rid
            where rid::text in (select jsonb_array_elements_text(visible_roles))
          )
        )
      )
    );
