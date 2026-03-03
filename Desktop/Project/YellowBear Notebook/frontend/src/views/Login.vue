<template>
  <div class="auth-page">
    <div class="auth-card">
      <div class="auth-header">
        <div class="bear-icon">🐻</div>
        <h2>欢迎回来</h2>
        <p class="subtitle">登录您的问题本账号</p>
      </div>

      <div v-if="showError && error" class="message message-error" :class="{ shake: showError }">
        <svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><line x1="12" y1="8" x2="12" y2="12"/><line x1="12" y1="16" x2="12.01" y2="16"/></svg>
        {{ error }}
      </div>

      <form @submit.prevent="handleLogin" class="auth-form">
        <div class="input-group">
          <label>
            <svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/></svg>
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

        <div class="remember-me">
          <label class="checkbox-label">
            <input type="checkbox" v-model="form.remember" />
            <span class="checkbox-custom"></span>
            15天免登录
          </label>
        </div>

        <button type="submit" class="btn btn-full" :disabled="loading">
          <span v-if="loading" class="loading-spinner"></span>
          <span v-else>登 录</span>
        </button>
      </form>

      <p class="auth-footer">
        还没有账号？
        <router-link to="/register">立即注册</router-link>
      </p>
    </div>

    <div class="decorative-bears">
      <span class="bear bear-1">�</span>
      <span class="bear bear-2">🐻</span>
      <span class="bear bear-3">🎯</span>
    </div>
  </div>
</template>

<script setup>
import { ref, reactive, nextTick } from 'vue';
import { useRouter } from 'vue-router';
import { useUserStore } from '../stores/user';

const router = useRouter();
const userStore = useUserStore();

const form = reactive({
  account: '',
  password: '',
  remember: false
});

const loading = ref(false);
const error = ref('');
const showError = ref(false);

const handleLogin = async () => {
  error.value = '';
  loading.value = true;

  try {
    console.log('开始登录...', form.account, 'remember:', form.remember);
    const res = await userStore.login(form.account, form.password, form.remember);
    console.log('登录结果:', res);
    if (res.success) {
      router.push('/');
    } else {
      error.value = res.message || '登录失败';
      showError.value = true;
    }
  } catch (e) {
    console.error('登录错误:', e);
    error.value = e.message || e.msg || '登录失败，请稍后重试';
    showError.value = true;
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

.remember-me {
  margin-bottom: 20px;
}

.checkbox-label {
  display: flex;
  align-items: center;
  gap: 10px;
  cursor: pointer;
  color: var(--color-text-medium);
  font-size: 15px;
}

.checkbox-label input {
  display: none;
}

.checkbox-custom {
  width: 20px;
  height: 20px;
  border: 2px solid var(--color-primary-dark);
  border-radius: 4px;
  display: flex;
  align-items: center;
  justify-content: center;
  transition: all 0.2s;
}

.checkbox-label input:checked + .checkbox-custom {
  background: var(--color-primary);
}

.checkbox-label input:checked + .checkbox-custom::after {
  content: '✓';
  color: var(--color-text-dark);
  font-weight: bold;
  font-size: 14px;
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
  top: 10%;
  left: 10%;
  animation-delay: 0s;
}

.bear-2 {
  top: 60%;
  right: 10%;
  animation-delay: 2s;
}

.bear-3 {
  bottom: 15%;
  left: 15%;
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

.message.shake {
  animation: shake 0.5s ease-in-out;
}

@keyframes shake {
  0%, 100% { transform: translateX(0); }
  10%, 30%, 50%, 70%, 90% { transform: translateX(-5px); }
  20%, 40%, 60%, 80% { transform: translateX(5px); }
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
