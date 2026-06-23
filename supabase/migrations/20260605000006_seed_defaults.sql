-- ============================================================
-- 0006 預設資料（bootstrap）
--   admin 角色（is_system，不可刪）、開發者角色、開發者權限、環境參數預設值。
--   admin 因 is_admin() 一律有權限，故不需逐筆 permission 列。
--   以 session_replication_role=replica 暫停觸發器，避免 bootstrap 寫進稽核日誌。
-- ============================================================

set session_replication_role = replica;

-- 角色（固定 UUID 方便引用）
insert into public.roles (id, name, description, is_system) values
  ('00000000-0000-0000-0000-000000000001', 'admin',   '系統管理員（MIS），不可刪除', true),
  ('00000000-0000-0000-0000-000000000002', '開發者',  '開發團隊：可使用代辦事項與開發歷程', false)
on conflict (id) do nothing;

-- 開發者權限：代辦事項、開發歷程（四個動作全開）
insert into public.role_permissions (role_id, module_key, can_view, can_create, can_edit, can_delete) values
  ('00000000-0000-0000-0000-000000000002', 'dev-todos',   true, true, true, true),
  ('00000000-0000-0000-0000-000000000002', 'dev-history', true, true, true, true)
on conflict (role_id, module_key) do nothing;

-- 環境參數預設值
insert into public.system_settings (key, value) values
  ('default_theme',           '"system"'::jsonb),
  ('onboarding_tour_enabled', 'true'::jsonb),
  ('idle_timeout_seconds',    '360'::jsonb)
on conflict (key) do nothing;

set session_replication_role = origin;
