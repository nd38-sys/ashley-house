<script setup>
import { RouterView } from 'vue-router'
import Toaster from '@/components/ui/Toaster.vue'
import ConfirmHost from '@/components/ui/ConfirmHost.vue'
import { useTheme } from '@/composables/useTheme'

useTheme() // 啟動日夜模式機制
</script>

<template>
  <RouterView />
  <Toaster />
  <ConfirmHost />
</template>
