-- ============================================================
-- 0012 功能欄位擴充
--   全部「只加欄位」(可空/帶預設)，不動既有欄位與政策，現有 RLS 自然涵蓋新欄位。
--   1) 許願清單：結案日（提出日沿用 created_at）
--   2) 問題反饋：問題類別(三選一) + AI 自動派工接口欄位（先做接口，暫不接 AI）
--   3) 使用手冊：對應模組 module_key（依權限顯示）
--   4) 選單項目：所屬大部門 department_id
-- ============================================================

-- ---------- 1) 許願清單：結案日 ----------
-- 狀態進入 done/rejected 自動填結案日；退回非結案狀態則清空。提出日直接用既有 created_at。
alter table public.feature_requests add column closed_at timestamptz;

create or replace function public.set_fr_closed_at()
returns trigger language plpgsql as $$
begin
  if new.status in ('done','rejected') then
    if old is null or old.status is distinct from new.status then
      new.closed_at = now();
    end if;
  else
    new.closed_at = null;
  end if;
  return new;
end;
$$;

create trigger trg_fr_closed_at
  before insert or update on public.feature_requests
  for each row execute function public.set_fr_closed_at();

-- ---------- 2) 問題反饋：類別 + AI 派工接口欄位 ----------
alter table public.issue_reports
  add column category        text check (category in ('user_operation','program_logic','database')),
  add column ai_category     text,        -- AI 建議類別（之後地端 AI 填）
  add column ai_suggestion   text,        -- AI 建議說明
  add column ai_triaged_at   timestamptz, -- AI 判讀時間
  add column dispatch_target text;        -- 派工對象（之後接派工流程）

-- ---------- 3) 使用手冊：對應模組（null=通用、人人可見；非 null=依該模組權限顯示） ----------
alter table public.manual_cases add column module_key text;

-- ---------- 4) 選單項目：所屬大部門 ----------
alter table public.menu_items
  add column department_id uuid references public.departments(id) on delete set null;
