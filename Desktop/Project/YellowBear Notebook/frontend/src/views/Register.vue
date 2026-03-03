<template>
  <div class="auth-page">
    <div class="auth-card">
      <div class="auth-header">
        <div class="bear-icon">🐻</div>
        <h2>注册账号</h2>
        <p class="subtitle">加入小黄熊问题本</p>
      </div>

      <div v-if="error" class="message message-error">
        <svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><line x1="12" y1="8" x2="12" y2="12"/><line x1="12" y1="16" x2="12.01" y2="16"/></svg>
        {{ error }}
      </div>

      <div v-if="success" class="message message-success">
        <svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"/><polyline points="22 4 12 14.01 9 11.01"/></svg>
        注册成功，正在跳转...
      </div>

      <form @submit.prevent="handleRegister" class="auth-form">
        <div class="input-group">
          <label>
            <svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/></svg>
            用户名
          </label>
          <input
            v-model="form.username"
            type="text"
            class="input"
            placeholder="请输入用户名"
            required
          />
        </div>

        <div class="input-group">
          <label>
            <svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="2" y="4" width="20" height="16" rx="2"/><path d="m22 7-8.97 5.7a1.94 1.94 0 0 1-2.06 0L2 7"/></svg>
            账号
          </label>
          <input
            v-model="form.account"
            type="text"
            class="input"
            placeholder="请输入账号"
            required
          />
        </div>

        <div class="input-group">
          <label>
            <svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="11" width="18" height="11" rx="2" ry="2"/><path d="M7 11V7a5 5 0 0 1 10 0v4"/></svg>
            密码
          </label>
          <input
            v-model="form.password"
            type="password"
            class="input"
            placeholder="请输入密码"
            required
          />
        </div>

        <div class="input-group">
          <label>
            <svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/></svg>
            确认密码
          </label>
          <input
            v-model="form.confirmPassword"
            type="password"
            class="input"
            placeholder="请再次输入密码"
            required
          />
        </div>

        <div class="input-group">
          <label>
            <svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M22 16.92v3a2 2 0 0 1-2.18 2 19.79 19.79 0 0 1-8.63-3.07 19.5 19.5 0 0 1-6-6 19.79 19.79 0 0 1-3.07-8.67A2 2 0 0 1 4.11 2h3a2 2 0 0 1 2 1.72 12.84 12.84 0 0 0 .7 2.81 2 2 0 0 1-.45 2.11L8.09 9.91a16 16 0 0 0 6 6l1.27-1.27a2 2 0 0 1 2.11-.45 12.84 12.84 0 0 0 2.81.7A2 2 0 0 1 22 16.92z"/></svg>
            手机号（选填）
          </label>
          <input
            v-model="form.phone"
            type="tel"
            class="input"
            placeholder="请输入手机号"
          />
        </div>

        <button type="submit" class="btn btn-full" :disabled="loading">
          <span v-if="loading" class="loading-spinner"></span>
          <span v-else>注 册</span>
        </button>
      </form>

      <p class="auth-footer">
        已有账号？
        <router-link to="/login">立即登录</router-link>
      </p>
    </div>

    <div class="decorative-bears">
      <span class="bear bear-1">📚</span>
      <span class="bear bear-2">✏️</span>
      <span class="bear bear-3">⭐</span>
    </div>
  </div>
</template>

<script setup>
import { ref, reactive } from 'vue';
import { useRouter } from 'vue-router';
import { useUserStore } from '../stores/user';

const router = useRouter();
const userStore = useUserStore();

const form = reactive({
  username: '',
  account: '',
  password: '',
  confirmPassword: '',
  phone: ''
});

const loading = ref(false);
const error = ref('');
const success = ref(false);

const handleRegister = async () => {
  error.value = '';

  // 验证确认密码
  if (form.password !== form.confirmPassword) {
    error.value = '两次输入的密码不一致';
    return;
  }

  loading.value = true;

  try {
    const res = await userStore.register({
      username: form.username,
      account: form.account,
      password: form.password,
      phone: form.phone
    });
    if (res.success) {
      success.value = true;
      setTimeout(() => {
        router.push('/');
      }, 1500);
    } else {
      error.value = res.message || '注册失败';
    }
  } catch (e) {
    error.value = e.message || '注册失败，请稍后重试';
  } finally {
    loading.value = false;
  }
};
</script>

<style scoped>
.auth-page {
  min-height: calc(100vh - 200px);
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  padding: 20px;
  position: relative;
}

.auth-card {
  background: var(--color-bg-white);
  border-radius: var(--radius-xl);
  padding: 40px;
  width: 100%;
  max-width: 420px;
  box-shadow: var(--shadow-lg);
  border: 3px solid var(--color-primary);
  position: relative;
  overflow: hidden;
  animation: slideUp 0.5s ease-out;
}

@keyframes slideUp {
  from {
    opacity: 0;
    transform: translateY(30px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

.auth-card::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  height: 6px;
  background: linear-gradient(90deg, var(--color-primary), var(--color-primary-dark), var(--color-accent));
}

.auth-header {
  text-align: center;
  margin-bottom: 32px;
}

.bear-icon {
  font-size: 64px;
  margin-bottom: 16px;
  animation: bounce 2s ease-in-out infinite;
}

@keyframes bounce {
  0%, 100% { transform: translateY(0); }
  50% { transform: translateY(-10px); }
}

.auth-header h2 {
  font-size: 28px;
  color: var(--color-text-dark);
  margin-bottom: 8px;
}

.subtitle {
  color: var(--color-text-light);
  font-size: 15px;
}

.auth-form {
  margin-bottom: 24px;
}

.input-group label {
  display: flex;
  align-items: center;
  gap: 8px;
  margin-bottom: 10px;
  font-weight: 600;
  color: var(--color-text-medium);
  font-size: 15px;
}

.input-group label svg {
  color: var(--color-primary-dark);
}

.btn-full {
  width: 100%;
  padding: 16px;
  font-size: 18px;
  margin-top: 8px;
}

.auth-footer {
  text-align: center;
  color: var(--color-text-medium);
  font-size: 15px;
}

.auth-footer a {
  color: var(--color-primary-dark);
  font-weight: 700;
  margin-left: 4px;
}

.auth-footer a:hover {
  color: var(--color-accent);
  text-decoration: underline;
}

/* Decorative Elements */
.decorative-bears {
  position: absolute;
  width: 100%;
  height: 100%;
  top: 0;
  left: 0;
  pointer-events: none;
  z-index: -1;
  overflow: hidden;
}

.bear {
  position: absolute;
  font-size: 40px;
  opacity: 0.15;
  animation: float 6s ease-in-out infinite;
}

.bear-1 {
  top: 15%;
  right: 10%;
  animation-delay: 0s;
}

.bear-2 {
  top: 50%;
  left: 8%;
  animation-delay: 2s;
}

.bear-3 {
  bottom: 20%;
  right: 15%;
  animation-delay: 4s;
}

@keyframes float {
  0%, 100% { transform: translateY(0) rotate(0deg); }
  50% { transform: translateY(-20px) rotate(10deg); }
}

.message {
  display: flex;
  align-items: center;
  gap: 10px;
}

@media (max-width: 480px) {
  .auth-card {
    padding: 32px 24px;
  }

  .bear-icon {
    font-size: 48px;
  }

  .auth-header h2 {
    font-size: 24px;
  }
}
</style>
