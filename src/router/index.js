import { createRouter, createWebHistory } from 'vue-router'
import { useAuthStore } from '@/stores/auth'

const routes = [
  { path: '/', redirect: '/dashboard' },
  {
    path: '/login',
    name: 'login',
    component: () => import('@/pages/Login.vue'),
    meta: { public: true },
  },
  {
    path: '/change-password',
    name: 'change-password',
    component: () => import('@/pages/ChangePassword.vue'),
    meta: { requiresAuth: true, allowWhileMustChange: true },
  },
  {
    path: '/dashboard',
    component: () => import('@/components/layout/Layout.vue'),
    meta: { requiresAuth: true },
    children: [
      { path: '', name: 'home', component: () => import('@/pages/Home.vue') },
      { path: 'personal-settings', name: 'personal-settings', component: () => import('@/pages/PersonalSettings.vue') },
      // ↓↓↓ 你這個子系統自己的功能（複製 sample 這行新增；要控權限就加 meta:{module:'你的key'}）↓↓↓
      { path: 'sample', name: 'sample', component: () => import('@/pages/SampleFeature.vue') },
      // 使用教學
      { path: 'user-manual', name: 'user-manual', component: () => import('@/pages/UserManual.vue') },
      { path: 'system-docs', name: 'system-docs', component: () => import('@/pages/SystemDocs.vue'), meta: { module: 'system-docs' } },
      // 系統開發（本子系統自己的）
      { path: 'feature-requests', name: 'feature-requests', component: () => import('@/pages/FeatureRequests.vue') },
      { path: 'issue-reports', name: 'issue-reports', component: () => import('@/pages/IssueReports.vue') },
      { path: 'dev-todos', name: 'dev-todos', component: () => import('@/pages/DevTodos.vue'), meta: { module: 'dev-todos' } },
      { path: 'dev-history', name: 'dev-history', component: () => import('@/pages/DevHistory.vue'), meta: { module: 'dev-history' } },
      { path: 'audit-logs', name: 'audit-logs', component: () => import('@/pages/AuditLogs.vue'), meta: { module: 'audit-logs' } },
      // 系統設定（選單排序）
      { path: 'menu-management', name: 'menu-management', component: () => import('@/pages/MenuManagement.vue'), meta: { module: 'menu-management' } },
    ],
  },
  { path: '/:pathMatch(.*)*', redirect: '/dashboard' },
]

const router = createRouter({
  history: createWebHistory(),
  routes,
})

router.beforeEach(async (to) => {
  const auth = useAuthStore()
  if (!auth.ready) {
    await auth.init()
  }

  // 公開頁
  if (to.meta.public) {
    if (auth.isLoggedIn) return { name: 'home' }
    return true
  }

  // 需登入（共用母系統的登入）
  if (!auth.isLoggedIn) {
    return { name: 'login', query: { redirect: to.fullPath } }
  }

  // 首登/被重設 → 強制改密碼
  if (auth.mustChangePassword && !to.meta.allowWhileMustChange) {
    return { name: 'change-password' }
  }

  // 模組權限：無檢視權限就導回首頁（權限由本子系統的「角色權限」決定）
  if (to.meta.module && !auth.canView(to.meta.module)) {
    return { name: 'home' }
  }

  return true
})

export default router
