-- 改為「預設拒絕」：部門未授權任何角色 = 只有 admin 看得到（原本是「空＝對所有人開放」，會造成未設定的部門被所有人看到）。
-- 規則：功能自設角色優先；否則看所屬部門的授權角色；沒有所屬部門＝公開（給全院共用功能）。
create or replace function public.menu_role_ok(p_item_roles jsonb, p_department_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $func$
  select case
    when jsonb_array_length(coalesce(p_item_roles, '[]'::jsonb)) > 0 then
      exists (
        select 1 from public.current_role_ids() rid(rid)
        where (rid.rid)::text in (select jsonb_array_elements_text(p_item_roles))
      )
    when p_department_id is null then
      true
    else
      exists (
        select 1
        from public.departments d, public.current_role_ids() rid(rid)
        where d.id = p_department_id
          and (rid.rid)::text in (select jsonb_array_elements_text(d.visible_roles))
      )
  end
$func$;
