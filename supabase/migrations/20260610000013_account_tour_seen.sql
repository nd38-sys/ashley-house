-- 新手導覽改「認帳號」：每帳號是否看過記在 accounts.tour_seen（跨裝置只跳一次），取代原本的 localStorage(只記單一裝置)。
-- RLS 沿用 accounts_update（自我更新非保護欄位允許，與 theme_preference/language 同）。
alter table public.accounts add column if not exists tour_seen boolean not null default false;

-- 同步更新系統文件（技術說明）
update public.system_docs
  set content = E'components/ui/OnboardingTour.vue：四片暗幕圈出目標 + 彩色外框 + 說明卡，無外部套件。步驟在 Layout.vue 的 tourSteps（以 data-tour 定位 Header/Sidebar；切換機構步驟僅多機構時加入）。觸發：Layout onMounted，當 auth.onboardingEnabled（環境參數 onboarding_tour_enabled）為真且 accounts.tour_seen=false 時延遲顯示一次；完成/跳過後呼叫 auth.markTourSeen() 寫 accounts.tour_seen=true（每帳號一次、跨裝置）。重看：個人設定按鈕 dispatch window 事件 aiai:replay-tour，Layout 監聽後重開（不改 tour_seen）。'
  where id = 'c3333333-0000-4000-8000-000000000007';
