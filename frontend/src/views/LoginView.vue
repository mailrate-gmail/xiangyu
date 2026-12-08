<template>
  <section class="card auth-card">
    <h2>用户登录</h2>
    <form @submit.prevent="login">
      <label>
        用户名
        <input v-model="form.username" autocomplete="username" placeholder="请输入用户名" />
      </label>
      <label>
        密码
        <input v-model="form.password" type="password" autocomplete="current-password" placeholder="请输入密码" />
      </label>
      <p v-if="error" class="error">{{ error }}</p>
      <button :disabled="loading">{{ loading ? '登录中...' : '登录' }}</button>
    </form>
  </section>
</template>

<script setup>
import { reactive, ref } from 'vue'
import { useRouter } from 'vue-router'
import api from '../api'

const router = useRouter()
const loading = ref(false)
const error = ref('')
const form = reactive({ username: '', password: '' })

async function login() {
  error.value = ''
  loading.value = true
  try {
    const res = await api.post('/auth/login', form)
    localStorage.setItem('token', res.data.token)
    router.push('/logs')
  } catch (e) {
    error.value = e.message
  } finally {
    loading.value = false
  }
}
</script>
