-- ============================================================
-- 0014 帳號封存（軟刪除）
--   「刪除」做成封存：永久保留紀錄、登入封鎖、預設從清單隱藏（可顯示/取消封存）。
--   只加一個 nullable-with-default 欄位，不動既有欄位/政策；admin 仍可讀(顯示已封存)。
-- ============================================================
alter table public.accounts add column is_archived boolean not null default false;
create index idx_accounts_archived on public.accounts(is_archived);
