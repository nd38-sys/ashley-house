// 極簡全站通知（Toast）。
import { reactive } from 'vue'

const state = reactive({ items: [] })
let seq = 0

function remove(id) {
  const i = state.items.findIndex((x) => x.id === id)
  if (i >= 0) state.items.splice(i, 1)
}

function push(message, type = 'info', timeout = 3000) {
  const item = { id: ++seq, message, type }
  state.items.push(item)
  if (timeout) setTimeout(() => remove(item.id), timeout)
  return item.id
}

export function useToast() {
  return {
    state,
    remove,
    push,
    success: (m) => push(m, 'success'),
    error: (m) => push(m, 'error', 5000),
    info: (m) => push(m, 'info'),
    warning: (m) => push(m, 'warning', 4000),
  }
}
