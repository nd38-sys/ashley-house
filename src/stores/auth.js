// ============================================================
// 登入狀態管理（Pinia）
//   負責：session、目前帳號、角色(可多個)、權限(所有角色聯集)、機構、環境參數，
//         以及登入 / 登出 / 改密碼 / 切換機構。
//   權限模型：一帳號可掛多角色，登入後權限＝所有有效角色的聯集（與 DB has_permission 一致）。
// ============================================================
import { defineStore } from 'pinia'
import { supabase, employeeToEmail } from '@/lib/supabase'
import { MODULES } from '@/config/modules'

const NIL_UUID = '00000000-0000-0000-0000-000000000000' // 給 .in() 空集合用的安全佔位

export const useAuthStore = defineStore('auth', {
  state: () => ({
    session: null,
    account: null, // accounts 資料列（含主要角色巢狀 roles）
    roles: [], // 有效角色清單 [{id,name,is_system}]（主要 ∪ 附加）
    isAdminFlag: false, // 任一有效角色為系統角色（與 DB is_admin() 一致）
    permissions: {}, // { module_key: {can_view,can_create,can_edit,can_delete} } — 已聯集
    institutions: [], // 我加入的機構 [{id,name,is_active}]
    currentInstitutionId: null, // 目前所在機構
    settings: {}, // { key: value }
    ready: false, // 是否已完成初次載入
  }),

  getters: {
    isLoggedIn: (s) => !!s.session && !!s.account,
    isAdmin: (s) => s.isAdminFlag === true,
    employeeNo: (s) => s.account?.employee_no || '',
    name: (s) => s.account?.name || '',
    // 顯示所有角色名稱（多角色用「、」連接）
    roleName: (s) => (s.roles || []).map((r) => r.name).join('、') || s.account?.roles?.name || '',
    mustChangePassword: (s) => !!s.account?.must_change_password,
    currentInstitution: (s) => s.institutions.find((i) => i.id === s.currentInstitutionId) || null,
    institutionName: (s) =>
      s.institutions.find((i) => i.id === s.currentInstitutionId)?.name || '',
    idleTimeoutSeconds: (s) => Number(s.settings?.idle_timeout_seconds ?? 360),
    defaultTheme: (s) => s.settings?.default_theme ?? 'system',
    onboardingEnabled: (s) => !!s.settings?.onboarding_tour_enabled,
    globalFormat: (s) =>
      s.settings?.global_format ?? {
        date: { era: 'western', weekday: 'zh' },
        number: { thousands: true, currency: false, rounding: 'round' },
        axis: { direction: 'ltr' },
        voice: { lang: 'zh-TW' },
      },
    // 有效語言：個人偏好優先，否則用全域預設（語言因人而異，存在 accounts.language）
    language: (s) => s.account?.language || s.settings?.global_format?.voice?.lang || 'zh-TW',
  },

  actions: {
    // 是否可檢視某模組
    canView(moduleKey) {
      const mod = MODULES.find((m) => m.key === moduleKey)
      if (!mod) return false
      if (mod.access === 'all') return this.isLoggedIn
      if (this.isAdmin) return true
      return !!this.permissions[moduleKey]?.can_view
    },
    // 是否可執行某動作（create/edit/delete）
    can(moduleKey, action) {
      if (this.isAdmin) return true
      const p = this.permissions[moduleKey]
      if (!p) return false
      return !!p[`can_${action}`]
    },

    async init() {
      const { data } = await supabase.auth.getSession()
      this.session = data.session
      if (this.session) {
        try {
          await this.loadContext()
          // 停用帳號即使持有未過期的舊 session（重新載入頁面）也要登出——
          // loadContext 不會 throw（accounts_select RLS 允許讀自己的列），故在此明確檢查。
          if (this.account?.status === 'disabled') await this.logout()
        } catch (e) {
          // session 對應的帳號已不存在 → 自動登出，避免白畫面
          await this.logout()
        }
      }
      this.ready = true

      // 監聽登入狀態變化（例如 token 更新或登出）
      supabase.auth.onAuthStateChange((_event, session) => {
        this.session = session
        if (!session) this.clearContext()
      })
    },

    clearContext() {
      this.account = null
      this.roles = []
      this.isAdminFlag = false
      this.permissions = {}
      this.institutions = []
      this.currentInstitutionId = null
      this.settings = {}
    },

    // 載入帳號、（多）角色、聯集權限、機構、環境參數
    async loadContext() {
      const uid = this.session?.user?.id
      if (!uid) return

      const { data: account, error } = await supabase
        .from('accounts')
        .select('*, roles!role_id(*)')
        .eq('id', uid)
        .single()
      if (error) throw error
      this.account = account

      // 有效角色 = 主要角色(role_id) ∪ account_roles（附加角色）
      const { data: extraRoles } = await supabase
        .from('account_roles')
        .select('role_id')
        .eq('account_id', uid)
      const roleIds = [
        ...new Set([account.role_id, ...((extraRoles || []).map((r) => r.role_id))].filter(Boolean)),
      ]
      const idsArg = roleIds.length ? roleIds : [NIL_UUID]

      // 角色資訊（顯示用）+ 是否 admin（任一角色為系統角色）
      const { data: roleRows } = await supabase
        .from('roles')
        .select('id, name, is_system')
        .in('id', idsArg)
      this.roles = roleRows || []
      this.isAdminFlag = (roleRows || []).some((r) => r.is_system) && account.status === 'active'

      // 權限 = 所有有效角色的聯集（OR）
      const { data: perms } = await supabase
        .from('role_permissions')
        .select('*')
        .in('role_id', idsArg)
      const merged = {}
      ;(perms || []).forEach((p) => {
        const m = merged[p.module_key] || {
          module_key: p.module_key,
          can_view: false,
          can_create: false,
          can_edit: false,
          can_delete: false,
        }
        m.can_view = m.can_view || p.can_view
        m.can_create = m.can_create || p.can_create
        m.can_edit = m.can_edit || p.can_edit
        m.can_delete = m.can_delete || p.can_delete
        merged[p.module_key] = m
      })
      this.permissions = merged

      // 機構：我加入的機構 + 目前所在
      const { data: insts } = await supabase
        .from('account_institutions')
        .select('institutions(id, name, is_active, app_name, logo, accent)')
        .eq('account_id', uid)
      // 只保留「啟用中」的機構（停用的機構不出現在切換清單）
      this.institutions = (insts || []).map((x) => x.institutions).filter((i) => i && i.is_active)
      const instIds = this.institutions.map((i) => i.id)
      this.currentInstitutionId = instIds.includes(account.active_institution_id)
        ? account.active_institution_id
        : (this.institutions[0]?.id ?? null)

      // 環境參數
      const { data: settings } = await supabase.from('system_settings').select('*')
      this.settings = {}
      ;(settings || []).forEach((s) => {
        this.settings[s.key] = s.value
      })
    },

    // 切換目前機構（只影響「看到的資料範圍」；權限是全院角色聯集，不變）
    async switchInstitution(institutionId) {
      if (!institutionId || institutionId === this.currentInstitutionId) return
      if (!this.institutions.some((i) => i.id === institutionId)) {
        throw new Error('無權切換到該機構')
      }
      const { error } = await supabase
        .from('accounts')
        .update({ active_institution_id: institutionId })
        .eq('id', this.account.id)
      if (error) throw error
      this.currentInstitutionId = institutionId
      if (this.account) this.account.active_institution_id = institutionId
    },

    // 登入：員工編號 + 密碼。失敗一律回傳統一訊息。
    async login(employeeNo, password) {
      const email = employeeToEmail(employeeNo)
      const { data, error } = await supabase.auth.signInWithPassword({ email, password })
      if (error) {
        throw new Error('員工編號或密碼錯誤')
      }
      this.session = data.session
      try {
        await this.loadContext()
      } catch (e) {
        await supabase.auth.signOut()
        throw new Error('員工編號或密碼錯誤')
      }
      // 停用帳號不可登入
      if (this.account?.status === 'disabled') {
        await this.logout()
        throw new Error('員工編號或密碼錯誤')
      }
      return this.account
    },

    async logout() {
      await supabase.auth.signOut()
      this.session = null
      this.clearContext()
    },

    // 變更自己的密碼，並清除強制改密碼旗標
    async changeOwnPassword(newPassword) {
      const { error } = await supabase.auth.updateUser({ password: newPassword })
      if (error) throw error
      const { error: e2 } = await supabase
        .from('accounts')
        .update({ must_change_password: false })
        .eq('id', this.account.id)
      if (e2) throw e2
      this.account.must_change_password = false
    },

    // 更新自己的主題偏好
    async setThemePreference(pref) {
      const { error } = await supabase
        .from('accounts')
        .update({ theme_preference: pref })
        .eq('id', this.account.id)
      if (error) throw error
      this.account.theme_preference = pref
    },

    // 更新自己的語言偏好（null＝跟隨全院預設）
    async setLanguagePreference(lang) {
      const { error } = await supabase
        .from('accounts')
        .update({ language: lang })
        .eq('id', this.account.id)
      if (error) throw error
      this.account.language = lang
    },

    // 標記本帳號已看過新手導覽（一次性、跨裝置）
    async markTourSeen() {
      if (!this.account || this.account.tour_seen) return
      const { error } = await supabase
        .from('accounts')
        .update({ tour_seen: true })
        .eq('id', this.account.id)
      if (error) throw error
      this.account.tour_seen = true
    },

    // 重新載入環境參數（環境參數頁存檔後用）
    async reloadSettings() {
      const { data: settings } = await supabase.from('system_settings').select('*')
      this.settings = {}
      ;(settings || []).forEach((s) => {
        this.settings[s.key] = s.value
      })
    },
  },
})
