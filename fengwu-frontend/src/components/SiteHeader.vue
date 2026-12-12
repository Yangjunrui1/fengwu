<!-- 站头：印章 logo、角色导航、内联搜索（热词/最近）、昼夜切换、购物篮 -->
<script setup>
import { computed, onBeforeUnmount, onMounted, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useAuthStore } from '../stores/auth'

const auth = useAuthStore()
const route = useRoute()
const router = useRouter()

const HOT_WORDS = [
  '汴绣', '朱仙镇年画', '菊花茶', '花生糕',
  '官瓷', '灌汤包', '香囊', '茶点'
]

const isNight = ref(false)

const keyword = ref('')
const focused = ref(false)
const searchWrap = ref(null)
const recent = ref([])

const panelOpen = computed(
    () => focused.value || keyword.value.length > 0
)

const panelWords = computed(() =>
    keyword.value.trim() ? [] : (recent.value.length ? recent.value : HOT_WORDS)
)

function loadRecent() {
  try {
    recent.value = JSON.parse(
        localStorage.getItem('fengwu_recent_search') || '[]'
    ).slice(0, 5)
  } catch {
    recent.value = []
  }
}

function remember(word) {
  const next = [word, ...recent.value.filter((item) => item !== word)]
      .slice(0, 5)
  recent.value = next
  localStorage.setItem('fengwu_recent_search', JSON.stringify(next))
}

function submitSearch() {
  const value = keyword.value.trim()

  if (!value) {
    return
  }

  remember(value)
  focused.value = false

  router.push({
    name: 'products',
    query: { keyword: value }
  })
}

function pickWord(word) {
  keyword.value = word
  submitSearch()
}

function clearKeyword() {
  keyword.value = ''
}

function onDocumentClick(event) {
  if (!searchWrap.value?.contains(event.target)) {
    focused.value = false
  }
}

function onKeydown(event) {
  if (event.key === 'Escape') {
    focused.value = false
  }
}

function applyTheme(night) {
  isNight.value = night
  document.documentElement.dataset.theme = night ? 'night' : 'day'
  localStorage.setItem('fengwu_theme', night ? 'night' : 'day')
}

function toggleTheme() {
  applyTheme(!isNight.value)
}

function logout() {
  auth.logout()
  router.push('/')
}

onMounted(() => {
  isNight.value = document.documentElement.dataset.theme === 'night'
  loadRecent()
  document.addEventListener('click', onDocumentClick)
  document.addEventListener('keydown', onKeydown)
})

onBeforeUnmount(() => {
  document.removeEventListener('click', onDocumentClick)
  document.removeEventListener('keydown', onKeydown)
})
</script>

<template>
  <header class="site-header">
    <div class="top-line">
      <div class="container top-line-inner">
        <span>开封特色 · 非遗手作 · 宋韵生活</span>
        <span>课程演示平台 · 模拟交易</span>
      </div>
    </div>

    <div class="container header-main">
      <RouterLink to="/" class="brand">
        <span class="brand-seal" aria-hidden="true">
          <svg viewBox="0 0 44 44" role="img">
            <defs>
              <filter id="sealRough">
                <feTurbulence
                    type="fractalNoise"
                    baseFrequency="0.55"
                    numOctaves="2"
                    result="noise"
                />
                <feDisplacementMap
                    in="SourceGraphic"
                    in2="noise"
                    scale="1.4"
                    xChannelSelector="R"
                    yChannelSelector="G"
                />
              </filter>
            </defs>
            <g filter="url(#sealRough)">
              <rect x="2" y="2" width="40" height="40" rx="2" fill="#a83226" />
              <rect
                  x="6"
                  y="6"
                  width="32"
                  height="32"
                  fill="none"
                  stroke="#fff6e6"
                  stroke-width="1.3"
                  opacity="0.92"
              />
              <text
                  x="22"
                  y="30.5"
                  text-anchor="middle"
                  font-size="21"
                  font-family="'AR PL UKai CN', 'Kaiti SC', serif"
                  fill="#fff6e6"
              >
                汴
              </text>
            </g>
          </svg>
        </span>
        <span class="brand-copy">
          <strong>汴京风物集</strong>
          <small>BIANJING FINDS</small>
        </span>
      </RouterLink>

      <nav class="main-nav">
        <RouterLink to="/">首页</RouterLink>
        <RouterLink to="/products">风物市集</RouterLink>

        <RouterLink
            v-if="auth.isLoggedIn"
            to="/orders"
        >
          我的订单
        </RouterLink>

        <RouterLink
            v-if="auth.role === 'USER'"
            to="/account"
        >
          个人中心
        </RouterLink>

        <RouterLink
            v-if="auth.role === 'MERCHANT'"
            to="/merchant"
        >
          商家工作台
        </RouterLink>

        <RouterLink
            v-if="auth.role === 'ADMIN'"
            to="/admin"
        >
          管理后台
        </RouterLink>
      </nav>

      <div class="header-actions">
        <div
            ref="searchWrap"
            class="header-search"
            :class="{ active: panelOpen }"
        >
          <form class="search-box" @submit.prevent="submitSearch">
            <span class="search-icon" aria-hidden="true">
              <svg viewBox="0 0 20 20" width="15" height="15">
                <circle
                    cx="8.5"
                    cy="8.5"
                    r="5.5"
                    fill="none"
                    stroke="currentColor"
                    stroke-width="1.7"
                />
                <path
                    d="M12.8 12.8 L17 17"
                    stroke="currentColor"
                    stroke-width="1.7"
                    stroke-linecap="round"
                />
              </svg>
            </span>

            <input
                v-model="keyword"
                type="search"
                class="search-input"
                placeholder="搜风物 / 产地 / 标签"
                aria-label="搜索风物"
                autocomplete="off"
                @focus="focused = true"
            />

            <button
                v-if="keyword"
                class="search-clear"
                type="button"
                aria-label="清空搜索"
                @click="clearKeyword"
            >
              ×
            </button>

            <button class="search-submit" type="submit">
              搜索
            </button>
          </form>

          <div v-if="panelOpen" class="search-panel">
            <p class="panel-title">
              {{ keyword.trim() ? '按下回车搜索' : (recent.length ? '最近搜索' : '大家都在搜') }}
            </p>

            <div v-if="panelWords.length" class="panel-words">
              <button
                  v-for="word in panelWords"
                  :key="word"
                  type="button"
                  class="word-chip"
                  @click="pickWord(word)"
              >
                {{ word }}
              </button>
            </div>

            <p v-else class="panel-hint">
              搜"{{ keyword.trim() }}"，回车即可查看风物市集的结果
            </p>
          </div>
        </div>

        <button
            class="theme-toggle"
            type="button"
            :aria-label="isNight ? '切换到白日' : '切换到夜市'"
            :title="isNight ? '切换到白日' : '切换到夜市'"
            @click="toggleTheme"
        >
          <span class="theme-dot" :class="{ moon: isNight }"></span>
          {{ isNight ? '夜市' : '白日' }}
        </button>

        <RouterLink
            v-if="auth.role !== 'ADMIN'"
            to="/cart"
            class="circle-link"
        >
          篮
        </RouterLink>

        <template v-if="auth.isLoggedIn">
          <span class="user-name">
            {{ auth.user?.nickname }}
          </span>

          <button
              class="logout-button"
              type="button"
              @click="logout"
          >
            退出
          </button>
        </template>

        <RouterLink
            v-else
            :to="{
            name: 'auth',
            query: { redirect: route.fullPath }
          }"
            class="login-button"
        >
          登录 / 注册
        </RouterLink>
      </div>
    </div>
  </header>
</template>

<style scoped>
.site-header {
  position: sticky;
  top: 0;
  z-index: 50;
  border-bottom: 1px solid rgba(85, 65, 42, 0.16);
  background: rgba(249, 244, 234, 0.96);
  backdrop-filter: blur(16px);
}

.top-line {
  color: #f8ead2;
  background: #762018;
  font-size: 12px;
  letter-spacing: 0.08em;
}

.top-line-inner {
  min-height: 30px;
  display: flex;
  align-items: center;
  justify-content: space-between;
}

.container {
  width: min(1220px, calc(100% - 40px));
  margin: 0 auto;
}

.header-main {
  min-height: 76px;
  display: flex;
  align-items: center;
  gap: 26px;
}

.brand {
  display: flex;
  align-items: center;
  gap: 12px;
  color: #29231d;
  text-decoration: none;
  flex-shrink: 0;
}

.brand-seal {
  width: 42px;
  height: 42px;
  flex-shrink: 0;
  display: block;
  filter: drop-shadow(0 2px 4px rgba(120, 32, 24, 0.18));
}

.brand-seal svg {
  width: 100%;
  height: 100%;
  display: block;
}

.brand-copy strong,
.brand-copy small {
  display: block;
}

.brand-copy strong {
  font-family: var(--kai, "AR PL UKai CN", serif);
  font-size: 21px;
  letter-spacing: 0.1em;
}

.brand-copy small {
  margin-top: 2px;
  color: #7b7063;
  font-size: 9px;
  letter-spacing: 0.22em;
}

.main-nav {
  display: flex;
  align-items: center;
  gap: 20px;
  white-space: nowrap;
}

.main-nav a {
  padding: 26px 0;
  color: #70675b;
  font-size: 14px;
  text-decoration: none;
  transition: color 0.2s ease;
}

.main-nav a:hover,
.main-nav a.router-link-exact-active {
  color: #9f2d22;
}

.header-actions {
  display: flex;
  align-items: center;
  gap: 10px;
  margin-left: auto;
}

/* ---------- 搜索框 ---------- */
.header-search {
  position: relative;
  width: 226px;
  transition: width 0.25s ease;
}

.header-search.active {
  width: 290px;
}

.search-box {
  display: flex;
  align-items: center;
  gap: 6px;
  height: 38px;
  padding: 0 4px 0 12px;
  background: var(--surface-solid);
  border: 1px solid rgba(85, 65, 42, 0.22);
  border-radius: 999px;
  transition: border-color 0.2s ease, box-shadow 0.2s ease, background 0.2s ease;
}

.header-search.active .search-box {
  background: #ffffff;
  border-color: rgba(159, 45, 34, 0.55);
  box-shadow: 0 0 0 3px rgba(159, 45, 34, 0.09);
}

.search-icon {
  display: grid;
  place-items: center;
  color: #9a8f80;
  flex-shrink: 0;
}

.header-search.active .search-icon {
  color: #9f2d22;
}

.search-input {
  flex: 1;
  min-width: 0;
  height: 100%;
  padding: 0;
  color: #332c25;
  background: transparent;
  border: 0;
  outline: none;
  font-size: 13px;
}

.search-input::placeholder {
  color: #a99e90;
}

.search-input::-webkit-search-cancel-button {
  display: none;
}

.search-clear {
  width: 18px;
  height: 18px;
  display: grid;
  place-items: center;
  padding: 0;
  color: #8d8477;
  background: var(--surface-sunk);
  border: 0;
  border-radius: 50%;
  cursor: pointer;
  font-size: 13px;
  line-height: 1;
}

.search-clear:hover {
  color: #fff;
  background: #9f2d22;
}

.search-submit {
  height: 30px;
  padding: 0 14px;
  color: #fff8ec;
  background: #9f2d22;
  border: 0;
  border-radius: 999px;
  cursor: pointer;
  font-size: 12px;
  letter-spacing: 0.06em;
  transition: background 0.2s ease;
}

.search-submit:hover {
  background: #8b2419;
}

.search-panel {
  position: absolute;
  top: calc(100% + 10px);
  right: 0;
  width: 320px;
  padding: 14px 16px 16px;
  background: var(--surface-solid);
  border: 1px solid rgba(85, 65, 42, 0.16);
  box-shadow: 0 22px 50px rgba(70, 50, 25, 0.16);
  z-index: 60;
}

.panel-title {
  margin: 0 0 10px;
  color: #9a8f80;
  font-size: 11px;
  letter-spacing: 0.14em;
}

.panel-words {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
}

.word-chip {
  padding: 6px 12px;
  color: #5c5347;
  background: var(--surface-chip);
  border: 1px solid transparent;
  border-radius: 999px;
  cursor: pointer;
  font-size: 12px;
  transition: 0.18s ease;
}

.word-chip:hover {
  color: #9f2d22;
  background: #fdf6ea;
  border-color: rgba(159, 45, 34, 0.35);
}

.panel-hint {
  margin: 0;
  color: #6f665a;
  font-size: 12px;
  line-height: 1.7;
}

/* ---------- 日 / 夜 ---------- */
.theme-toggle {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  padding: 7px 11px;
  color: #6f6557;
  background: transparent;
  border: 1px solid rgba(85, 65, 42, 0.18);
  border-radius: 999px;
  cursor: pointer;
  font-size: 12px;
  transition: 0.2s ease;
}

.theme-toggle:hover {
  color: var(--red);
  border-color: rgba(159, 45, 34, 0.4);
}

.theme-dot {
  width: 9px;
  height: 9px;
  border-radius: 50%;
  background: #d8a342;
  box-shadow: 0 0 0 3px rgba(216, 163, 66, 0.18);
  transition: 0.2s ease;
}

.theme-dot.moon {
  background: #cfd6d9;
  box-shadow: 0 0 0 3px rgba(207, 214, 217, 0.18);
}

.logout-button {
  padding: 7px 10px;
  color: #655b4f;
  background: transparent;
  border: 0;
  cursor: pointer;
}

.circle-link {
  width: 36px;
  height: 36px;
  display: grid;
  place-items: center;
  color: #29231d;
  border: 1px solid rgba(85, 65, 42, 0.2);
  border-radius: 50%;
  text-decoration: none;
  font-family: "Songti SC", serif;
  transition: 0.2s ease;
}

.circle-link:hover {
  color: #9f2d22;
  border-color: rgba(159, 45, 34, 0.4);
}

.user-name {
  max-width: 100px;
  overflow: hidden;
  color: #514940;
  font-size: 13px;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.login-button {
  padding: 10px 16px;
  color: #fff8ec;
  background: #9f2d22;
  text-decoration: none;
  font-size: 13px;
  transition: background 0.2s ease;
}

.login-button:hover {
  background: #8b2419;
}

@media (max-width: 1100px) {
  .header-search {
    width: 190px;
  }

  .header-search.active {
    width: 230px;
  }

  .main-nav {
    gap: 14px;
  }
}

@media (max-width: 960px) {
  .main-nav {
    gap: 12px;
  }

  .header-search,
  .user-name {
    display: none;
  }

  .search-panel {
    width: 280px;
  }
}

@media (max-width: 760px) {
  .header-main {
    flex-wrap: wrap;
    padding: 12px 0;
  }

  .main-nav {
    width: 100%;
    order: 3;
    overflow-x: auto;
  }

  .main-nav a {
    padding: 8px 0 3px;
  }

  .header-actions {
    margin-left: auto;
  }

  .top-line-inner span:last-child {
    display: none;
  }
}
</style>
