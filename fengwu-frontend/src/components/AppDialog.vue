<!-- 全局弹窗与轻提示的渲染层（Teleport 到 body，含过渡动画） -->
<script setup>
import { computed } from 'vue'
import { dialogState, dismissToast, settleModal } from '../utils/dialog'

const modal = computed(() => dialogState.modal)

function choose(action) {
  if (typeof action.value === 'function') {
    action.value()
    settleModal(action.value)
    return
  }
  settleModal(action.value ?? true)
}

function cancel() {
  settleModal(false)
}
</script>

<template>
  <Teleport to="body">
    <!-- 轻提示 -->
    <div class="toast-layer" aria-live="polite">
      <TransitionGroup name="toast">
        <div
            v-for="item in dialogState.toasts"
            :key="item.id"
            class="toast-item"
            :class="item.type"
            @click="dismissToast(item.id)"
        >
          <span class="toast-dot"></span>
          <span>{{ item.message }}</span>
        </div>
      </TransitionGroup>
    </div>

    <!-- 弹窗 -->
    <Transition name="dialog">
      <div v-if="modal" class="dialog-mask" @click.self="cancel">
        <div class="dialog-card" role="dialog" :aria-label="modal.title">
          <span class="dialog-seal">汴</span>

          <h3>{{ modal.title }}</h3>

          <p v-if="modal.message" class="dialog-message">{{ modal.message }}</p>

          <p v-if="modal.detail" class="dialog-detail">{{ modal.detail }}</p>

          <div class="dialog-actions">
            <template v-if="modal.actions">
              <button
                  v-for="action in modal.actions"
                  :key="action.text"
                  type="button"
                  class="dialog-button"
                  :class="{ primary: action.primary, danger: action.danger }"
                  @click="choose(action)"
              >
                {{ action.text }}
              </button>
            </template>

            <template v-else>
              <button
                  v-if="modal.mode !== 'alert' && modal.mode !== 'success'"
                  type="button"
                  class="dialog-button"
                  @click="cancel"
              >
                {{ modal.cancelText }}
              </button>
              <button
                  type="button"
                  class="dialog-button primary"
                  :class="{ danger: modal.danger }"
                  @click="settleModal(true)"
              >
                {{ modal.okText }}
              </button>
            </template>
          </div>
        </div>
      </div>
    </Transition>
  </Teleport>
</template>

<style scoped>
.toast-layer {
  position: fixed;
  top: 86px;
  left: 50%;
  transform: translateX(-50%);
  z-index: 3000;
  display: flex;
  flex-direction: column;
  gap: 8px;
  align-items: center;
  pointer-events: none;
}

.toast-item {
  display: flex;
  align-items: center;
  gap: 9px;
  max-width: 460px;
  padding: 10px 18px;
  color: #332c25;
  background: rgba(255, 253, 248, 0.98);
  border: 1px solid rgba(84, 67, 46, 0.22);
  box-shadow: 0 10px 30px rgba(70, 50, 25, 0.16);
  font-size: 13px;
  line-height: 1.6;
  pointer-events: auto;
  cursor: pointer;
}

.toast-dot {
  width: 7px;
  height: 7px;
  flex-shrink: 0;
  border-radius: 50%;
  background: #2f6656;
}

.toast-item.error .toast-dot { background: #9f2d22; }
.toast-item.success .toast-dot { background: #b58a4a; }

.toast-item.error { border-color: rgba(159, 45, 34, 0.35); }

.toast-enter-from,
.toast-leave-to {
  opacity: 0;
  transform: translateY(-8px);
}

.toast-enter-active,
.toast-leave-active {
  transition: 0.22s ease;
}

.dialog-mask {
  position: fixed;
  inset: 0;
  z-index: 3100;
  display: grid;
  place-items: center;
  padding: 24px;
  background: rgba(28, 24, 18, 0.42);
  backdrop-filter: blur(3px);
}

.dialog-card {
  position: relative;
  width: min(520px, 100%);
  padding: 34px 34px 26px;
  background: #fbf4e6;
  border: 1px solid rgba(84, 67, 46, 0.22);
  box-shadow:
      inset 0 0 0 4px rgba(255, 253, 248, 0.92),
      inset 0 0 0 5px rgba(84, 67, 46, 0.16),
      0 30px 70px rgba(40, 28, 14, 0.28);
}

.dialog-seal {
  position: absolute;
  top: -14px;
  left: 28px;
  width: 34px;
  height: 34px;
  display: grid;
  place-items: center;
  color: #fdf3e3;
  background: #a83226;
  border: 1px solid #a83226;
  font-family: "AR PL UKai CN", "Kaiti SC", "KaiTi", serif;
  font-size: 18px;
  transform: rotate(-4deg);
}

.dialog-card h3 {
  margin: 4px 0 12px;
  font-family: "AR PL UKai CN", "Kaiti SC", "KaiTi", serif;
  font-size: 25px;
  font-weight: 600;
  letter-spacing: 0.04em;
  color: #27231e;
}

.dialog-message {
  margin: 0 0 8px;
  color: #4a3f33;
  line-height: 1.9;
  font-size: 14px;
}

.dialog-detail {
  margin: 0 0 4px;
  padding: 10px 12px;
  color: #6f6557;
  background: #f4ecdf;
  border-left: 2px solid rgba(159, 45, 34, 0.35);
  font-size: 12px;
  line-height: 1.8;
  word-break: break-all;
}

.dialog-actions {
  display: flex;
  justify-content: flex-end;
  gap: 10px;
  margin-top: 22px;
}

.dialog-button {
  min-height: 38px;
  padding: 0 20px;
  color: #6b6154;
  background: transparent;
  border: 1px solid rgba(84, 67, 46, 0.28);
  cursor: pointer;
  font-size: 13px;
  transition: 0.18s ease;
}

.dialog-button:hover {
  color: #9f2d22;
  border-color: rgba(159, 45, 34, 0.45);
}

.dialog-button.primary {
  color: #fff8ec;
  background: #9f2d22;
  border-color: #9f2d22;
}

.dialog-button.primary:hover {
  background: #8b2419;
}

.dialog-button.danger {
  background: #a83226;
  border-color: #a83226;
}

.dialog-enter-from,
.dialog-leave-to {
  opacity: 0;
}

.dialog-enter-from .dialog-card,
.dialog-leave-to .dialog-card {
  transform: translateY(12px) scale(0.98);
}

.dialog-enter-active,
.dialog-leave-active,
.dialog-enter-active .dialog-card,
.dialog-leave-active .dialog-card {
  transition: 0.22s ease;
}
</style>
