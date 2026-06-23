-- ============================================================
-- 0013 預設機構 + 全域格式設定 + 既有帳號回填機構
--   以 replica 暫停觸發器，避免 bootstrap 寫進稽核日誌（沿用 0006 模式）。
-- ============================================================
set session_replication_role = replica;

-- 預設機構：愛愛院（固定 UUID 方便引用；seed.mjs 會把 admin 加入此機構）
insert into public.institutions (id, name, code, sort_order) values
  ('a0000000-0000-0000-0000-000000000001', '愛愛院', 'aiai', 1)
on conflict (id) do nothing;

-- 全域格式設定（單一 key 存所有格式選項；各模組透過 useFormat 共用）
insert into public.system_settings (key, value) values
  ('global_format', $${
     "date":   {"era": "western", "weekday": "zh"},
     "number": {"thousands": true, "currency": false, "rounding": "round"},
     "axis":   {"direction": "ltr"},
     "voice":  {"lang": "zh-TW"}
   }$$::jsonb)
on conflict (key) do nothing;

-- 既有帳號回填：加入愛愛院、預設目前機構＝愛愛院
-- （fresh `db reset` 時 accounts 為空＝no-op；admin 由 scripts/seed.mjs 另外補上）
insert into public.account_institutions (account_id, institution_id)
  select id, 'a0000000-0000-0000-0000-000000000001' from public.accounts
  on conflict do nothing;

update public.accounts
  set active_institution_id = 'a0000000-0000-0000-0000-000000000001'
  where active_institution_id is null;

set session_replication_role = origin;
