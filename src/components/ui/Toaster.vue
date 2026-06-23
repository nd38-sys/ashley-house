<script setup>
import { useToast } from '@/composables/useToast'
import Icon from './Icon.vue'

const { state, remove } = useToast()

const styles = {
  success: { cls: 'border-success/40 bg-success/10 text-success', icon: 'CheckCircle2' },
  error: { cls: 'border-danger/40 bg-danger/10 text-danger', icon: 'XCircle' },
  warning: { cls: 'border-warning/40 bg-warning/10 text-warning', icon: 'AlertTriangle' },
  info: { cls: 'border-info/40 bg-info/10 text-info', icon: 'Info' },
}
</script>

<template>
  <Teleport to="body">
    <div class="fixed bottom-4 right-4 z-[100] flex w-80 max-w-[90vw] flex-col gap-2">
      <TransitionGroup name="toast">
        <div
          v-for="t in state.items"
          :key="t.id"
          class="flex items-start gap-2 rounded-lg border px-3 py-2 text-sm shadow-card backdrop-blur"
          :class="(styles[t.type] || styles.info).cls"
        >
          <Icon :name="(styles[t.type] || styles.info).icon" :size="18" class="mt-0.5 shrink-0" />
          <span class="flex-1 leading-snug">{{ t.message }}</span>
          <button class="shrink-0 opacity-70 hover:opacity-100" @click="remove(t.id)">
            <Icon name="X" :size="16" />
          </button>
        </div>
      </TransitionGroup>
    </div>
  </Teleport>
</template>

<style scoped>
.toast-enter-active,
.toast-leave-active {
  transition: all 0.25s ease;
}
.toast-enter-from,
.toast-leave-to {
  opacity: 0;
  transform: translateX(20px);
}
</style>
