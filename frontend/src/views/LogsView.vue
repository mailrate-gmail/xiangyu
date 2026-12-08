<template>
  <section class="card">
    <div class="page-title">
      <h2>班级日志</h2>
      <button @click="loadLogs">刷新</button>
    </div>

    <form class="create-form" @submit.prevent="createLog">
      <input v-model="draft.title" placeholder="日志标题" />
      <textarea v-model="draft.content" placeholder="日志内容"></textarea>
      <button :disabled="creating">提交待审核</button>
    </form>

    <p v-if="error" class="error">{{ error }}</p>
    <div v-if="loading">加载中...</div>
    <ul v-else class="log-list">
      <li v-for="log in logs" :key="log.id">
        <h3>{{ log.title }}</h3>
        <p>{{ log.content }}</p>
        <small>作者：{{ log.authorName }} ｜ 状态：{{ statusText(log.status) }} ｜ {{ log.createTime }}</small>
      </li>
    </ul>
  </section>
</template>

<script setup>
import { onMounted, reactive, ref } from 'vue'
import api from '../api'

const logs = ref([])
const loading = ref(false)
const creating = ref(false)
const error = ref('')
const draft = reactive({ title: '', content: '' })

function statusText(status) {
  return ({ 0: '草稿', 1: '待审核', 2: '已通过', 3: '已驳回', 4: '已删除' })[status] || status
}

async function loadLogs() {
  loading.value = true
  error.value = ''
  try {
    const res = await api.get('/logs')
    logs.value = res.data.records
  } catch (e) {
    error.value = e.message
  } finally {
    loading.value = false
  }
}

async function createLog() {
  creating.value = true
  error.value = ''
  try {
    await api.post('/logs', { ...draft, status: 1 })
    draft.title = ''
    draft.content = ''
    await loadLogs()
  } catch (e) {
    error.value = e.message
  } finally {
    creating.value = false
  }
}

onMounted(loadLogs)
</script>
