<script setup>
import Icon from '@/components/ui/Icon.vue'
import { useAuthStore } from '@/stores/auth'

const auth = useAuthStore()
</script>

<template>
  <div>
    <h1 class="page-title">範例功能</h1>
    <p class="text-sm text-muted">這是子系統輕量模板的範例頁。把你的功能做在這裡（複製這頁、改 modules.js 與 router 即可新增）。</p>

    <div class="card mt-4 space-y-3 p-6">
      <p class="flex items-center gap-2 font-medium text-content">
        <Icon name="CheckCircle2" :size="18" class="text-success" /> 你已透過「母系統的單一登入」進來了
      </p>
      <p class="text-sm text-muted">目前登入者（由母系統提供，本子系統不另設帳號）：</p>
      <ul class="space-y-1 text-sm text-content">
        <li>姓名：{{ auth.name }}</li>
        <li>員工編號：{{ auth.employeeNo }}</li>
        <li>角色：{{ auth.roleName || '（無）' }}</li>
        <li>是否為系統管理員：{{ auth.isAdmin ? '是' : '否' }}</li>
      </ul>
      <div class="mt-2 rounded-lg bg-surface-2 p-3 text-xs text-muted">
        要判斷「這個人在本子系統能做什麼」：用
        <code class="text-content">auth.canView('你的模組key')</code> 或
        <code class="text-content">auth.can('你的模組key','edit')</code>。
        權限由<b>母系統的「角色權限」</b>決定——新帳號預設無權限，之後再授予。
      </div>
    </div>
  </div>
</template>
