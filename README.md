# 愛愛院子系統開發模板

各單位用這個模板開發自己的功能系統（會計、護理、出勤…）。
帳號與登入最終都集中在**母系統**，所以全院是**單一登入（SSO）**——但開發階段你**先用自己電腦上的資料庫玩**，完全不依賴別人。

---

## 兩個階段（先看懂這個再開始）

| | 開發期（現在，在你電腦） | 正式期（之後，上線） |
|---|---|---|
| 連哪個資料庫 | **你自己電腦**的本機 Supabase | **母系統**的共用資料庫（雲端／院內伺服器） |
| 帳號哪來 | `npm run seed` 種一個假 admin | 母系統建的真帳號 |
| 怎麼切換 | —— | 改 `.env` 兩行網址（見最後一節），程式不用動 |

> 一句話：**現在你在自己電腦完整地開發＋測試；上線時改一行網址就接回母系統的真帳號。**

---

## 一、怎麼跑起來（第一次）

需要先裝好 **Docker Desktop** 和 **Supabase CLI**（課程已教）。然後在本資料夾依序執行：

```bash
npm install            # 1. 裝套件
supabase start         # 2. 開你自己電腦的 Supabase（第一次會下載，慢一點）
supabase db reset      # 3. 建立資料表結構 + 預設資料（角色、機構、設定…）
npm run seed           # 4. 建一個管理員帳號
npm run dev            # 5. 啟動網站 → 開 http://localhost:5174
```

登入：

- 員工編號 **admin**
- 啟動密碼 **0000**（首次登入會要求你改成 6 碼以上的新密碼）

> `.env` 已附好本機預設金鑰，通常不用改。若登入連不上，執行 `supabase status`，把顯示的 Publishable / Secret 金鑰貼進 `.env`。

之後每次開發，只要 `supabase start`（如果關了）＋ `npm run dev` 就好。
資料想重來一次：`supabase db reset` 再 `npm run seed`。

---

## 二、怎麼加你自己的功能

1. **`src/pages/`**：仿 `SampleFeature.vue` 做你的頁面。
2. **`src/config/modules.js`**：複製 `sample` 那一行，改成你的功能（key、名稱、圖示、分組）。
3. **`src/router/index.js`**：加一條對應路由（仿 `sample` 那行）。
4. 要控制誰能看：用 `auth.canView('你的key')`；要控制能不能改：`auth.can('你的key','edit')`。
5. 你自己的資料表：用 migration 建（`supabase migration new 描述` → 寫 SQL → `supabase db reset`），**每張表都要開 RLS**。

> ⚠️ **「範例功能」是教學鷹架,不是正式功能**：照它做出你的功能後,請把 `sample`(`modules.js` 那行＋`router` 那行＋`src/pages/SampleFeature.vue`)**改成你的功能或刪掉**——別把範例頁留到正式系統。

---

## 三、改招牌（系統名稱／Logo）

改 `src/config/brand.js`。顏色／字體之後會由母系統統一發的「設計權杖」管理。

---

## 四、上線：接到母系統（之後做，現在不用管）

只改 `.env` 這兩行，把本機網址換成母系統的網址即可，程式碼完全不動：

```diff
- VITE_SUPABASE_URL=http://127.0.0.1:54321
+ VITE_SUPABASE_URL=https://母系統的網址
  （SUPABASE_URL 同步改；anon 金鑰換成母系統那組）
```

換完之後，登入用的就是**母系統的真帳號**，全院單一登入自動成立；你本機那些測試帳號／資料丟掉即可。

---

## 鐵則（務必遵守）

- **每張你新增的資料表都要開 RLS**；不能因為「登入進來了」就全放行。
- **Secret key 只能放後端腳本（`scripts/seed.mjs`）**，禁止加 `VITE_` 前綴、禁止出現在前端程式。
- **共用核心別亂改**（登入頁、`src/stores/auth.js`、`src/lib/supabase.js`、版面）——這些之後由母系統統一維護更新；你只「新增自己的功能頁」。
- 正式上線後，**帳號一律在母系統開**，子系統不自己開帳號（否則就不是單一帳號了）。
- **`VITE_SYSTEM_KEY`** 每個子系統要設不同的值（例：`accounting`、`nursing`），別和別人撞。
