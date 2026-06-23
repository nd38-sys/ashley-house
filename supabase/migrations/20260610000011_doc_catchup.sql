-- 文件自動維護補登（依 CLAUDE.md：system_docs/manual_cases 由 AI 自動維護）。
-- 補上本批新功能的「使用手冊」與「系統文件」，皆 on conflict do nothing 可重跑。

-- ===== 使用手冊（操作步驟，給使用者）=====
insert into public.manual_cases (id, category, role_tag, scenario, steps, tips, sort_order, module_key) values
('b2222222-0000-4000-8000-000000000001', '個人設定', '所有人', '選擇自己的介面語言',
 E'路徑：右上角頭像 → 個人設定 → 語言\n• 選「跟隨全院預設」或自己的語言（繁體中文／English／印尼文）。\n• 只影響你自己，不影響別人。',
 E'[{"type":"blue","text":"語言因人而異，所以放在個人設定；全院預設由管理員在「全域格式」設。"},{"type":"grey","text":"目前語音輸入功能尚未開發，此設定為預留的語言偏好。"}]'::jsonb, 9, null),
('b2222222-0000-4000-8000-000000000002', '機構組織', 'MIS', '設定機構的系統名稱／Logo／主色',
 E'路徑：機構管理 → 編輯機構\n• 系統名稱：登入後右上角顯示（留空＝用系統預設）。\n• Logo 路徑：留空＝用系統預設。\n• 主色：點一個顏色，切到此機構時整體配色跟著換。',
 E'[{"type":"blue","text":"登入頁是固定的（未登入無法判斷機構）；登入後切換機構才會換招牌與主色。"}]'::jsonb, 27, 'institutions'),
('b2222222-0000-4000-8000-000000000003', '角色權限', 'MIS', '用「複製」快速建立相近角色',
 E'路徑：角色權限 → 選一個角色 → 複製\n• 會建立「○○（複製）」，連同功能權限與可看部門一起帶過去，再改名／微調即可。',
 E'[{"type":"blue","text":"多個角色設定相近時，用複製最省事。"}]'::jsonb, 6, 'role-permissions')
on conflict (id) do nothing;

-- ===== 系統文件（技術說明，給開發者/AI）=====
insert into public.system_docs (id, section, title, content, sort_order) values
('c3333333-0000-4000-8000-000000000001', '權限', '部門可見性與預設拒絕',
 E'menu_items 可見性由 menu_role_ok(item_roles, dept_id) 決定：功能自設 visible_roles 優先 → 否則繼承所屬部門 departments.visible_roles → 無所屬部門＝公開。預設拒絕：部門未授權任何角色＝只有 admin 看得到（migration 20260610000004）。角色↔部門授權統一在「角色權限」頁編輯（部門頁唯讀），資料存於 departments.visible_roles(jsonb)。', 30),
('c3333333-0000-4000-8000-000000000002', '權限', '刪除角色自動清理孤兒可見性',
 E'trg_cleanup_role_visibility（roles BEFORE DELETE）會把被刪角色 id 自動從 departments.visible_roles 與 menu_items.visible_roles 移除，避免殘留對不到的孤兒 id 造成功能隱形（migration 20260610000008）。', 31),
('c3333333-0000-4000-8000-000000000003', '機構', '機構品牌（名稱／Logo／主色）',
 E'institutions 新增 app_name/logo/accent。登入頁固定用 src/config/brand.js；登入後 Header 顯示「目前機構」的 app_name/logo，Layout.vue 依 accent 動態覆蓋 --c-primary（未設則回退主題預設）。各院區複製可改 brand.js 或 .env(VITE_APP_*)（migration 0006/0007）。', 32),
('c3333333-0000-4000-8000-000000000004', '帳號', '個人語言偏好',
 E'accounts.language（每人於個人設定自選；null＝跟隨全域格式預設語言）。auth.language getter＝個人優先∪全域；useFormat.voiceLang 改讀有效語言。語音功能未開發前為偏好預留（migration 20260610000010）。', 33),
('c3333333-0000-4000-8000-000000000005', '權限', '系統文件權限對齊',
 E'system_docs RLS 由「僅 admin」改為依角色權限 has_permission(system-docs, 動作)，與 modules.js access:permission 一致；前端按鈕亦改依 auth.can 顯示，修正非 admin 進到空白頁（migration 20260610000009）。', 34),
('c3333333-0000-4000-8000-000000000006', '組織', '愛愛院初始組織骨架',
 E'12 部門 + 22 角色（另 admin／開發者），22 角色權限沿用「護理師」範本，各角色歸入對應部門 visible_roles，每部門掛示範程式（example.com 佔位、上線前需換真網址）。見 migration 20260610000005。', 35)
on conflict (id) do nothing;
