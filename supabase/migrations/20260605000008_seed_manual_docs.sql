-- ============================================================
-- 0008 使用手冊 / 系統文件 初始內容
--   （每完成一個功能，操作步驟寫入 manual_cases、技術資訊寫入 system_docs）
-- ============================================================

-- ---------- 使用手冊 ----------
insert into public.manual_cases (category, role_tag, scenario, steps, tips, sort_order) values
('登入', '所有人', '登入系統與首次更改密碼',
 E'1. 於登入頁輸入「員工編號」與「密碼」。\n2. 點密碼欄右側眼睛圖示可切換顯示/隱藏。\n3. 首次登入（或密碼被 MIS 重設）會自動跳到「設定新密碼」頁，改完才能使用。',
 '[{"type":"red","text":"登入失敗一律顯示「員工編號或密碼錯誤」，不會告訴你是哪個欄位錯（資安考量）。"},{"type":"blue","text":"啟動密碼為身分證末四碼（4 碼）；首次登入設定的新密碼需 6～16 碼。"}]'::jsonb, 1),

('帳號管理', 'MIS', '建立單一帳號',
 E'路徑：/dashboard/accounts\n1. 點右上「建立帳號」。\n2. 填員工編號、姓名、選角色、設啟動密碼（≥4碼）。\n3. 送出後該員工首次登入需強制改密碼。',
 '[{"type":"blue","text":"啟動密碼建議用身分證末四碼。"}]'::jsonb, 2),

('帳號管理', 'MIS', 'CSV 批次匯入帳號',
 E'路徑：/dashboard/accounts → CSV 批次匯入\n1. 點「下載範本」取得 CSV 格式。\n2. 欄位：employee_no, name, role, password。\n3. 上傳後可預覽逐筆檢查，再按「匯入」。',
 '[{"type":"blue","text":"role 需對應系統現有角色名稱，否則該列會被標為無效。"}]'::jsonb, 3),

('帳號管理', 'MIS', '重設密碼與停用帳號',
 E'路徑：/dashboard/accounts\n• 重設密碼：該列點「重設密碼」，設新密碼，對方下次登入需強制改。\n• 停用：點「停用」，帳號將無法登入。',
 '[{"type":"red","text":"停用＝保留紀錄、不刪除（離職人員可追溯）。系統管理員不可被停用。"}]'::jsonb, 4),

('角色權限', 'MIS', '新增角色與設定權限矩陣',
 E'路徑：/dashboard/role-permissions\n1. 左側點「新增」建立角色（如護理師、社工）。\n2. 選取角色後，在右側矩陣勾選各模組的檢視/新增/編輯/刪除。\n3. 沒有「檢視」權限的模組，使用者畫面上根本不會出現。',
 '[{"type":"grey","text":"Q：admin 可以刪除嗎？A：不行，admin 為系統角色固定保留、全權限。"}]'::jsonb, 5),

('稽核日誌', 'MIS', '查看稽核日誌',
 E'路徑：/dashboard/audit-logs\n• 可用操作人/動作關鍵字篩選，顯示最近 200 筆。',
 '[{"type":"red","text":"稽核日誌唯讀（append-only），無法修改或刪除。"}]'::jsonb, 6),

('環境參數', 'MIS', '調整全站行為',
 E'路徑：/dashboard/system-settings\n• 日夜模式預設、新手導覽開關、閒置自動登出秒數（預設 360 秒）。',
 '[{"type":"blue","text":"閒置倒數顯示於右上角；公用電腦建議維持較短秒數。"}]'::jsonb, 7),

('個人設定', '所有人', '修改密碼與日夜模式偏好',
 E'路徑：右上角頭像 → 個人設定\n• 可修改自己的密碼、選擇跟隨系統/日間/夜間。',
 '[]'::jsonb, 8),

('系統開發', '所有人', '提出許願與回報問題',
 E'• 許願清單 /dashboard/feature-requests：提出系統需求，可附檔，追蹤狀態。\n• 問題反饋 /dashboard/issue-reports：回報異常，可附截圖；管理員可看 4 張統計卡。',
 '[]'::jsonb, 9);

-- ---------- 系統文件 ----------
insert into public.system_docs (section, title, content, sort_order) values
('路由', '路由總表',
 E'/login 登入\n/change-password 強制改密碼\n/dashboard 首頁\n/dashboard/accounts 帳號管理\n/dashboard/role-permissions 角色權限\n/dashboard/audit-logs 稽核日誌\n/dashboard/system-settings 環境參數\n/dashboard/personal-settings 個人設定\n/dashboard/user-manual 使用手冊\n/dashboard/system-docs 系統文件\n/dashboard/feature-requests 許願清單\n/dashboard/issue-reports 問題反饋\n/dashboard/dev-todos 代辦事項\n/dashboard/dev-history 開發歷程\n/dashboard/menu-management 選單管理', 1),

('資料表', '資料表清單',
 E'核心：accounts、roles、role_permissions、audit_logs、system_settings\n輔助：feature_requests、issue_reports、dev_todos、dev_history、manual_cases、system_docs、menu_items\n每張表皆啟用 RLS；accounts.id 與 auth.users.id 一致。', 2),

('業務規則', 'Auth 方案（員工編號登入）',
 E'員工編號映射成固定假 Email：{員工編號}@aiai.local，餵給 Supabase Auth。\n前端使用者只看到員工編號。\nmust_change_password 控制首登/重設後是否強制改密碼。\n密碼方案（混合）：啟動密碼可為身分證末四碼（4 碼，由管理員建立時植入，Supabase 建立 API 不檢查長度）；但使用者自行變更或被 MIS 重設的密碼最短 6 碼（Supabase Auth 內建底線，設定無法調低於 6）。', 3),

('業務規則', '權限與 RLS',
 E'權限以 RLS 為準，前端只負責「不顯示」。\nis_admin() / has_permission(模組,動作) 兩個 DB 函式驅動所有 policy。\n無權限的模組在側邊欄與路由守衛都不會出現。', 4),

('業務規則', '稽核日誌 append-only（重要）',
 E'audit_logs 只能 INSERT 與 SELECT（admin）。\nUPDATE/DELETE 由 RLS 與觸發器雙重封鎖（連 service_role 都擋）。\n角色/權限/環境參數變更由 DB 觸發器自動寫入稽核。\n★ 上線後 AI 不可編修稽核日誌模組程式碼。', 5),

('API hooks', 'Edge Functions',
 E'admin-create-account：建立帳號（單筆/CSV 批次）\nadmin-reset-password：重設密碼\nadmin-set-account-status：停用/啟用\n以上需 Secret key、會驗證呼叫者為 admin、並寫稽核。', 6),

('Skill 摘要', '匯出 JSON (Skill)',
 E'系統文件頁可一鍵「匯出 JSON (Skill)」，輸出路由、資料表、文件內容，檔名含日期，供餵給 AI。', 7);
