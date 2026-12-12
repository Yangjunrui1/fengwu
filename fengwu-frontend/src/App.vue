<!-- 应用外壳：站头 + RouterView + 窗棂分隔 + 页脚 + 全局弹窗 -->
<script setup>
import { onBeforeUnmount, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import SiteHeader from './components/SiteHeader.vue'
import SiteFooter from './components/SiteFooter.vue'
import LatticeDivider from './components/LatticeDivider.vue'
import AppDialog from './components/AppDialog.vue'
import { useAuthStore } from './stores/auth'

const auth = useAuthStore()
const router = useRouter()

async function bootstrap() {
  if (auth.isLoggedIn) {
    await auth.refresh()
  }
}

function handleUnauthorized() {
  auth.logout()

  router.push({
    name: 'auth',
    query: {
      redirect: router.currentRoute.value.fullPath
    }
  })
}

onMounted(() => {
  bootstrap()
  window.addEventListener(
      'fengwu:unauthorized',
      handleUnauthorized
  )
})

onBeforeUnmount(() => {
  window.removeEventListener(
      'fengwu:unauthorized',
      handleUnauthorized
  )
})
</script>

<template>
  <div class="app-shell">
    <SiteHeader />

    <main class="app-main">
      <RouterView />
    </main>

    <LatticeDivider tone="light" />
    <SiteFooter />

    <AppDialog />
  </div>
</template>
