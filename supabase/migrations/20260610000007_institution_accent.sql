-- 機構主色（accent）：切換機構時，整體主色(--c-primary/側邊欄作用色)跟著換，讓切換更明顯。
-- 格式為 "R G B"（與 tokens.css 一致，供 Tailwind 透明度用）。未設＝用主題預設色。
alter table public.institutions add column if not exists accent text;

-- 示範：東明用暖橘色＋專屬 logo；愛愛院維持預設（青色、預設 logo）
update public.institutions
  set accent = '234 88 12',
      logo = coalesce(logo, '/dongming_logo.svg')
  where name = '東明';
