-- 全域開關：ai_triage_enabled（AI 自動分類/派工）
--   預設關。介面在「環境參數」頁的「AI 自動分類／派工」開關；讀取於 useIssueTriage()。
--   接上地端 AI 後把此值設 true 即啟用，無需改動問題反饋流程。
insert into public.system_settings (key, value)
values ('ai_triage_enabled', 'false'::jsonb)
on conflict (key) do nothing;
