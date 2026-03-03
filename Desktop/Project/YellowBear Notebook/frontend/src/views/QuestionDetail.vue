<template>
  <div class="question-detail">
    <div class="page-header">
      <button class="btn btn-back" @click="goBack">
        <svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><line x1="19" y1="12" x2="5" y2="12"/><polyline points="12 19 5 12 12 5"/></svg>
        返回
      </button>
    </div>

    <div v-if="loading" class="loading-container">
      <div class="loading-spinner"></div>
      <p>加载中...</p>
    </div>

    <div v-else-if="error" class="message message-error">
      <svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><line x1="12" y1="8" x2="12" y2="12"/><line x1="12" y1="16" x2="12.01" y2="16"/></svg>
      {{ error }}
    </div>

    <div v-else-if="question" class="question-content">
      <div class="table-wrapper">
        <table class="detail-table">
          <tbody>
            <tr class="header-row">
              <td colspan="2">
                <div class="question-meta">
                  <div class="question-number">#{{ question.id }}</div>
                  <span v-if="question.subject" class="subject-badge">{{ question.subject }}</span>
                </div>
                <h1 class="question-title">{{ question.title }}</h1>
                <p class="question-date">
                  <svg xmlns="http://www.w3.org/2000/svg" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="4" width="18" height="18" rx="2" ry="2"/><line x1="16" y1="2" x2="16" y2="6"/><line x1="8" y1="2" x2="8" y2="6"/><line x1="3" y1="10" x2="21" y2="10"/></svg>
                  添加于：{{ formatDate(question.created_at) }}
                </p>
              </td>
            </tr>
            <tr>
              <td colspan="2" class="field-block">
                <span class="field-tag answer-tag">
                  <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"/><polyline points="22 4 12 14.01 9 11.01"/></svg>
                  正确答案
                </span>
                <div class="field-text">{{ question.answer || '暂无' }}</div>
              </td>
            </tr>
            <tr>
              <td colspan="2" class="field-block">
                <span class="field-tag note-tag">
                  <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7"/><path d="M18.5 2.5a2.121 2.121 0 0 1 3 3L12 15l-4 1 1-4 9.5-9.5z"/></svg>
                  我的笔记
                </span>
                <div class="field-text">{{ question.note || '暂无' }}</div>
              </td>
            </tr>
          </tbody>
        </table>
      </div>

      <div class="action-buttons">
        <button class="btn btn-secondary" @click="showEditModal = true">
          <svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7"/><path d="M18.5 2.5a2.121 2.121 0 0 1 3 3L12 15l-4 1 1-4 9.5-9.5z"/></svg>
          编辑
        </button>
        <button class="btn btn-danger" @click="handleDelete">
          <svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="3 6 5 6 21 6"/><path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"/></svg>
          删除
        </button>
      </div>

      <!-- Edit Modal -->
      <div v-if="showEditModal" class="modal" @click.self="showEditModal = false">
        <div class="modal-content">
          <h3>编辑问题</h3>
          <form @submit.prevent="handleUpdate">
            <div class="input-group">
              <label>学科</label>
              <select v-model="editForm.subject" class="input select">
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
              <label>我的问题</label>
              <textarea v-model="editForm.title" class="input textarea" rows="4" required></textarea>
            </div>
            <div class="input-group">
              <label>正确答案</label>
              <textarea v-model="editForm.answer" class="input textarea" rows="3"></textarea>
            </div>
            <div class="input-group">
              <label>我的笔记</label>
              <textarea v-model="editForm.note" class="input textarea" rows="3"></textarea>
            </div>
            <div class="modal-actions">
              <button type="button" class="btn btn-secondary" @click="showEditModal = false">取消</button>
              <button type="submit" class="btn" :disabled="updating">
                {{ updating ? '保存中...' : '保存' }}
              </button>
            </div>
          </form>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, reactive, onMounted } from 'vue';
import { useRouter, useRoute } from 'vue-router';
import { questionAPI } from '../api';

const router = useRouter();
const route = useRoute();

const question = ref(null);
const loading = ref(true);
const error = ref('');
const showEditModal = ref(false);
const updating = ref(false);

const editForm = reactive({
  subject: '',
  title: '',
  answer: '',
  note: ''
});

const fetchQuestion = async () => {
  try {
    const res = await questionAPI.detail(route.params.id);
    if (res.success) {
      question.value = res.data;
      editForm.subject = res.data.subject || '';
      editForm.title = res.data.title;
      editForm.answer = res.data.answer || '';
      editForm.note = res.data.note || '';
    } else {
      error.value = res.message || '获取失败';
    }
  } catch (e) {
    error.value = e.message || '获取失败';
  } finally {
    loading.value = false;
  }
};

const handleUpdate = async () => {
  updating.value = true;
  try {
    const res = await questionAPI.update(route.params.id, editForm);
    if (res.success) {
      question.value = { ...question.value, ...editForm };
      showEditModal.value = false;
    } else {
      error.value = res.message || '更新失败';
    }
  } catch (e) {
    error.value = e.message || '更新失败';
  } finally {
    updating.value = false;
  }
};

const handleDelete = async () => {
  if (!confirm('确定要删除这个问题吗？')) return;

  try {
    const res = await questionAPI.delete(route.params.id);
    if (res.success) {
      router.push('/');
    } else {
      error.value = res.message || '删除失败';
    }
  } catch (e) {
    error.value = e.message || '删除失败';
  }
};

const goBack = () => {
  router.push('/');
};

const formatDate = (date) => {
  if (!date) return '';
  return new Date(date).toLocaleString('zh-CN', {
    year: 'numeric',
    month: 'long',
    day: 'numeric',
    hour: '2-digit',
    minute: '2-digit'
  });
};

onMounted(() => {
  fetchQuestion();
});
</script>

<style scoped>
.question-detail {
  padding-bottom: 40px;
}

.page-header {
  margin-bottom: 20px;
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

.loading-container {
  text-align: center;
  padding: 60px 20px;
  color: var(--color-text-light);
}

.loading-container .loading-spinner {
  margin: 0 auto 16px;
}

/* Table Wrapper */
.table-wrapper {
  background: #FFFFFF;
  border-radius: 20px;
  overflow: hidden;
  box-shadow: 0 8px 30px rgba(255, 217, 61, 0.2), 0 2px 10px rgba(0, 0, 0, 0.08);
  border: 1px solid rgba(255, 217, 61, 0.4);
  margin-bottom: 24px;
}

/* Detail Table */
.detail-table {
  width: 100%;
  border-collapse: separate;
  border-spacing: 0;
}

.detail-table tr {
  border: none;
}

.detail-table tr:hover {
  background: transparent;
}

/* Header Row */
.header-row td {
  padding: 28px 32px;
  background: linear-gradient(135deg, #FFFDE7 0%, #FFF9C4 50%, #FFF59D 100%);
  border-radius: 16px 16px 0 0;
  border-bottom: 3px solid var(--color-primary);
  position: relative;
}

.header-row td::after {
  content: '';
  position: absolute;
  bottom: -3px;
  left: 0;
  right: 0;
  height: 3px;
  background: linear-gradient(90deg, var(--color-primary), var(--color-primary-dark), var(--color-accent));
}

.question-number {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  background: linear-gradient(135deg, var(--color-primary) 0%, var(--color-primary-dark) 100%);
  color: #4A3728;
  font-weight: 800;
  font-size: 13px;
  padding: 8px 18px;
  border-radius: 20px;
  box-shadow: 0 4px 12px rgba(255, 159, 28, 0.4);
}

.question-meta {
  display: flex;
  align-items: center;
  gap: 12px;
  margin-bottom: 16px;
  flex-wrap: wrap;
}

.subject-badge {
  display: inline-flex;
  align-items: center;
  padding: 8px 16px;
  background: linear-gradient(135deg, #E3F2FD 0%, #BBDEFB 100%);
  color: #1565C0;
  font-weight: 700;
  font-size: 13px;
  border-radius: 20px;
  box-shadow: 0 4px 12px rgba(21, 101, 192, 0.3);
}

.select {
  appearance: none;
  background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='12' height='12' viewBox='0 0 24 24' fill='none' stroke='%23666' stroke-width='2'%3E%3Cpolyline points='6 9 12 15 18 9'%3E%3C/polyline%3E%3C/svg%3E");
  background-repeat: no-repeat;
  background-position: right 12px center;
  padding-right: 36px;
  cursor: pointer;
}

.question-title {
  font-size: 26px;
  color: #1a1a1a;
  margin-bottom: 12px;
  line-height: 1.5;
  font-weight: 700;
  text-shadow: 0 1px 1px rgba(255, 255, 255, 0.8);
}

.question-date {
  color: #6B5344;
  font-size: 14px;
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 8px 14px;
  background: rgba(255, 255, 255, 0.6);
  border-radius: 20px;
  width: fit-content;
}

/* Answer and Note Badges */
.field-block {
  padding: 24px 28px;
  background: #FFF;
  border-bottom: none;
  position: relative;
}

.field-block:last-child {
  border-bottom: none;
  border-radius: 0 0 16px 16px;
}

.field-block:nth-child(2) {
  background: linear-gradient(180deg, #F0FDF4 0%, #ECFDF5 100%);
}

.field-block:nth-child(3) {
  background: linear-gradient(180deg, #EFF6FF 0%, #DBEAFE 100%);
  border-radius: 0 0 16px 16px;
}

.field-tag {
  display: inline-flex;
  align-items: center;
  gap: 8px;
  padding: 10px 20px;
  border-radius: 30px;
  font-size: 14px;
  font-weight: 700;
  margin-bottom: 14px;
  text-transform: uppercase;
  letter-spacing: 0.5px;
}

.answer-tag {
  background: linear-gradient(135deg, #10B981 0%, #059669 100%);
  color: white;
  box-shadow: 0 4px 15px rgba(16, 185, 129, 0.4);
}

.note-tag {
  background: linear-gradient(135deg, #6366F1 0%, #4F46E5 100%);
  color: white;
  box-shadow: 0 4px 15px rgba(99, 102, 241, 0.4);
}

.field-text {
  color: #1F2937;
  font-size: 15px;
  line-height: 2;
  white-space: pre-wrap;
  word-break: break-word;
  padding: 20px 24px;
  background: white;
  border-radius: 16px;
  margin-top: 8px;
  border: 1px solid rgba(0, 0, 0, 0.06);
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.04);
}

/* 答案内容的特殊样式 */
.field-block:nth-child(2) .field-text {
  border-left: 4px solid #10B981;
  background: linear-gradient(90deg, white 0%, #F0FDF4 100%);
  color: #065F46;
}

/* 笔记内容的特殊样式 */
.field-block:nth-child(3) .field-text {
  border-left: 4px solid #6366F1;
  background: linear-gradient(90deg, white 0%, #EFF6FF 100%);
  color: #3730A3;
}

/* Action Buttons */
.action-buttons {
  display: flex;
  gap: 16px;
  justify-content: center;
  margin-top: 32px;
  flex-wrap: wrap;
}

.action-buttons .btn {
  padding: 12px 32px;
  border-radius: 25px;
  font-weight: 600;
  box-shadow: 0 4px 15px rgba(0, 0, 0, 0.1);
  transition: all 0.3s ease;
}

.action-buttons .btn:hover {
  transform: translateY(-2px);
  box-shadow: 0 6px 20px rgba(0, 0, 0, 0.15);
}

/* Modal */
.modal-content {
  padding: 32px;
}

.modal-content h3 {
  margin-bottom: 24px;
  color: var(--color-text-dark);
  font-size: 22px;
  text-align: center;
}

.textarea {
  resize: vertical;
  min-height: 100px;
}

.modal-actions {
  display: flex;
  gap: 12px;
  justify-content: flex-end;
  margin-top: 24px;
}

@media (max-width: 600px) {
  .action-buttons {
    flex-direction: column;
  }

  .action-buttons .btn {
    width: 100%;
  }

  .question-title {
    font-size: 20px;
  }

  .content {
    padding-left: 0;
  }
}
</style>
