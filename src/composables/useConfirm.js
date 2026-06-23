// 全站確認對話框：useConfirm().confirm({...}) 回傳 Promise<boolean>
import { reactive } from 'vue'

const state = reactive({
  open: false,
  title: '請確認',
  message: '',
  confirmText: '確定',
  cancelText: '取消',
  danger: false,
  _resolve: null,
})

function confirm(opts = {}) {
  state.title = opts.title || '請確認'
  state.message = opts.message || ''
  state.confirmText = opts.confirmText || '確定'
  state.cancelText = opts.cancelText || '取消'
  state.danger = !!opts.danger
  state.open = true
  return new Promise((resolve) => {
    state._resolve = resolve
  })
}

function answer(value) {
  state.open = false
  if (state._resolve) {
    state._resolve(value)
    state._resolve = null
  }
}

export function useConfirm() {
  return { state, confirm, answer }
}
