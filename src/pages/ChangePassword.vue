<script setup>
import { ref } from 'vue'
import { useRouter } from 'vue-router'
import Icon from '@/components/ui/Icon.vue'
import { useAuthStore } from '@/stores/auth'
import { useToast } from '@/composables/useToast'

const router = useRouter()
const auth = useAuthStore()
const toast = useToast()

const pwd = ref('')
const pwd2 = ref('')
const show = ref(false)
const error = ref('')
const loading = ref(false)

async function submit() {
  error.value = ''
  if (pwd.value.length < 6 || pwd.value.length > 16) {
    error.value = '密碼長度需為 6 ～ 16 碼'
    return
  }
  if (pwd.value !== pwd2.value) {
    error.value = '兩次輸入的密碼不一致'
    return
  }
  loading.value = true
  try {
    await auth.changeOwnPassword(pwd.value)
    toast.success('密碼已更新')
    router.push('/dashboard')
  } catch (e) {
    error.value = e.message || '更新失敗，請稍後再試'
  } finally {
    loading.value = false
  }
}

async function logout() {
  await auth.logout()
  router.push('/login')
}
</script>

<template>
  <div class="flex min-h-screen items-center justify-center bg-page px-4">
    <div class="card w-full max-w-sm p-8">
      <div class="mb-6 text-center">
        <div
          class="mx-auto mb-3 flex h-12 w-12 items-center justify-center rounded-2xl bg-warning/15 text-warning"
        >
          <Icon name="KeyRound" :size="26" />
        </div>
        <h1 class="text-lg font-medium text-content">設定新密碼</h1>
        <p class="mt-1 text-sm text-muted">
          首次登入（或密碼被重設）需先設定新密碼才能繼續使用。
        </p>
      </div>

      <form class="space-y-4" @submit.prevent="submit">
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
          <input
            v-model="pwd2"
            :type="show ? 'text' : 'password'"
            class="input"
            minlength="6"
            maxlength="16"
            autocomplete="new-password"
          />
        </div>

        <p v-if="error" class="text-sm text-danger">{{ error }}</p>

        <button type="submit" class="btn-primary w-full" :disabled="loading">
          <Icon v-if="loading" name="Loader2" :size="18" class="animate-spin" />
          {{ loading ? '更新中…' : '設定新密碼' }}
        </button>
      </form>

      <button class="mt-4 w-full text-center text-xs text-muted hover:text-content" @click="logout">
        改用其他帳號登入
      </button>
    </div>
  </div>
</template>
