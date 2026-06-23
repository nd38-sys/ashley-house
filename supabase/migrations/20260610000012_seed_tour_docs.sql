-- 新手導覽功能的文件（自動維護：使用手冊 + 系統文件）。on conflict do nothing 可重跑。

insert into public.manual_cases (id, category, role_tag, scenario, steps, tips, sort_order, module_key) values
('b2222222-0000-4000-8000-000000000004', '個人設定', '所有人', '新手導覽（系統介紹）',
 E'• 第一次登入會自動跳出導覽，圈出「首頁、搜尋、切換機構、個人設定」等共通介面，一步步說明。\n• 看完或按「跳過」後就不再自動跳。\n• 想再看一次：個人設定 →「重看新手導覽」。\n• 管理員可在「環境參數 → 新手導覽」開關全院是否顯示。',
 E'[{"type":"grey","text":"導覽只介紹共通介面；各功能的詳細操作請看本使用手冊。"}]'::jsonb, 10, null)
on conflict (id) do nothing;

insert into public.system_docs (id, section, title, content, sort_order) values
('c3333333-0000-4000-8000-000000000007', '前端', '新手導覽（OnboardingTour）',
 E'components/ui/OnboardingTour.vue：四片暗幕圈出目標 + 彩色外框 + 說明卡，無外部套件、無巨大陰影。步驟定義在 Layout.vue 的 tourSteps，以 data-tour 屬性定位 Header/Sidebar 元件（brand/search/inst/user/home；切換機構步驟僅多機構時加入）。觸發：Layout onMounted，當 auth.onboardingEnabled（環境參數 onboarding_tour_enabled）為真且 localStorage[aiai_tour_seen_<accountId>] 未設時延遲顯示一次；完成/跳過後寫入該旗標。重看：個人設定按鈕 dispatch window 事件 aiai:replay-tour，Layout 監聽後重開。',
 36)
on conflict (id) do nothing;
