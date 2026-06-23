<script setup>
import Modal from './Modal.vue'
import { useConfirm } from '@/composables/useConfirm'

const { state, answer } = useConfirm()
</script>

<template>
  <Modal :model-value="state.open" :title="state.title" size="sm" @update:model-value="answer(false)">
    <p class="whitespace-pre-line text-sm text-content">{{ state.message }}</p>
    <template #footer>
      <button class="btn-secondary" @click="answer(false)">{{ state.cancelText }}</button>
      <button :class="state.danger ? 'btn-danger' : 'btn-primary'" @click="answer(true)">
        {{ state.confirmText }}
      </button>
    </template>
  </Modal>
</template>
