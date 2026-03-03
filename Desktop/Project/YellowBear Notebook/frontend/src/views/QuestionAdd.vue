<template>
  <div class="question-add">
    <div class="page-header">
      <button class="btn btn-back" @click="goBack">
        <svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><line x1="19" y1="12" x2="5" y2="12"/><polyline points="12 19 5 12 12 5"/></svg>
        返回
      </button>
    </div>

    <h2 class="page-title">
      <span class="icon">➕</span>
      添加问题
    </h2>

    <div v-if="error" class="message message-error">
      <svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><line x1="12" y1="8" x2="12" y2="12"/><line x1="12" y1="16" x2="12.01" y2="16"/></svg>
      {{ error }}
    </div>

    <div v-if="success" class="message message-success">
      <svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"/><polyline points="22 4 12 14.01 9 11.01"/></svg>
      添加成功！正在跳转...
    </div>

    <form @submit.prevent="handleSubmit" class="card form-card">
      <div class="input-group">
        <label>
          <span class="label-icon">📖</span>
          学科
        </label>
        <select v-model="form.subject" class="input select">
          <option value="">请选择学科（可选）</option>
          <option value="语文">语文</option>
          <option value="数学">数学</option>
          <option value="英语">英语</option>
          <option value="物理">物理</option>
          <option value="化学">化学</option>
          <option value="生物">生物</option>
          <option value="地理">地理</option>
          <option value="历史">历史</option>
          <option value="政治">政治</option>
        </select>
      </div>

      <div class="input-group">
        <label>
          <span class="label-icon">📚</span>
          我的问题 <span class="required">*</span>
        </label>
        <textarea
          v-model="form.title"
          class="input textarea"
          rows="4"
          placeholder="请输入你的问题"
          required
        ></textarea>
      </div>

      <div class="input-group">
        <label>
          <span class="label-icon">✅</span>
          正确答案
        </label>
        <textarea
          v-model="form.answer"
          class="input textarea"
          rows="3"
          placeholder="请输入正确答案"
        ></textarea>
      </div>

      <div class="input-group">
        <label>
          <span class="label-icon">💡</span>
          我的笔记
        </label>
        <textarea
          v-model="form.note"
          class="input textarea"
          rows="3"
          placeholder="请输入你的笔记"
        ></textarea>
      </div>

      <button type="submit" class="btn btn-submit" :disabled="loading">
        <span v-if="loading" class="loading-spinner"></span>
        <span v-else>
          <svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="20 6 9 17 4 12"/></svg>
          提 交
        </span>
      </button>
    </form>

    <div class="tip-card">
      <svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><line x1="12" y1="16" x2="12" y2="12"/><line x1="12" y1="8" x2="12.01" y2="8"/></svg>
      <p>每天至少添加 <strong>1 条</strong> 问题，否则22:00会收到提醒哦！</p>
    </div>
  </div>
</template>

<script setup>
import { ref, reactive } from 'vue';
import { useRouter } from 'vue-router';
import { questionAPI } from '../api';

const router = useRouter();

const form = reactive({
  subject: '',
  title: '',
  answer: '',
  note: ''
});

const loading = ref(false);
const error = ref('');
const success = ref(false);

const handleSubmit = async () => {
  if (!form.title.trim()) {
    error.value = '请输入你的问题';
    return;
  }

  error.value = '';
  loading.value = true;

  try {
    const res = await questionAPI.create(form);
    if (res.success) {
      success.value = true;
      setTimeout(() => {
        router.push('/');
      }, 1000);
    } else {
      error.value = res.message || '添加失败';
    }
  } catch (e) {
    error.value = e.message || '添加失败，请稍后重试';
  } finally {
    loading.value = false;
  }
};

const goBack = () => {
  router.push('/');
};
</script>

<style scoped>
.question-add {
  padding-bottom: 40px;
}

.page-header {
  margin-bottom: 16px;
}

.btn-back {
  display: inline-flex;
  align-items: center;
  gap: 8px;
  padding: 10px 16px;
  background: var(--color-bg-white);
  border: 2px solid var(--color-primary);
  color: var(--color-text-dark);
}

.btn-back:hover {
  background: var(--color-primary);
}

.page-title {
  font-size: 26px;
  color: var(--color-text-dark);
  margin-bottom: 24px;
  display: flex;
  align-items: center;
  gap: 10px;
}

.page-title .icon {
  font-size: 28px;
}

/* Today Added Card */
.today-added-card {
  background: linear-gradient(135deg, #E8F5E9 0%, #C8E6C9 100%);
  border-radius: var(--radius-xl);
  padding: 40px;
  text-align: center;
  border: 2px solid var(--color-success);
  margin-bottom: 24px;
  animation: slideUp 0.4s ease-out;
}

@keyframes slideUp {
  from {
    opacity: 0;
    transform: translateY(20px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

.today-badge {
  width: 64px;
  height: 64px;
  background: var(--color-success);
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  margin: 0 auto 20px;
  color: white;
  animation: bounce 2s ease-in-out infinite;
}

@keyframes bounce {
  0%, 100% { transform: translateY(0); }
  50% { transform: translateY(-10px); }
}

.today-added-card h3 {
  font-size: 22px;
  color: var(--color-success);
  margin-bottom: 12px;
}

.today-question {
  color: var(--color-text-medium);
  font-size: 15px;
  margin-bottom: 16px;
  padding: 12px;
  background: rgba(255, 255, 255, 0.6);
  border-radius: var(--radius-md);
}

.hint {
  color: var(--color-text-light);
  font-size: 14px;
}

/* Form Card */
.form-card {
  padding: 32px;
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

.label-icon {
  font-size: 16px;
}

.required {
  color: var(--color-error);
}

.textarea {
  resize: vertical;
  min-height: 100px;
}

.select {
  appearance: none;
  background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='12' height='12' viewBox='0 0 24 24' fill='none' stroke='%23666' stroke-width='2'%3E%3Cpolyline points='6 9 12 15 18 9'%3E%3C/polyline%3E%3C/svg%3E");
  background-repeat: no-repeat;
  background-position: right 12px center;
  padding-right: 36px;
  cursor: pointer;
}

.btn-submit {
  width: 100%;
  padding: 16px;
  font-size: 18px;
  margin-top: 8px;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 10px;
}

/* Tip Card */
.tip-card {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 16px 20px;
  background: linear-gradient(135deg, #FFF8E1 0%, #FFECB3 100%);
  border-radius: var(--radius-md);
  border: 2px solid #FFE082;
  margin-top: 20px;
}

.tip-card svg {
  color: #F57F17;
  flex-shrink: 0;
}

.tip-card p {
  color: var(--color-text-medium);
  font-size: 14px;
}

.tip-card strong {
  color: var(--color-primary-dark);
}

.message {
  display: flex;
  align-items: center;
  gap: 10px;
}

@media (max-width: 600px) {
  .form-card {
    padding: 24px;
  }

  .today-added-card {
    padding: 30px 20px;
  }
}
</style>
