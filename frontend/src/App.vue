<template>
  <div class="app-shell">
    <header class="topbar">
      <h1>班级日志与电子相册管理系统</h1>
      <nav>
        <RouterLink to="/logs">日志</RouterLink>
        <button v-if="token" @click="logout">退出</button>
      </nav>
    </header>
    <main>
      <RouterView />
    </main>
  </div>
</template>

<script setup>
import { computed } from 'vue'
import { useRouter } from 'vue-router'

const router = useRouter()
const token = computed(() => localStorage.getItem('token'))

function logout() {
  localStorage.removeItem('token')
  router.push('/login')
}
</script>
