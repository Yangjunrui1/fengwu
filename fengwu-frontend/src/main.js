// 应用入口：创建 Vue 实例、挂载 Pinia/Router、读取主题偏好
import { createApp } from 'vue'
import { createPinia } from 'pinia'
import App from './App.vue'
import router from './router'
import './style.css'

const themeParam = new URLSearchParams(window.location.search).get('theme')

if (themeParam === 'night' || themeParam === 'day') {
  localStorage.setItem('fengwu_theme', themeParam)
}

if (localStorage.getItem('fengwu_theme') === 'night') {
  document.documentElement.dataset.theme = 'night'
}

const app = createApp(App)

app.use(createPinia())
app.use(router)
app.mount('#app')