-- 修正：刪除角色時，自動把該角色 id 從 departments.visible_roles 與 menu_items.visible_roles 移除，
-- 避免殘留對不到 roles 的「孤兒 id」（這兩欄是 jsonb 陣列、無外鍵，原本刪角色不會清）。
-- 觸發器掛在 roles（非稽核模組），BEFORE DELETE 逐列清理。
create or replace function public.cleanup_role_visibility()
returns trigger
language plpgsql
security definer
set search_path = public
as $func$
begin
  update public.departments
    set visible_roles = (
      select coalesce(jsonb_agg(x), '[]'::jsonb)
      from jsonb_array_elements_text(visible_roles) x
      where x <> old.id::text
    )
    where visible_roles ? old.id::text;

  update public.menu_items
    set visible_roles = (
      select coalesce(jsonb_agg(x), '[]'::jsonb)
      from jsonb_array_elements_text(visible_roles) x
      where x <> old.id::text
    )
    where visible_roles ? old.id::text;

  return old;
end
$func$;

drop trigger if exists trg_cleanup_role_visibility on public.roles;
create trigger trg_cleanup_role_visibility
  before delete on public.roles
  for each row execute function public.cleanup_role_visibility();
