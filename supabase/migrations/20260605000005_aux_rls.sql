-- ============================================================
-- 0005 輔助模組 RLS（見開發手冊 §4.3）
-- ============================================================

alter table public.feature_requests enable row level security;
alter table public.issue_reports     enable row level security;
alter table public.dev_todos         enable row level security;
alter table public.dev_history       enable row level security;
alter table public.manual_cases      enable row level security;
alter table public.system_docs       enable row level security;
alter table public.menu_items        enable row level security;

-- ---------- 許願清單：登入者可提＋看自己；admin 全管 ----------
create policy fr_select on public.feature_requests
  for select to authenticated
    using (created_by = auth.uid() or public.is_admin());
create policy fr_insert on public.feature_requests
  for insert to authenticated
    with check (created_by = auth.uid());
create policy fr_update on public.feature_requests
  for update to authenticated
    using (public.is_admin() or created_by = auth.uid())
    with check (public.is_admin() or created_by = auth.uid());
create policy fr_delete on public.feature_requests
  for delete to authenticated using (public.is_admin());

-- ---------- 問題反饋：登入者可提＋看自己；admin 全管 ----------
create policy ir_select on public.issue_reports
  for select to authenticated
    using (created_by = auth.uid() or public.is_admin());
create policy ir_insert on public.issue_reports
  for insert to authenticated
    with check (created_by = auth.uid());
create policy ir_update on public.issue_reports
  for update to authenticated
    using (public.is_admin() or created_by = auth.uid())
    with check (public.is_admin() or created_by = auth.uid());
create policy ir_delete on public.issue_reports
  for delete to authenticated using (public.is_admin());

-- ---------- 代辦事項：開發團隊（dev-todos 權限） ----------
create policy todo_select on public.dev_todos
  for select to authenticated using (public.has_permission('dev-todos','view'));
create policy todo_insert on public.dev_todos
  for insert to authenticated
    with check (public.has_permission('dev-todos','create') and created_by = auth.uid());
create policy todo_update on public.dev_todos
  for update to authenticated
    using (public.has_permission('dev-todos','edit'))
    with check (public.has_permission('dev-todos','edit'));
create policy todo_delete on public.dev_todos
  for delete to authenticated using (public.has_permission('dev-todos','delete'));

-- ---------- 開發歷程：開發團隊（dev-history 權限） ----------
create policy hist_select on public.dev_history
  for select to authenticated using (public.has_permission('dev-history','view'));
create policy hist_insert on public.dev_history
  for insert to authenticated
    with check (public.has_permission('dev-history','create') and created_by = auth.uid());
create policy hist_update on public.dev_history
  for update to authenticated
    using (public.has_permission('dev-history','edit'))
    with check (public.has_permission('dev-history','edit'));
create policy hist_delete on public.dev_history
  for delete to authenticated using (public.has_permission('dev-history','delete'));

-- ---------- 使用手冊：所有登入者可看；admin 可寫 ----------
create policy manual_select on public.manual_cases
  for select to authenticated using (auth.uid() is not null);
create policy manual_insert on public.manual_cases
  for insert to authenticated with check (public.is_admin());
create policy manual_update on public.manual_cases
  for update to authenticated using (public.is_admin()) with check (public.is_admin());
create policy manual_delete on public.manual_cases
  for delete to authenticated using (public.is_admin());

-- ---------- 系統文件：僅 admin（§2.3） ----------
create policy docs_select on public.system_docs
  for select to authenticated using (public.is_admin());
create policy docs_insert on public.system_docs
  for insert to authenticated with check (public.is_admin());
create policy docs_update on public.system_docs
  for update to authenticated using (public.is_admin()) with check (public.is_admin());
create policy docs_delete on public.system_docs
  for delete to authenticated using (public.is_admin());

-- ---------- 選單管理：管理僅 admin；顯示依角色 ----------
-- 讀取：admin 全看；一般使用者只看「啟用中且自己角色可見（或未設限）」的項目。
create policy menu_select on public.menu_items
  for select to authenticated
    using (
      public.is_admin()
      or (
        is_enabled = true
        and (
          jsonb_array_length(coalesce(visible_roles, '[]'::jsonb)) = 0
          or (select role_id::text from public.accounts where id = auth.uid())
               in (select jsonb_array_elements_text(visible_roles))
        )
      )
    );
create policy menu_insert on public.menu_items
  for insert to authenticated with check (public.has_permission('menu-management','create'));
create policy menu_update on public.menu_items
  for update to authenticated
    using (public.has_permission('menu-management','edit'))
    with check (public.has_permission('menu-management','edit'));
create policy menu_delete on public.menu_items
  for delete to authenticated using (public.has_permission('menu-management','delete'));
