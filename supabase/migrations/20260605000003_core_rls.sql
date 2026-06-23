-- ============================================================
-- 0003 核心表 RLS
--   權限以 RLS 為準，不可只靠前端。
--   稽核日誌：select 僅 admin；永不允許 update / delete（另有觸發器雙保險）。
-- ============================================================

alter table public.roles            enable row level security;
alter table public.accounts         enable row level security;
alter table public.role_permissions enable row level security;
alter table public.audit_logs       enable row level security;
alter table public.system_settings  enable row level security;

-- ---------- roles ----------
-- 角色名稱非敏感：所有登入者可讀（畫面要顯示自己的角色名）。
create policy roles_select on public.roles
  for select to authenticated using (true);
create policy roles_insert on public.roles
  for insert to authenticated with check (public.has_permission('role-permissions','create'));
create policy roles_update on public.roles
  for update to authenticated
    using (public.has_permission('role-permissions','edit'))
    with check (public.has_permission('role-permissions','edit'));
-- 系統角色（admin）不可刪：條件排除 is_system
create policy roles_delete on public.roles
  for delete to authenticated
    using (public.has_permission('role-permissions','delete') and is_system = false);

-- ---------- accounts ----------
-- 看得到：自己，或有 accounts 檢視權限者（admin）。
create policy accounts_select on public.accounts
  for select to authenticated
    using (id = auth.uid() or public.has_permission('accounts','view'));
-- 更新：自己（受 guard 觸發器限制欄位），或有 accounts 編輯權限者。
create policy accounts_update on public.accounts
  for update to authenticated
    using (id = auth.uid() or public.has_permission('accounts','edit'))
    with check (id = auth.uid() or public.has_permission('accounts','edit'));
-- 不開放前端 insert / delete：
--   建立帳號需同步建立 auth 使用者 → 走 Edge Function（service_role 繞過 RLS）。
--   帳號只停用不刪除。

-- ---------- role_permissions ----------
-- 看得到：自己的角色權限（建選單/路由守衛用），或 admin 全部。
create policy role_permissions_select on public.role_permissions
  for select to authenticated
    using (
      public.is_admin()
      or role_id = (select role_id from public.accounts where id = auth.uid())
    );
create policy role_permissions_insert on public.role_permissions
  for insert to authenticated with check (public.has_permission('role-permissions','create'));
create policy role_permissions_update on public.role_permissions
  for update to authenticated
    using (public.has_permission('role-permissions','edit'))
    with check (public.has_permission('role-permissions','edit'));
create policy role_permissions_delete on public.role_permissions
  for delete to authenticated using (public.has_permission('role-permissions','delete'));

-- ---------- audit_logs ----------
-- 只有 admin 看得到；寫入由觸發器(SECURITY DEFINER)與 Edge Function(service_role)負責。
-- 不建立 update / delete policy → 一律拒絕（外加觸發器擋 service_role）。
create policy audit_logs_select on public.audit_logs
  for select to authenticated using (public.is_admin());

-- ---------- system_settings ----------
-- 所有登入者可讀（前端要套用日夜模式、閒置秒數等）；只有 admin 可改。
create policy system_settings_select on public.system_settings
  for select to authenticated using (auth.uid() is not null);
create policy system_settings_insert on public.system_settings
  for insert to authenticated with check (public.has_permission('system-settings','create'));
create policy system_settings_update on public.system_settings
  for update to authenticated
    using (public.has_permission('system-settings','edit'))
    with check (public.has_permission('system-settings','edit'));
create policy system_settings_delete on public.system_settings
  for delete to authenticated using (public.has_permission('system-settings','delete'));
