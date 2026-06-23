-- 使用手冊改白話：移除技術路徑（/dashboard/xxx），改成「在左側選單點『XXX』」的點選導引。
-- 給一般使用者看，不需要知道網址。封存相關條目(1ae2995f)另案處理。

update public.manual_cases set steps = E'在左側選單點「帳號管理」。\n1. 點右上「建立帳號」。\n2. 填員工編號、姓名、選角色、設啟動密碼（≥4碼）。\n3. 送出後該員工首次登入需強制改密碼。'
  where id = '523811fe-80b0-4a3e-b429-77ec068115bd';

update public.manual_cases set steps = E'在左側選單點「帳號管理」，再點「CSV 批次匯入」。\n1. 點「下載範本」取得 CSV 格式。\n2. 範本已有標題列（員工編號、姓名、角色、密碼），照著一列一人填。\n3. 上傳後可預覽逐筆檢查，再按「匯入」。'
  where id = '8f471277-ecf3-47ae-b84a-8a386a9558e6';

update public.manual_cases set steps = E'在左側選單點「帳號管理」。\n• 重設密碼：該列點「重設密碼」，設新密碼，對方下次登入需強制改。\n• 停用：點「停用」，帳號將無法登入。'
  where id = 'f880fd52-59ac-44bf-b220-ec097e916805';

update public.manual_cases set steps = E'在左側選單點「角色權限」。\n1. 左側點「新增」建立角色（如護理師、社工）。\n2. 選取角色後，在右側矩陣勾選各模組的檢視/新增/編輯/刪除。\n3. 沒有「檢視」權限的模組，使用者畫面上根本不會出現。'
  where id = '810f980f-0362-42e8-b0b1-dc2d4196afea';

update public.manual_cases set steps = E'在左側選單點「稽核日誌」。\n• 可用操作人/動作關鍵字篩選，顯示最近 200 筆。'
  where id = '9d994b25-7faa-4aa3-80b6-d3a68516a87d';

update public.manual_cases set steps = E'在左側選單點「環境參數」。\n• 日夜模式預設、新手導覽開關、閒置自動登出秒數（預設 360 秒）。'
  where id = '28442a9d-f5c4-4257-9b01-ff05573d337a';

update public.manual_cases set steps = E'• 許願清單（左側選單）：提出系統需求，可附檔，追蹤狀態。\n• 問題反饋（左側選單）：回報異常，可附截圖；管理員可看 4 張統計卡。'
  where id = 'c3ebf3b3-a6ca-4295-8d00-4c68992a12b0';

update public.manual_cases set steps = E'在左側選單點「選單管理」。\n• 核心選單順序：在「核心選單順序」區塊，群組內可拖曳項目、用箭頭調整群組順序，按「儲存順序」→ 重新整理生效。\n• 外掛項目：每列左側握把可直接拖曳調整順序。'
  where id = '76065f20-79ec-4491-9c58-ff16c0e50232';

update public.manual_cases set steps = E'在左側選單點「機構管理」。\n• 按「新增機構」填名稱（如愛愛院、東明）、代碼、排序。\n• 用「啟用」開關停用不需要的機構（停用後不出現在切換清單，紀錄保留）。'
  where id = '035af00f-52a6-4fde-a898-06f99c09babe';

update public.manual_cases set steps = E'在左側選單點「部門管理」。\n• 按「新增部門」填名稱（如 HR、財務、照護）、點選圖示、排序。\n• 各組開發的功能可在「選單管理」掛到某個部門底下，首頁就會以該部門分類顯示。'
  where id = '94215303-0fc3-48ff-84e3-86dfa0412adf';

update public.manual_cases set steps = E'在左側選單點「帳號管理」，在該列點「編輯」。\n• 角色可「多選」，登入後權限＝所有角色的聯集（例：身兼財務＋人資者勾兩個即可）。\n• 機構可多選；屬多機構者登入後可在右上角切換機構。\n• 建立帳號時也可直接指派機構。'
  where id = '5539b1e7-cfc3-4296-b08d-a2e76ce45fd5';

update public.manual_cases set steps = E'在左側選單點「帳號管理」，在該列點「封存」。\n• 封存＝保留紀錄但隱藏、並封鎖登入；可勾「顯示已封存」查看、再「取消封存」還原。\n• 系統管理員不可封存。'
  where id = '764dfa00-0196-42ce-9dbf-ea3396d5fa18';

update public.manual_cases set steps = E'在左側選單點「問題反饋」，點「回報問題」。\n• 填標題、區域、嚴重度，並可選「問題類別」：使用者操作 / 程式邏輯 / 資料庫。\n• 管理員在「處理」可調整類別與狀態，未來會有 AI 自動建議分類。'
  where id = '2476c560-b2ad-411a-ba56-540131b17038';

update public.manual_cases set steps = E'在左側選單點「全域格式」。\n• 設定日期（西元/民國、星期顯示）、數字（千分位、貨幣符號、進位）、數線方向、語音預設語言。\n• 儲存後全系統即時套用，各模組共用同一套格式。'
  where id = 'e8928262-0fed-422e-930c-e53e7b0bc4f5';
