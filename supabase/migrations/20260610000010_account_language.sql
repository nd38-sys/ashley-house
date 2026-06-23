-- 個人語言偏好：語言因人而異，故存在帳號上（每人於「個人設定」自選）。
-- null＝跟隨「全域格式」的預設語言。RLS 沿用 accounts_update（自我更新非保護欄位允許，與 theme_preference 同）。
alter table public.accounts add column if not exists language text;
