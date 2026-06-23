-- ============================================================
-- 0001 核心資料表：roles / accounts / role_permissions
--                  / audit_logs / system_settings
-- 命名 snake_case；每張表都會在 0003 開啟 RLS。
-- ============================================================

create extension if not exists pgcrypto;

-- ---------- 角色 ----------
create table public.roles (
  id          uuid primary key default gen_random_uuid(),
  name        text not null unique,           -- 如 admin、護理師、開發者
  description text,
  is_system   boolean not null default false, -- admin = true，永不可刪
  created_at  timestamptz not null default now()
);

-- ---------- 帳號 ----------
-- accounts.id 與 auth.users.id 一致（建立帳號時由 Edge Function 同步寫入），
-- 之後 RLS 用 auth.uid() = accounts.id 判斷「就是這個人」。
create table public.accounts (
  id                   uuid primary key references auth.users(id) on delete cascade,
  employee_no          text not null unique,                 -- 員工編號＝登入帳號
  name                 text not null,
  role_id              uuid references public.roles(id) on delete restrict,
  status               text not null default 'active'
                         check (status in ('active','disabled')),
  must_change_password boolean not null default true,        -- 首登或被重設後為 true
  theme_preference     text not null default 'system'
                         check (theme_preference in ('system','light','dark')),
  created_at           timestamptz not null default now(),
  updated_at           timestamptz not null default now()
);
create index idx_accounts_role on public.accounts(role_id);
create index idx_accounts_employee_no on public.accounts(employee_no);

-- ---------- 權限矩陣（角色 × 模組 × 動作） ----------
create table public.role_permissions (
  id         uuid primary key default gen_random_uuid(),
  role_id    uuid not null references public.roles(id) on delete cascade,
  module_key text not null,                  -- 見開發手冊 §2.3
  can_view   boolean not null default false,
  can_create boolean not null default false,
  can_edit   boolean not null default false,
  can_delete boolean not null default false,
  unique (role_id, module_key)
);
create index idx_role_permissions_role on public.role_permissions(role_id);

-- ---------- 稽核日誌（append-only，只能新增與查看） ----------
create table public.audit_logs (
  id                uuid primary key default gen_random_uuid(),
  created_at        timestamptz not null default now(),
  actor_employee_no text,            -- 操作人員工編號
  actor_name        text,            -- 操作人姓名
  action            text not null,   -- create_account / reset_password / update_permission ...
  target            text,            -- 對象（帳號/角色 id 等）
  detail            jsonb not null default '{}'::jsonb
);
create index idx_audit_created on public.audit_logs(created_at desc);
create index idx_audit_action on public.audit_logs(action);
create index idx_audit_actor on public.audit_logs(actor_employee_no);

-- ---------- 環境參數（key-value） ----------
create table public.system_settings (
  key        text primary key,   -- default_theme / onboarding_tour_enabled / idle_timeout_seconds
  value      jsonb not null,
  updated_at timestamptz not null default now()
);
