-- 愛愛院初始組織：12 部門 + 22 角色（權限先沿用「護理師」範本，差異之後再細調）+ 各組歸位 + 示範程式。
-- 皆 insert-where-not-exists，可重複執行安全；不刪除既有資料（測試資料清理在執行腳本另做）。

-- 1) 部門（12）
insert into public.departments (name, icon)
select x.name, x.icon from (values
  ('照護部','HeartPulse'),
  ('社工組','HeartHandshake'),
  ('人力資源管理組','Users'),
  ('財務管理組','Wallet'),
  ('總務管理組','Boxes'),
  ('膳食組','Utensils'),
  ('運務管理組','Truck'),
  ('行政管理組','ClipboardList'),
  ('系統應用組','MonitorCog'),
  ('數位智能組','Cpu'),
  ('社區整合型服務中心','Building2'),
  ('愛力勇','Dumbbell')
) as x(name, icon)
where not exists (select 1 from public.departments d where d.name = x.name);

-- 2) 角色（22；護理師可能已存在則略過）
insert into public.roles (name, is_system)
select x.name, false from (values
  ('護理師'),('護理主管'),('照服員'),('照服主管'),('醫事人員'),
  ('社工員'),('社工主管'),('會計'),('會計主管'),('人資專員'),
  ('人資主管'),('行政人員'),('行政主管'),('總務人員'),('總務主管'),
  ('膳食人員'),('運務/司機'),('運務主管'),('系統專員'),('系統主管'),
  ('個案管理師'),('高階主管')
) as x(name)
where not exists (select 1 from public.roles r where r.name = x.name);

-- 3) 權限：把「護理師」現有的模組權限複製給上述 22 個角色（缺的才補）
insert into public.role_permissions (role_id, module_key, can_view, can_create, can_edit, can_delete)
select r.id, p.module_key, p.can_view, p.can_create, p.can_edit, p.can_delete
from public.roles r
cross join (
  select rp.module_key, rp.can_view, rp.can_create, rp.can_edit, rp.can_delete
  from public.role_permissions rp
  join public.roles nr on nr.id = rp.role_id
  where nr.name = '護理師'
) p
where r.name in ('護理師','護理主管','照服員','照服主管','醫事人員','社工員','社工主管','會計','會計主管','人資專員','人資主管','行政人員','行政主管','總務人員','總務主管','膳食人員','運務/司機','運務主管','系統專員','系統主管','個案管理師','高階主管')
  and not exists (
    select 1 from public.role_permissions x where x.role_id = r.id and x.module_key = p.module_key
  );

-- 4) 角色歸組：設定各部門的可見角色（依職務對應）
update public.departments d
set visible_roles = (
  select coalesce(jsonb_agg(r.id::text), '[]'::jsonb)
  from public.roles r where r.name = any(m.roles)
)
from (values
  ('照護部', array['護理師','護理主管','照服員','照服主管','醫事人員']),
  ('社工組', array['社工員','社工主管']),
  ('人力資源管理組', array['人資專員','人資主管']),
  ('財務管理組', array['會計','會計主管']),
  ('總務管理組', array['總務人員','總務主管']),
  ('膳食組', array['膳食人員']),
  ('運務管理組', array['運務/司機','運務主管']),
  ('行政管理組', array['行政人員','行政主管','高階主管']),
  ('系統應用組', array['系統專員','系統主管']),
  ('數位智能組', array['系統主管']),
  ('社區整合型服務中心', array['個案管理師','社工主管']),
  ('愛力勇', array['照服員','照服主管'])
) as m(dept_name, roles)
where d.name = m.dept_name;

-- 5) 示範程式（展示用，外部連結指向 example.com）
insert into public.menu_items (name, icon, target_path, open_type, is_enabled, sort_order, department_id)
select x.name, x.icon, 'https://example.com', 'external', true, 0, d.id
from (values
  ('照護部','護理紀錄系統','HeartPulse'),
  ('照護部','生命徵象量測','Activity'),
  ('社工組','個案會談紀錄','HeartHandshake'),
  ('人力資源管理組','差勤系統','CalendarCheck'),
  ('人力資源管理組','薪資查詢','Wallet'),
  ('財務管理組','報帳系統','Receipt'),
  ('總務管理組','財產報修','Wrench'),
  ('膳食組','菜單管理','Utensils'),
  ('運務管理組','車輛派遣','Truck'),
  ('行政管理組','公文系統','FileText'),
  ('系統應用組','帳號申請','UserPlus'),
  ('數位智能組','報表儀表板','BarChart3'),
  ('社區整合型服務中心','社區個案管理','Building2'),
  ('愛力勇','體適能紀錄','Dumbbell')
) as x(dept, name, icon)
join public.departments d on d.name = x.dept
where not exists (select 1 from public.menu_items mi where mi.name = x.name);
