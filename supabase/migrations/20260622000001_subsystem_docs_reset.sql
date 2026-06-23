-- ============================================================
-- 子系統模板：使用手冊 / 系統文件 —— 只保留「子系統有的功能」，文字沿用母系統原文。
--   自動由母系統現行內容濾出（移除：帳號管理/角色權限/機構/部門/環境參數/全域格式/Edge Functions…）。
--   各單位日後可在「使用手冊 / 系統文件」頁自行增修自己系統的說明。
-- ============================================================

delete from public.manual_cases;
delete from public.system_docs;

-- ---------- 使用手冊（母系統原文，僅留子系統有的） ----------
insert into public.manual_cases (category, role_tag, scenario, steps, tips, sort_order, module_key) values ('登入', '所有人', '登入系統與首次更改密碼', '1. 於登入頁輸入「員工編號」與「密碼」。
2. 點密碼欄右側眼睛圖示可切換顯示/隱藏。
3. 首次登入（或密碼被 MIS 重設）會自動跳到「設定新密碼」頁，改完才能使用。', '[{"text":"登入失敗一律顯示「員工編號或密碼錯誤」，不會告訴你是哪個欄位錯（資安考量）。","type":"red"},{"text":"啟動密碼為身分證末四碼（4 碼）；首次登入設定的新密碼需 6～16 碼。","type":"blue"}]'::jsonb, 1, null);
insert into public.manual_cases (category, role_tag, scenario, steps, tips, sort_order, module_key) values ('稽核日誌', 'MIS', '查看稽核日誌', '在左側選單點「稽核日誌」。
• 可用操作人/動作關鍵字篩選，顯示最近 200 筆。', '[{"text":"稽核日誌唯讀（append-only），無法修改或刪除。","type":"red"}]'::jsonb, 6, 'audit-logs');
insert into public.manual_cases (category, role_tag, scenario, steps, tips, sort_order, module_key) values ('個人設定', '所有人', '修改密碼與日夜模式偏好', '路徑：右上角頭像 → 個人設定
• 可修改自己的密碼、選擇跟隨系統/日間/夜間。', '[]'::jsonb, 8, null);
insert into public.manual_cases (category, role_tag, scenario, steps, tips, sort_order, module_key) values ('系統開發', '所有人', '提出許願與回報問題', '• 許願清單（左側選單）：提出系統需求，可附檔，追蹤狀態。
• 問題反饋（左側選單）：回報異常，可附截圖；管理員可看 4 張統計卡。', '[]'::jsonb, 9, null);
insert into public.manual_cases (category, role_tag, scenario, steps, tips, sort_order, module_key) values ('個人設定', '所有人', '選擇自己的介面語言', '路徑：右上角頭像 → 個人設定 → 語言
• 選「跟隨全院預設」或自己的語言（繁體中文／English／印尼文）。
• 只影響你自己，不影響別人。', '[{"text":"語言因人而異，所以放在個人設定；全院預設由母系統統一設定。","type":"blue"},{"text":"目前語音輸入功能尚未開發，此設定為預留的語言偏好。","type":"grey"}]'::jsonb, 9, null);
insert into public.manual_cases (category, role_tag, scenario, steps, tips, sort_order, module_key) values ('系統開發', 'MIS', '刪除許願單／問題單', '在左側選單點「許願清單」或「問題反饋」。
• 管理員可在每列點「刪除」直接移除該筆（不可復原）。
• 一般使用者沒有刪除權限。', '[{"text":"刪除為真刪除、無法復原，請謹慎操作。","type":"red"}]'::jsonb, 10, null);
insert into public.manual_cases (category, role_tag, scenario, steps, tips, sort_order, module_key) values ('個人設定', '所有人', '新手導覽（系統介紹）', '• 第一次登入會自動跳出導覽，圈出「首頁、搜尋、個人設定」等共通介面，一步步說明。
• 看完或按「跳過」後就不再自動跳。
• 想再看一次：個人設定 →「重看新手導覽」。
• 是否顯示由母系統統一控制。', '[{"text":"導覽只介紹共通介面；各功能的詳細操作請看本使用手冊。","type":"grey"}]'::jsonb, 10, null);
insert into public.manual_cases (category, role_tag, scenario, steps, tips, sort_order, module_key) values ('選單管理', 'MIS', '調整側邊欄選單順序', '在左側選單點「選單管理」。
• 核心選單順序：在「核心選單順序」區塊，群組內可拖曳項目、用箭頭調整群組順序，按「儲存順序」→ 重新整理生效。', '[{"text":"只改顯示順序，不影響功能與權限；沒權限的項目仍不顯示。","type":"blue"}]'::jsonb, 11, 'menu-management');
insert into public.manual_cases (category, role_tag, scenario, steps, tips, sort_order, module_key) values ('問題反饋', '所有人', '回報問題並選擇類別', '在左側選單點「問題反饋」，點「回報問題」。
• 填標題、區域、嚴重度，並可選「問題類別」：使用者操作 / 程式邏輯 / 資料庫。
• 管理員在「處理」可調整類別與狀態，未來會有 AI 自動建議分類。', '[{"text":"分類有助於日後自動派工給對的人。","type":"blue"}]'::jsonb, 25, 'issue-reports');

-- ---------- 系統文件（母系統原文，僅留子系統有的） ----------
insert into public.system_docs (section, title, content, sort_order) values ('業務規則', 'Auth 方案（員工編號登入）', '員工編號映射成固定假 Email：{員工編號}@aiai.local，餵給 Supabase Auth。
前端使用者只看到員工編號。
must_change_password 控制首登/重設後是否強制改密碼。
密碼方案（混合）：啟動密碼可為身分證末四碼（4 碼，由管理員建立時植入，Supabase 建立 API 不檢查長度）；但使用者自行變更或被 MIS 重設的密碼最短 6 碼（Supabase Auth 內建底線，設定無法調低於 6）。', 3);
insert into public.system_docs (section, title, content, sort_order) values ('業務規則', '權限與 RLS', '權限以 RLS 為準，前端只負責「不顯示」。
is_admin() / has_permission(模組,動作) 兩個 DB 函式驅動所有 policy。
無權限的模組在側邊欄與路由守衛都不會出現。', 4);
insert into public.system_docs (section, title, content, sort_order) values ('業務規則', '稽核日誌 append-only（重要）', 'audit_logs 只能 INSERT 與 SELECT（admin）。
UPDATE/DELETE 由 RLS 與觸發器雙重封鎖（連 service_role 都擋）。
重要資料變更由 DB 觸發器自動寫入稽核。
★ 上線後 AI 不可編修稽核日誌模組程式碼。', 5);
insert into public.system_docs (section, title, content, sort_order) values ('Skill 摘要', '匯出 JSON (Skill)', '系統文件頁可一鍵「匯出 JSON (Skill)」，輸出路由、資料表、文件內容，檔名含日期，供餵給 AI。', 7);
insert into public.system_docs (section, title, content, sort_order) values ('功能', '選單順序設定', '核心選單順序存於 system_settings.menu_order（{groups, items}）。
側邊欄依此排列；未設定回退預設，無權限項目仍隱藏。', 11);
insert into public.system_docs (section, title, content, sort_order) values ('權限', '多角色聯集模型', '一帳號可掛多角色（account_roles 多對多）。有效角色＝主要角色(accounts.role_id) ∪ account_roles。
is_admin()/has_permission() 讀「有效角色集合」，登入後權限＝所有角色聯集。has_permission 簽章不變，既有 RLS 不受影響。
角色與權限的指派由母系統統一管理；本子系統只讀取有效角色集合做判斷。', 20);
insert into public.system_docs (section, title, content, sort_order) values ('帳號', '個人語言偏好', 'accounts.language（每人於個人設定自選；null＝跟隨全院預設語言）。auth.language getter＝個人優先∪全域；useFormat.voiceLang 改讀有效語言。語音功能未開發前為偏好預留（migration 20260610000010）。', 33);
insert into public.system_docs (section, title, content, sort_order) values ('前端', '新手導覽（OnboardingTour）', 'components/ui/OnboardingTour.vue：四片暗幕圈出目標 + 彩色外框 + 說明卡，無外部套件。步驟在 Layout.vue 的 tourSteps（以 data-tour 定位 Header/Sidebar；切換機構步驟僅多機構時加入）。觸發：Layout onMounted，當 auth.onboardingEnabled（system_settings.onboarding_tour_enabled，由母系統控制）為真且 accounts.tour_seen=false 時延遲顯示一次；完成/跳過後呼叫 auth.markTourSeen() 寫 accounts.tour_seen=true（每帳號一次、跨裝置）。重看：個人設定按鈕 dispatch window 事件 aiai:replay-tour，Layout 監聽後重開（不改 tour_seen）。', 36);
insert into public.system_docs (section, title, content, sort_order) values ('資安', '稽核日誌 append-only 的已知限制（TRUNCATE）', 'audit_logs 以「無 UPDATE/DELETE 政策 + prevent_audit_mutation 觸發器」實作 append-only，對前端 anon/authenticated 經由 PostgREST 完全擋住改/刪。已知限制：(1) Supabase 預設 GRANT ALL 使 anon/authenticated/service_role 在 DB 角色層擁有 TRUNCATE 權，而 TRUNCATE 不受 RLS 與 BEFORE UPDATE/DELETE 觸發器約束，理論上可清空整張稽核表；(2) service_role 可用 session_replication_role=replica 暫停觸發器後改/刪。實務風險低：PostgREST 沒有 TRUNCATE 動詞，一般使用者經 API 打不到，需直連資料庫（持有 DB 角色憑證）才能利用；service_role 僅用於後端 Edge Function、不外洩到前端。決策：維持現狀、僅記錄；若日後要硬化，於正式環境對 audit_logs 執行 REVOKE TRUNCATE/UPDATE/DELETE FROM anon, authenticated（屬凍結的稽核模組，需經負責人同意）。', 37);
