<script setup>
import { ref } from 'vue'
import Icon from '@/components/ui/Icon.vue'
import { useAuthStore } from '@/stores/auth'
import { useToast } from '@/composables/useToast'

const auth = useAuthStore()
const toast = useToast()

// 改密碼
const pwd = ref('')
const pwd2 = ref('')
const show = ref(false)
const savingPwd = ref(false)
async function changePwd() {
  if (pwd.value.length < 6 || pwd.value.length > 16) {
    toast.error('密碼長度需為 6 ～ 16 碼')
    return
  }
  if (pwd.value !== pwd2.value) {
    toast.error('兩次輸入的密碼不一致')
    return
  }
  savingPwd.value = true
  try {
    await auth.changeOwnPassword(pwd.value)
    pwd.value = pwd2.value = ''
    toast.success('密碼已更新')
  } catch (e) {
    toast.error(e.message)
  } finally {
    savingPwd.value = false
  }
}

// 日夜偏好
const theme = ref(auth.account?.theme_preference || 'system')
async function saveTheme(val) {
  theme.value = val
  try {
    await auth.setThemePreference(val)
    toast.success('已更新顯示偏好')
  } catch (e) {
    toast.error(e.message)
  }
}

// 語言偏好（每人自選；空＝跟隨全院預設）
const LANGS = [
  { v: '', label: '跟隨全院預設' },
  { v: 'zh-TW', label: '繁體中文' },
  { v: 'en-US', label: 'English' },
  { v: 'id-ID', label: '印尼文（Bahasa Indonesia）' },
]
const language = ref(auth.account?.language || '')
async function saveLanguage(val) {
  language.value = val
  try {
    await auth.setLanguagePreference(val || null)
    toast.success('已更新語言偏好')
  } catch (e) {
    toast.error(e.message)
  }
}

// 重看新手導覽（通知 Layout 顯示導覽）
function replayTour() {
  window.dispatchEvent(new Event('aiai:replay-tour'))
}
</script>

<template>
  <div class="max-w-xl">
    <div class="mb-4">
      <h1 class="page-title">個人設定</h1>
      <p class="text-sm text-muted">{{ auth.name }}・{{ auth.employeeNo }}・{{ auth.roleName }}</p>
    </div>

    <!-- 修改密碼 -->
    <div class="card mb-4 space-y-3 p-6">
      <h2 class="font-semibold text-content">修改密碼</h2>
      <div>
        <label class="label">新密碼（6 ～ 16 碼）</label>
        <div class="relative">
          <input
            v-model="pwd"
            :type="show ? 'text' : 'password'"
            class="input pr-10"
            minlength="6"
            maxlength="16"
            autocomplete="new-password"
          />
          <button
            type="button"
            class="absolute right-2 top-1/2 -translate-y-1/2 text-muted hover:text-content"
            @click="show = !show"
          >
            <Icon :name="show ? 'EyeOff' : 'Eye'" :size="18" />
          </button>
        </div>
      </div>
      <div>
        <label class="label">再次輸入新密碼</label>
        <input v-model="pwd2" :type="show ? 'text' : 'password'" class="input" maxlength="16" />
      </div>
      <div class="flex justify-end">
        <button class="btn-primary" :disabled="savingPwd" @click="changePwd">
          <Icon name="KeyRound" :size="16" /> 更新密碼
        </button>
      </div>
    </div>

    <!-- 日夜模式偏好 -->
    <div class="card space-y-3 p-6">
      <h2 class="font-semibold text-content">日夜模式偏好</h2>
      <div class="grid grid-cols-3 gap-2">
        <button
          v-for="opt in [
            { v: 'system', label: '跟隨系統', icon: 'Monitor' },
            { v: 'light', label: '日間', icon: 'Sun' },
            { v: 'dark', label: '夜間', icon: 'Moon' },
          ]"
          :key="opt.v"
          class="flex flex-col items-center gap-1 rounded-lg border px-3 py-4 text-sm transition"
          :class="theme === opt.v ? 'border-primary bg-primary/10 text-primary' : 'border-border text-content hover:bg-surface-2'"
          @click="saveTheme(opt.v)"
        >
          <Icon :name="opt.icon" :size="22" />
          {{ opt.label }}
        </button>
      </div>
    </div>

    <!-- 語言偏好 -->
    <div class="card mt-4 space-y-3 p-6">
      <h2 class="font-semibold text-content">語言</h2>
      <p class="text-xs text-muted">選你自己的語言；之後接語音輸入等功能會以此為準。留「跟隨全院預設」則用系統預設語言。</p>
      <select :value="language" class="input max-w-xs" @change="saveLanguage($event.target.value)">
        <option v-for="l in LANGS" :key="l.v" :value="l.v">{{ l.label }}</option>
      </select>
    </div>

    <div class="mt-4 text-center">
      <button class="btn-ghost text-xs" @click="replayTour"><Icon name="PlayCircle" :size="14" /> 重看新手導覽</button>
    </div>
  </div>
</template>
