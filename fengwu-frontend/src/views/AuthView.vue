<!-- 登录与注册页（同页切换），含演示账号一键填入 -->
<script setup>
import { reactive, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useAuthStore } from '../stores/auth'

const auth = useAuthStore()
const route = useRoute()
const router = useRouter()

const mode = ref('login')
const loading = ref(false)
const errorMessage = ref('')

const loginForm = reactive({
  username: '',
  password: ''
})

const registerForm = reactive({
  username: '',
  nickname: '',
  phone: '',
  password: '',
  confirmPassword: ''
})

const demos = [
  {
    label: '普通用户',
    username: 'user1',
    password: 'user123'
  },
  {
    label: '商家',
    username: 'merchant1',
    password: 'merchant123'
  },
  {
    label: '管理员',
    username: 'admin',
    password: 'admin123'
  }
]

function useDemo(demo) {
  mode.value = 'login'
  loginForm.username = demo.username
  loginForm.password = demo.password
  errorMessage.value = ''
}

function redirectAfterLogin(user) {
  const redirect = String(route.query.redirect || '')

  if (redirect) {
    router.push(redirect)
    return
  }

  if (user.role === 'ADMIN') {
    router.push('/admin')
    return
  }

  if (user.role === 'MERCHANT') {
    router.push('/merchant')
    return
  }

  router.push('/')
}

async function submitLogin() {
  errorMessage.value = ''
  loading.value = true

  try {
    const user = await auth.login(loginForm)
    redirectAfterLogin(user)
  } catch (error) {
    errorMessage.value = error.message
  } finally {
    loading.value = false
  }
}

async function submitRegister() {
  errorMessage.value = ''

  if (
      registerForm.password !==
      registerForm.confirmPassword
  ) {
    errorMessage.value = '两次输入的密码不一致'
    return
  }

  loading.value = true

  try {
    const user = await auth.register({
      username: registerForm.username,
      nickname: registerForm.nickname,
      phone: registerForm.phone,
      password: registerForm.password
    })

    redirectAfterLogin(user)
  } catch (error) {
    errorMessage.value = error.message
  } finally {
    loading.value = false
  }
}
</script>

<template>
  <div class="auth-page">
    <section class="auth-art">
      <div class="art-copy">
        <span>汴</span>
        <h1>一城宋韵<br />半城烟火</h1>
        <p>从一件风物开始，重新认识开封。</p>
      </div>
    </section>

    <section class="auth-panel">
      <span class="eyebrow">入席风物集</span>

      <h2>
        {{ mode === 'login' ? '欢迎回来' : '新客入席' }}
      </h2>

      <p class="intro">
        {{
          mode === 'login'
              ? '登录后收藏、下单和管理你的开封心选。'
              : '注册普通用户，开启你的风物之旅。'
        }}
      </p>

      <div class="auth-tabs">
        <button
            :class="{ active: mode === 'login' }"
            type="button"
            @click="mode = 'login'; errorMessage = ''"
        >
          登录
        </button>

        <button
            :class="{ active: mode === 'register' }"
            type="button"
            @click="mode = 'register'; errorMessage = ''"
        >
          注册
        </button>
      </div>

      <div v-if="errorMessage" class="notice error">
        {{ errorMessage }}
      </div>

      <form
          v-if="mode === 'login'"
          class="auth-form"
          @submit.prevent="submitLogin"
      >
        <label>
          <span>用户名</span>
          <input
              v-model="loginForm.username"
              autocomplete="username"
              placeholder="请输入用户名"
          />
        </label>

        <label>
          <span>密码</span>
          <input
              v-model="loginForm.password"
              type="password"
              autocomplete="current-password"
              placeholder="请输入密码"
          />
        </label>

        <button
            class="ink-button"
            type="submit"
            :disabled="loading"
        >
          {{ loading ? '登录中…' : '进入风物集' }}
        </button>
      </form>

      <form
          v-else
          class="auth-form"
          @submit.prevent="submitRegister"
      >
        <div class="two-columns">
          <label>
            <span>用户名</span>
            <input
                v-model="registerForm.username"
                autocomplete="username"
                placeholder="4到20位字母或数字"
            />
          </label>

          <label>
            <span>昵称</span>
            <input
                v-model="registerForm.nickname"
                placeholder="怎么称呼你"
            />
          </label>
        </div>

        <label>
          <span>手机号（选填）</span>
          <input
              v-model="registerForm.phone"
              placeholder="用于演示联系信息"
          />
        </label>

        <div class="two-columns">
          <label>
            <span>密码</span>
            <input
                v-model="registerForm.password"
                type="password"
                autocomplete="new-password"
                placeholder="至少6位"
            />
          </label>

          <label>
            <span>确认密码</span>
            <input
                v-model="registerForm.confirmPassword"
                type="password"
                autocomplete="new-password"
                placeholder="再次输入"
            />
          </label>
        </div>

        <button
            class="ink-button"
            type="submit"
            :disabled="loading"
        >
          {{ loading ? '注册中…' : '注册并进入' }}
        </button>
      </form>

      <div class="demo-section">
        <div class="demo-title">
          <span>演示账号</span>
          <em>点击自动填入</em>
        </div>

        <div class="demo-grid">
          <button
              v-for="demo in demos"
              :key="demo.username"
              type="button"
              @click="useDemo(demo)"
          >
            <strong>{{ demo.label }}</strong>
            <span>{{ demo.username }}</span>
            <small>{{ demo.password }}</small>
          </button>
        </div>
      </div>
    </section>
  </div>
</template>

<style scoped>
.auth-page {
  min-height: calc(100vh - 110px);
  display: grid;
  grid-template-columns: 1fr 1fr;
}

.auth-art {
  display: flex;
  align-items: flex-end;
  padding: 56px;
  color: #f1e6d5;
  background:
      linear-gradient(
          0deg,
          rgba(30, 43, 34, 0.92),
          rgba(30, 43, 34, 0.15)
      ),
      url("/assets/photos/products/3-woodblock-print.jpg")
      center / cover;
}

.art-copy > span {
  width: 48px;
  height: 58px;
  display: grid;
  place-items: center;
  margin-bottom: 18px;
  color: #efc994;
  border: 2px solid #efc994;
  font-family: var(--serif);
  font-size: 24px;
}

.art-copy h1 {
  margin: 0;
  font-family: var(--serif);
  font-size: clamp(40px, 5vw, 66px);
  font-weight: 400;
  line-height: 1.35;
}

.art-copy p {
  color: #c9c2b5;
}

.auth-panel {
  width: min(560px, calc(100% - 64px));
  margin: auto;
  padding: 54px 0;
}

.auth-panel h2 {
  margin: 0;
  font-family: var(--serif);
  font-size: 42px;
  font-weight: 500;
}

.intro {
  margin: 8px 0 24px;
  color: var(--ink-soft);
}

.auth-tabs {
  display: grid;
  grid-template-columns: 1fr 1fr;
  margin-bottom: 22px;
  border-bottom: 1px solid var(--line);
}

.auth-tabs button {
  padding: 12px;
  color: var(--ink-soft);
  background: transparent;
  border: 0;
  border-bottom: 2px solid transparent;
  cursor: pointer;
}

.auth-tabs button.active {
  color: var(--red);
  border-color: var(--red);
  font-weight: 600;
}

.auth-form {
  display: grid;
  gap: 15px;
  margin-top: 18px;
}

.auth-form label {
  display: grid;
  gap: 7px;
}

.auth-form label > span {
  color: var(--ink-soft);
  font-size: 12px;
}

.auth-form input {
  width: 100%;
  height: 44px;
  padding: 0 12px;
  border: 1px solid var(--line);
  background: var(--paper-light);
  outline: none;
}

.auth-form input:focus {
  border-color: rgba(159, 45, 34, 0.5);
}

.two-columns {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 12px;
}

.auth-form .ink-button {
  width: 100%;
  margin-top: 5px;
}

.demo-section {
  margin-top: 26px;
  padding-top: 20px;
  border-top: 1px solid var(--line);
}

.demo-title {
  display: flex;
  justify-content: space-between;
  margin-bottom: 10px;
  color: var(--ink-soft);
  font-size: 11px;
}

.demo-title em {
  font-style: normal;
}

.demo-grid {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 8px;
}

.demo-grid button {
  display: grid;
  gap: 4px;
  padding: 11px;
  text-align: left;
  border: 1px solid var(--line);
  background: var(--surface);
  cursor: pointer;
}

.demo-grid strong {
  font-family: var(--serif);
}

.demo-grid span {
  color: var(--red);
  font-size: 10px;
}

.demo-grid small {
  color: var(--ink-soft);
  font-size: 10px;
}

@media (max-width: 860px) {
  .auth-page {
    grid-template-columns: 1fr;
  }

  .auth-art {
    min-height: 300px;
    padding: 30px;
  }

  .auth-panel {
    padding: 42px 0 54px;
  }
}

@media (max-width: 520px) {
  .auth-panel {
    width: calc(100% - 28px);
  }

  .two-columns,
  .demo-grid {
    grid-template-columns: 1fr;
  }
}
</style>