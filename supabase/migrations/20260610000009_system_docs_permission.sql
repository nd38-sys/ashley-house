-- 修正：系統文件 RLS 改為依「角色權限」判定（與 modules.js 標記 access:'permission' 一致），不再僅限 admin。
-- 原本前端放行有 system-docs 權限的非 admin、但 RLS 只給 admin → 進到一片空白。改後前後端一致。
-- 註：system_docs 非稽核模組，可調整其 RLS。
drop policy if exists docs_select on public.system_docs;
drop policy if exists docs_insert on public.system_docs;
drop policy if exists docs_update on public.system_docs;
drop policy if exists docs_delete on public.system_docs;

create policy docs_select on public.system_docs for select
  using (public.is_admin() or public.has_permission('system-docs', 'view'));
create policy docs_insert on public.system_docs for insert
  with check (public.is_admin() or public.has_permission('system-docs', 'create'));
create policy docs_update on public.system_docs for update
  using (public.is_admin() or public.has_permission('system-docs', 'edit'))
  with check (public.is_admin() or public.has_permission('system-docs', 'edit'));
create policy docs_delete on public.system_docs for delete
  using (public.is_admin() or public.has_permission('system-docs', 'delete'));
