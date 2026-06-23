// ============================================================
// 品牌設定（系統名稱 / Logo）★ 換院區只改這裡 ★
// ------------------------------------------------------------
// 複製這套給其他院區時：
//   1) 改下面的 appName / shortName / tagline
//      （或在 .env 設 VITE_APP_NAME / VITE_APP_SHORT_NAME / VITE_APP_TAGLINE 覆蓋，免改程式）
//   2) 把新的 logo 圖檔放到 public/，並把 logo 指到它（預設 /aiai_logo.svg）
// 註：名稱/Logo「不」隨機構切換而變——各院區各自複製一套、各自設定。
// ============================================================
export const BRAND = {
  appName: import.meta.env.VITE_APP_NAME || '愛愛院茹系統',
  shortName: import.meta.env.VITE_APP_SHORT_NAME || '愛愛院',
  tagline: import.meta.env.VITE_APP_TAGLINE ?? '財團法人台北市私立',
  logo: import.meta.env.VITE_APP_LOGO || '/aiai_logo.svg',
}
