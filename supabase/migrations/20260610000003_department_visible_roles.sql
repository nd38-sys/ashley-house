-- 角色綁部門（批次設權限）：部門可設「可見角色」，底下功能(menu_items)自動繼承；
-- 個別功能若自設 visible_roles，則以該功能為準（覆蓋）。
-- departments 已有稽核觸發器(trg_audit_departments)，visible_roles 變更會自動留痕。

alter table public.departments
  add column if not exists visible_roles jsonb not null default '[]'::jsonb;

-- 可見性判斷：功能自己的角色優先；沒設則看所屬部門；部門也沒設＝所有人可見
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
    else
      coalesce((
        select case
          when jsonb_array_length(coalesce(d.visible_roles, '[]'::jsonb)) = 0 then true
          else exists (
            select 1 from public.current_role_ids() rid(rid)
            where (rid.rid)::text in (select jsonb_array_elements_text(d.visible_roles))
          )
        end
        from public.departments d where d.id = p_department_id
      ), true)
  end
$func$;

-- 重建 menu_items 檢視政策：改用「個別優先、否則繼承部門」的邏輯
drop policy if exists menu_select on public.menu_items;
create policy menu_select on public.menu_items for select using (
  public.is_admin()
  or (is_enabled = true and public.menu_role_ok(visible_roles, department_id))
);
