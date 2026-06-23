-- ============================================================
-- 0010 補上近期功能的使用手冊與系統文件（封存、選單排序）
--   每完成功能應同步更新手冊/文件，本檔補齊先前遺漏的項目。
-- ============================================================
insert into public.manual_cases (category, role_tag, scenario, steps, tips, sort_order) values
('系統開發', 'MIS', '封存許願單／問題單',
 E'路徑：/dashboard/feature-requests 或 /dashboard/issue-reports\n• admin 在每列點「封存」→ 該筆預設隱藏（紀錄保留）。\n• 勾選上方「顯示已封存」可查看，並可「取消封存」恢復顯示。',
 '[{"type":"grey","text":"封存是軟刪除：紀錄會保留、可還原，不是真的刪掉。"}]'::jsonb, 10),
('選單管理', 'MIS', '調整側邊欄選單順序',
 E'路徑：/dashboard/menu-management\n• 核心選單順序：在「核心選單順序」區塊，群組內可拖曳項目、用箭頭調整群組順序，按「儲存順序」→ 重新整理生效。\n• 外掛項目：每列左側握把可直接拖曳調整順序。',
 '[{"type":"blue","text":"只改顯示順序，不影響功能與權限；沒權限的項目仍不顯示。"}]'::jsonb, 11);

insert into public.system_docs (section, title, content, sort_order) values
('功能', '許願/問題反饋：封存（軟刪除）',
 E'feature_requests / issue_reports 加 is_archived 欄位。\n列表預設過濾 is_archived=false；admin 可封存/取消封存。\n以封存取代硬刪除，保留可追溯。', 10),
('功能', '選單順序設定',
 E'核心選單順序存於 system_settings.menu_order（{groups, items}）。\n側邊欄依此排列；未設定回退預設，無權限項目仍隱藏。\n外掛選單（menu_items）以 sort_order 拖曳排序。', 11);
