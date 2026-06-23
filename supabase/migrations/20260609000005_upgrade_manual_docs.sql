-- ============================================================
-- 0015 大後台升級的使用手冊 / 系統文件
--   manual_cases 以 module_key 標記，搭配前端依權限過濾（null=通用人人可見）。
--   manual_cases / system_docs 無稽核觸發器，INSERT 不寫稽核，無需 replica 包裝。
-- ============================================================

insert into public.manual_cases (category, role_tag, scenario, steps, tips, sort_order, module_key) values
('機構組織', 'MIS', '新增與管理機構',
 E'路徑：/dashboard/institutions（機構管理）\n• 按「新增機構」填名稱（如愛愛院、東明）、代碼、排序。\n• 用「啟用」開關停用不需要的機構（停用後不出現在切換清單，紀錄保留）。',
 '[{"type":"blue","text":"機構決定使用者看得到誰的資料；可隨時新增，不寫死。"}]'::jsonb, 20, 'institutions'),

('機構組織', 'MIS', '新增與管理部門',
 E'路徑：/dashboard/departments（部門管理）\n• 按「新增部門」填名稱（如 HR、財務、照護）、圖示（Lucide 名稱）、排序。\n• 各組開發的功能可在「選單管理」掛到某個部門底下，首頁就會以該部門分類顯示。',
 '[{"type":"blue","text":"部門是首頁大圖示分類的依據；掛在底下的功能會出現在首頁該部門卡片內。"}]'::jsonb, 21, 'departments'),

('帳號管理', 'MIS', '編輯帳號：指派多角色與多機構',
 E'路徑：/dashboard/accounts → 該列「編輯」\n• 角色可「多選」，登入後權限＝所有角色的聯集（例：身兼財務＋人資者勾兩個即可）。\n• 機構可多選；屬多機構者登入後可在右上角切換機構。\n• 建立帳號時也可直接指派機構。',
 '[{"type":"blue","text":"指派角色＝發放權限，需「角色權限」編輯權；一般帳號管理員不能自行加掛 admin。"}]'::jsonb, 22, 'accounts'),

('帳號管理', 'MIS', '封存帳號（取代刪除）',
 E'路徑：/dashboard/accounts → 該列「封存」\n• 封存＝保留紀錄但隱藏、並封鎖登入；可勾「顯示已封存」查看、再「取消封存」還原。\n• 系統管理員不可封存。',
 '[{"type":"grey","text":"本系統一律不真刪帳號（保留紀錄），停用與封存都可還原。"}]'::jsonb, 23, 'accounts'),

('登入', '所有人', '切換目前所在機構',
 E'若你被指派到多個機構，登入後右上角會出現「切換機構」下拉，選擇即切換目前所在機構。',
 '[{"type":"grey","text":"只屬於一個機構的人不會看到切換鈕，直接進該機構。"}]'::jsonb, 24, null),

('問題反饋', '所有人', '回報問題並選擇類別',
 E'路徑：/dashboard/issue-reports → 「回報問題」\n• 填標題、區域、嚴重度，並可選「問題類別」：使用者操作 / 程式邏輯 / 資料庫。\n• 管理員在「處理」可調整類別與狀態，未來會有 AI 自動建議分類。',
 '[{"type":"blue","text":"分類有助於日後自動派工給對的人。"}]'::jsonb, 25, 'issue-reports'),

('系統設定', 'MIS', '設定全域格式',
 E'路徑：/dashboard/format-settings（全域格式）\n• 設定日期（西元/民國、星期顯示）、數字（千分位、貨幣符號、進位）、數線方向、語音預設語言。\n• 儲存後全系統即時套用，各模組共用同一套格式。',
 '[{"type":"blue","text":"編輯需「環境參數」權限。"}]'::jsonb, 26, 'format-settings');

insert into public.system_docs (section, title, content, sort_order) values
('權限', '多角色聯集模型',
 E'一帳號可掛多角色（account_roles 多對多）。有效角色＝主要角色(accounts.role_id) ∪ account_roles。\nis_admin()/has_permission() 讀「有效角色集合」，登入後權限＝所有角色聯集。has_permission 簽章不變，既有 RLS 不受影響。\n指派角色受 role-permissions 權限保護，並有觸發器禁止非 admin 自我提權或指派系統角色。', 20),
('權限', '多機構與資料範圍',
 E'institutions / departments / account_institutions 為新表(皆 RLS+稽核)。accounts.active_institution_id＝目前所在機構。\ncurrent_institution_id()/same_institution() 供未來業務表做資料隔離 RLS 使用。機構只決定資料範圍，不改變角色權限。', 21),
('功能', '全域格式 useFormat（全站共用）',
 E'system_settings.global_format 存日期/數字/貨幣/數線/語音設定，由「全域格式」頁編輯、auth store 全站載入。\n各模組透過 useFormat() 取得 fmtDate/fmtDateTime/fmtNumber/fmtCurrency，改一處全站套用。', 22),
('功能', '問題反饋 AI 自動派工接口（預留）',
 E'issue_reports 加 category 與 ai_category/ai_suggestion/ai_triaged_at/dispatch_target。\nuseIssueTriage() 為單一接口，由 system_settings.ai_triage_enabled 開關控制；目前未接 AI（資料安全，未來接地端 AI）。接上時只需實作端點並開開關，不需改流程。', 23),
('功能', '首頁大部門 ICON 分類',
 E'首頁兩層：頂層大圖示＝使用者有權限的「系統模組群組」＋「業務部門(部門表，底下掛 menu_items)」；點進去看子功能。\n業務部門由各組在「選單管理」設定 menu_items.department_id 後自動出現。', 24);
