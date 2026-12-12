// 全局提示与弹窗的状态与方法：toast / confirmDialog / successDialog
import { reactive } from 'vue'

/**
 * 全局提示与弹窗：替代 window.alert / window.confirm
 * 视觉与站点一致（绢纸底、朱红、楷体标题、四周双边）
 */
export const dialogState = reactive({
  toasts: [],
  modal: null
})

let toastSeq = 0

export function toast(message, options = {}) {
  const id = ++toastSeq
  const type = typeof options === 'string' ? options : (options.type || 'info')
  const duration = typeof options === 'object' && options.duration ? options.duration : 2400

  dialogState.toasts.push({ id, message, type })

  if (duration > 0) {
    setTimeout(() => dismissToast(id), duration)
  }

  return id
}

export function dismissToast(id) {
  const index = dialogState.toasts.findIndex((item) => item.id === id)
  if (index >= 0) {
    dialogState.toasts.splice(index, 1)
  }
}

function openModal(options) {
  return new Promise((resolve) => {
    dialogState.modal = {
      mode: 'confirm',
      title: '请确认',
      message: '',
      detail: '',
      okText: '确定',
      cancelText: '取消',
      danger: false,
      actions: null,
      ...options,
      resolve
    }
  })
}

export function confirmDialog(options = {}) {
  return openModal({ mode: 'confirm', ...options })
}

export function alertDialog(options = {}) {
  return openModal({ mode: 'alert', okText: '知道了', ...options })
}

export function successDialog(options = {}) {
  return openModal({ mode: 'success', okText: '好的', ...options })
}

export function settleModal(value) {
  const modal = dialogState.modal
  dialogState.modal = null
  if (modal) {
    modal.resolve(value)
  }
}
