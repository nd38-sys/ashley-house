-- 機構招牌：為 institutions 增加 app_name / logo 欄位。
-- 登入頁固定用 src/config/brand.js；登入後 Header 顯示「目前機構」的 app_name / logo。
alter table public.institutions
  add column if not exists app_name text,
  add column if not exists logo text;

-- 既有機構補上預設招牌（之後可在「機構管理」修改）。
update public.institutions set app_name = '愛愛院茹系統' where name = '愛愛院' and app_name is null;
update public.institutions set app_name = '東明茹系統'  where name = '東明'  and app_name is null;
