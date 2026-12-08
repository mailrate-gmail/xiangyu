import { createApp } from 'vue'
import { createRouter, createWebHistory } from 'vue-router'
import App from './App.vue'
import LoginView from './views/LoginView.vue'
import LogsView from './views/LogsView.vue'
import './style.css'

const routes = [
  { path: '/', redirect: '/logs' },
  { path: '/login', component: LoginView },
  { path: '/logs', component: LogsView }
]

const router = createRouter({
  history: createWebHistory(),
  routes
})

router.beforeEach((to) => {
  if (to.path !== '/login' && !localStorage.getItem('token')) {
    return '/login'
  }
})

createApp(App).use(router).mount('#app')
