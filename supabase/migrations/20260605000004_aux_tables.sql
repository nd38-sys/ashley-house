-- ============================================================
-- 0004 輔助模組資料表
--   feature_requests / issue_reports / dev_todos / dev_history
--   manual_cases / system_docs / menu_items
-- ============================================================

-- ---------- 許願清單 ----------
create table public.feature_requests (
  id           uuid primary key default gen_random_uuid(),
  title        text not null,
  side         text check (side in ('front','back')),          -- 前台/後台
  request_type text,                                           -- 新功能/改善/問題修復
  block_name   text,
  description  text,
  attachments  jsonb not null default '[]'::jsonb,
  status       text not null default 'pending'
                 check (status in ('pending','evaluating','preparing','in_progress','done','rejected')),
  admin_note   text,
  created_by   uuid references public.accounts(id) on delete set null,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);

-- ---------- 問題反饋 ----------
create table public.issue_reports (
  id          uuid primary key default gen_random_uuid(),
  title       text not null,
  area        text,
  severity    text check (severity in ('low','medium','high','urgent')),
  steps       text,                       -- 重現步驟
  expected    text,                       -- 預期行為
  actual      text,                       -- 實際行為
  attachments jsonb not null default '[]'::jsonb,
  status      text not null default 'processing'
                check (status in ('processing','fixed','wontfix')),
  created_by  uuid references public.accounts(id) on delete set null,
  created_at  timestamptz not null default now(),
  resolved_at timestamptz                 -- 標記為已修復時自動填入，用以算處理時長
);

-- ---------- 代辦事項 ----------
create table public.dev_todos (
  id           uuid primary key default gen_random_uuid(),
  title        text not null,
  category     text,
  priority     text not null default 'medium' check (priority in ('low','medium','high')),
  description  text,
  attachments  jsonb not null default '[]'::jsonb,
  is_done      boolean not null default false,
  completed_at timestamptz,
  created_by   uuid references public.accounts(id) on delete set null,
  created_at   timestamptz not null default now()
);

-- ---------- 開發歷程 ----------
create table public.dev_history (
  id             uuid primary key default gen_random_uuid(),
  title          text not null,
  event_date     date not null default current_date,
  category       text,
  tags           jsonb not null default '[]'::jsonb,
  source_project text,
  user_need      text,    -- 使用者需求
  ai_action      text,    -- AI/工程師動作
  tech_note      text,    -- 技術備註
  created_by     uuid references public.accounts(id) on delete set null,
  created_at     timestamptz not null default now()
);

-- ---------- 使用手冊 ----------
create table public.manual_cases (
  id         uuid primary key default gen_random_uuid(),
  category   text not null,
  role_tag   text,
  scenario   text,                                   -- 情境描述
  steps      text,                                   -- 操作步驟（可含路徑代碼塊）
  tips       jsonb not null default '[]'::jsonb,     -- [{type:'blue'|'red'|'grey', text:'...'}]
  sort_order int  not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- ---------- 系統文件 ----------
create table public.system_docs (
  id         uuid primary key default gen_random_uuid(),
  section    text not null,        -- 路由 / 資料表 / 業務規則 / API hooks / Skill 摘要
  title      text not null,
  content    text,
  sort_order int  not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- ---------- 選單管理 ----------
create table public.menu_items (
  id            uuid primary key default gen_random_uuid(),
  name          text not null,
  icon          text,
  target_path   text,
  open_type     text not null default 'internal' check (open_type in ('internal','external')),
  parent_id     uuid references public.menu_items(id) on delete cascade,
  sort_order    int  not null default 0,
  is_enabled    boolean not null default true,
  visible_roles jsonb not null default '[]'::jsonb,   -- 角色 id 字串陣列；空陣列＝所有角色可見
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);

-- ---------- 觸發器：updated_at ----------
create trigger trg_feature_requests_updated_at before update on public.feature_requests
  for each row execute function public.set_updated_at();
create trigger trg_manual_cases_updated_at before update on public.manual_cases
  for each row execute function public.set_updated_at();
create trigger trg_system_docs_updated_at before update on public.system_docs
  for each row execute function public.set_updated_at();
create trigger trg_menu_items_updated_at before update on public.menu_items
  for each row execute function public.set_updated_at();

-- ---------- 觸發器：代辦完成時間 ----------
create or replace function public.set_todo_completed_at()
returns trigger language plpgsql as $$
begin
  if new.is_done = true and (old.is_done is distinct from true) then
    new.completed_at = now();
  elsif new.is_done = false then
    new.completed_at = null;
  end if;
  return new;
end;
$$;
create trigger trg_dev_todos_completed before update on public.dev_todos
  for each row execute function public.set_todo_completed_at();

-- ---------- 觸發器：問題反饋解決時間 ----------
create or replace function public.set_issue_resolved_at()
returns trigger language plpgsql as $$
begin
  if new.status = 'fixed' and (old.status is distinct from 'fixed') then
    new.resolved_at = now();
  elsif new.status <> 'fixed' then
    new.resolved_at = null;
  end if;
  return new;
end;
$$;
create trigger trg_issue_reports_resolved before update on public.issue_reports
  for each row execute function public.set_issue_resolved_at();
