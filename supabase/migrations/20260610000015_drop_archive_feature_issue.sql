-- 許願清單(feature_requests) / 問題反饋(issue_reports) 改為「直接刪除」(admin)，移除封存欄位。
-- 註：帳號 accounts 的 is_archived 仍保留——這是稽核鐵則「停用帳號不刪除、保留紀錄」，不可改成真刪除。
-- DELETE 的 RLS 政策 fr_delete / ir_delete 已是 is_admin()，沿用即可。

alter table public.feature_requests drop column if exists is_archived;
alter table public.issue_reports drop column if exists is_archived;

-- 使用手冊：原「封存許願單／問題單」條目改為刪除說明
update public.manual_cases
  set scenario = '刪除許願單／問題單',
      steps = E'在左側選單點「許願清單」或「問題反饋」。\n• 管理員可在每列點「刪除」直接移除該筆（不可復原）。\n• 一般使用者沒有刪除權限。'
  where id = '1ae2995f-a660-4162-8b12-2e4bbebefca0';
