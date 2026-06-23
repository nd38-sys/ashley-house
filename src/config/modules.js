// ============================================================
// 模組註冊表（單一來源）— 子系統「自包版」模板
//   側邊欄、路由守衛、權限判斷都看這一份。
//   access：
//     'all'        — 所有登入者可見
//     'permission' — 需 is_admin 或該 module_key 的 can_view
//                    （★ 權限由「母系統」統一管理；子系統只「讀取判斷」，不自己設定權限）
//   說明：帳號與權限都集中在「母系統」；子系統只共用登入、負責下列營運功能。
// ============================================================
export const MODULES = [
  { key: 'home', label: '首頁', path: '/dashboard', icon: 'LayoutDashboard', group: null, access: 'all' },

  // 我的功能（你這個子系統自己的本業功能；複製這行新增）
  { key: 'sample', label: '範例功能', path: '/dashboard/sample', icon: 'Sparkles', group: '我的功能', access: 'all' },

  // 使用教學
  { key: 'user-manual', label: '使用手冊', path: '/dashboard/user-manual', icon: 'BookOpen', group: '使用教學', access: 'all' },
  { key: 'system-docs', label: '系統文件', path: '/dashboard/system-docs', icon: 'FileCode2', group: '使用教學', access: 'permission' },

  // 系統開發（本子系統自己的）
  { key: 'feature-requests', label: '許願清單', path: '/dashboard/feature-requests', icon: 'Lightbulb', group: '系統開發', access: 'all' },
  { key: 'issue-reports', label: '問題反饋', path: '/dashboard/issue-reports', icon: 'Bug', group: '系統開發', access: 'all' },
  { key: 'dev-todos', label: '代辦事項', path: '/dashboard/dev-todos', icon: 'ListTodo', group: '系統開發', access: 'permission' },
  { key: 'dev-history', label: '開發歷程', path: '/dashboard/dev-history', icon: 'History', group: '系統開發', access: 'permission' },
  { key: 'audit-logs', label: '稽核日誌', path: '/dashboard/audit-logs', icon: 'ShieldCheck', group: '系統開發', access: 'permission' },

  // 系統設定
  { key: 'menu-management', label: '選單管理', path: '/dashboard/menu-management', icon: 'Menu', group: '系統設定', access: 'permission' },
]

// 側邊欄分組顯示順序
export const GROUP_ORDER = ['我的功能', '使用教學', '系統開發', '系統設定']

export function moduleByKey(key) {
  return MODULES.find((m) => m.key === key)
}

// 依分組排出側邊欄/首頁；輕量模板用不到自訂排序，傳 null 即用預設順序。
export function buildOrderedGroups(storedOrder) {
  const groupNames = storedOrder?.groups?.length ? [...storedOrder.groups] : [...GROUP_ORDER]
  GROUP_ORDER.forEach((g) => {
    if (!groupNames.includes(g)) groupNames.push(g)
  })
  return groupNames
    .map((name) => {
      const defItems = MODULES.filter((m) => m.group === name)
      const storedKeys = storedOrder?.items?.[name] || []
      const ordered = []
      storedKeys.forEach((k) => {
        const m = defItems.find((x) => x.key === k)
        if (m && !ordered.includes(m)) ordered.push(m)
      })
      defItems.forEach((m) => {
        if (!ordered.includes(m)) ordered.push(m)
      })
      return { name, items: ordered }
    })
    .filter((g) => g.items.length)
}
