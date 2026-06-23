<script setup>
import { ref } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import Icon from '@/components/ui/Icon.vue'
import { useAuthStore } from '@/stores/auth'
import { APP_VERSION } from '@/lib/supabase'
import { BRAND } from '@/config/brand'

const router = useRouter()
const route = useRoute()
const auth = useAuthStore()

const employeeNo = ref('')
const password = ref('')
const showPassword = ref(false)
const error = ref('')
const loading = ref(false)

async function submit() {
  error.value = ''
  if (!employeeNo.value.trim() || !password.value) {
    error.value = '請輸入員工編號與密碼'
    return
  }
  loading.value = true
  try {
    await auth.login(employeeNo.value.trim(), password.value)
    if (auth.mustChangePassword) {
      router.push('/change-password')
    } else {
      router.push(route.query.redirect || '/dashboard')
    }
  } catch (e) {
    // 鐵則：登入失敗一律統一訊息，不透露是哪個欄位錯
    error.value = e.message || '員工編號或密碼錯誤'
  } finally {
    loading.value = false
  }
}
</script>

<template>
  <div class="flex min-h-screen bg-surface">
    <!-- 左：漸層品牌面板（手機隱藏） -->
    <div
      class="relative m-5 hidden flex-1 items-center justify-center rounded-3xl lg:flex"
      style="background: linear-gradient(135deg, #ffffff 0%, #ffd9f2 19%, #cdf0ff 100%)"
    >
      <div class="px-10 text-center">
        <img :src="BRAND.logo" :alt="BRAND.shortName" class="mx-auto mb-6 h-20 w-20" />
        <h1 class="text-4xl font-semibold text-slate-500">
          <span v-if="BRAND.tagline" class="mb-2 block text-lg font-normal text-slate-500/80">{{ BRAND.tagline }}</span>
          {{ BRAND.shortName }}
        </h1>
      </div>
    </div>

    <!-- 右：登入表單（6 元素：Logo、系統名、員工編號、密碼、登入鈕、版本號） -->
    <div class="relative flex w-full flex-col items-center justify-center px-8 lg:w-[480px]">
      <div class="w-full max-w-xs">
        <!-- Logo + 系統名稱 -->
        <div class="mb-10 text-center">
          <img :src="BRAND.logo" :alt="BRAND.shortName" class="mx-auto mb-4 h-12 w-12" />
          <h2 class="text-2xl font-semibold text-content">{{ BRAND.appName }}</h2>
        </div>

        <form class="space-y-4" @submit.prevent="submit">
          <div>
            <label class="label">員工編號</label>
            <input
              v-model="employeeNo"
              type="text"
              class="input"
              placeholder="請輸入員工編號"
              autocomplete="username"
            />
          </div>

          <div>
            <label class="label">密碼</label>
            <div class="relative">
              <input
                v-model="password"
                :type="showPassword ? 'text' : 'password'"
                class="input pr-10"
                placeholder="請輸入密碼"
                autocomplete="current-password"
                minlength="4"
                maxlength="16"
              />
              <button
                type="button"
                class="absolute right-2 top-1/2 -translate-y-1/2 text-muted hover:text-content"
                :title="showPassword ? '隱藏密碼' : '顯示密碼'"
                @click="showPassword = !showPassword"
              >
                <Icon :name="showPassword ? 'EyeOff' : 'Eye'" :size="18" />
              </button>
            </div>
          </div>

          <p v-if="error" class="text-sm text-danger">{{ error }}</p>

          <button type="submit" class="btn-primary w-full" :disabled="loading">
            <Icon v-if="loading" name="Loader2" :size="18" class="animate-spin" />
            {{ loading ? '登入中…' : '登入' }}
          </button>
        </form>
      </div>

      <!-- 右下角版本號 -->
      <span class="absolute bottom-5 right-6 text-xs text-muted">v{{ APP_VERSION }}</span>
    </div>
  </div>
</template>
