-- ============================================================
-- 0009 許願清單 / 問題反饋：封存（軟刪除，保留可追溯）
--   admin 不再「真刪」，改成標記 is_archived=true（隱藏但保留紀錄）。
--   更新權限沿用既有 RLS（admin 可更新），不需新增 policy。
-- ============================================================
alter table public.feature_requests add column if not exists is_archived boolean not null default false;
alter table public.issue_reports   add column if not exists is_archived boolean not null default false;

create index if not exists idx_fr_archived on public.feature_requests(is_archived);
create index if not exists idx_ir_archived on public.issue_reports(is_archived);
