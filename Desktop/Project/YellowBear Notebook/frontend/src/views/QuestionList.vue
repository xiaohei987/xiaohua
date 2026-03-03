<template>
  <div class="question-list">
    <div class="page-header">
      <div class="header-left">
        <div class="header-content">
          <h2>
            <span class="icon">📝</span>
            我的问题
          </h2>
          <p class="total-count">
            <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M14.5 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V7.5L14.5 2z"/><polyline points="14 2 14 8 20 8"/></svg>
            共 {{ filteredQuestions.length }} 条问题
          </p>
        </div>
        <div class="search-filter-row">
          <div class="search-box">
            <svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg>
            <input
              v-model="searchQuery"
              type="text"
              placeholder="搜索问题、答案、笔记..."
              class="search-input"
              @keyup.enter="doSearch"
            />
            <button v-if="searchQuery" class="search-clear" @click="clearSearch">
              <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/></svg>
            </button>
            <button class="btn-search" @click="doSearch">
              搜索
            </button>
          </div>
          <div class="filter-box">
            <button class="btn-filter" @click="showFilterPanel = !showFilterPanel">
              <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polygon points="22 3 2 3 10 12.46 10 19 14 21 14 12.46 22 3"/></svg>
              筛选
              <span v-if="filterCount > 0" class="filter-badge">{{ filterCount }}</span>
            </button>
            <!-- 筛选面板 -->
            <div v-if="showFilterPanel" class="filter-panel">
              <div class="filter-panel-header">
                <span>筛选条件</span>
                <button class="filter-close" @click="showFilterPanel = false">
                  <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/></svg>
                </button>
              </div>
              <div class="filter-section">
                <label class="filter-label">学科</label>
                <select v-model="filters.subject" class="filter-input">
                  <option value="">全部学科</option>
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
              <div class="filter-section">
                <label class="filter-label">我的问题</label>
                <input
                  v-model="filters.title"
                  type="text"
                  placeholder="输入问题标题关键词"
                  class="filter-input"
                />
              </div>
              <div class="filter-section">
                <label class="filter-label">正确答案</label>
                <input
                  v-model="filters.answer"
                  type="text"
                  placeholder="输入答案关键词"
                  class="filter-input"
                />
              </div>
              <div class="filter-section">
                <label class="filter-label">我的笔记</label>
                <input
                  v-model="filters.note"
                  type="text"
                  placeholder="输入笔记关键词"
                  class="filter-input"
                />
              </div>
              <div class="filter-section">
                <label class="filter-label">状态</label>
                <div class="filter-checkbox-group">
                  <label class="filter-checkbox">
                    <input type="checkbox" value="answered" v-model="filters.status" />
                    <span class="checkbox-label">已解答</span>
                  </label>
                  <label class="filter-checkbox">
                    <input type="checkbox" value="pending" v-model="filters.status" />
                    <span class="checkbox-label">待解答</span>
                  </label>
                </div>
              </div>
              <div class="filter-section">
                <label class="filter-label">时间</label>
                <div class="filter-date-range">
                  <input
                    v-model="filters.dateStart"
                    type="date"
                    class="filter-date"
                  />
                  <span class="date-separator">至</span>
                  <input
                    v-model="filters.dateEnd"
                    type="date"
                    class="filter-date"
                  />
                </div>
              </div>
              <div class="filter-panel-footer">
                <button class="btn-clear-filters" @click="clearFilters">清空筛选</button>
                <button class="btn-apply-filters" @click="applyFilters">应用筛选</button>
              </div>
            </div>
          </div>
        </div>
      </div>
      <router-link to="/add" class="btn btn-add">
        <svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><line x1="12" y1="8" x2="12" y2="16"/><line x1="8" y1="12" x2="16" y2="12"/></svg>
        添加问题
      </router-link>
    </div>

    <div v-if="todayStatus.added" class="message message-success">
      <svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"/><polyline points="22 4 12 14.01 9 11.01"/></svg>
      <div>
        <strong>今日已完成 ({{ todayStatus.count || 0 }} 条)</strong>
        <p class="hint">今日已添加问题，记得继续加油哦！</p>
      </div>
    </div>

    <div v-if="loading" class="loading-container">
      <div class="loading-spinner"></div>
      <p>加载中...</p>
    </div>

    <div v-else-if="questions.length === 0" class="empty-state">
      <div class="empty-illustration">
        <svg viewBox="0 0 200 160" fill="none" xmlns="http://www.w3.org/2000/svg">
          <rect x="30" y="40" width="140" height="100" rx="12" fill="#F5F7FA"/>
          <rect x="45" y="60" width="110" height="8" rx="4" fill="#E2E8F0"/>
          <rect x="45" y="80" width="80" height="6" rx="3" fill="#E2E8F0"/>
          <rect x="45" y="96" width="60" height="6" rx="3" fill="#E2E8F0"/>
          <circle cx="100" cy="25" r="18" fill="#3B82F6" opacity="0.15"/>
          <path d="M95 20L100 28L108 18" stroke="#3B82F6" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"/>
        </svg>
      </div>
      <h3>还没有问题记录</h3>
      <p>点击下方按钮添加你的第一个问题吧</p>
      <router-link to="/add" class="btn mt-20">
        <svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><line x1="12" y1="8" x2="12" y2="16"/><line x1="8" y1="12" x2="16" y2="12"/></svg>
        添加第一个问题
      </router-link>
    </div>

    <div v-else class="questions-container">
      <div class="table-wrapper">
        <table class="questions-table">
          <thead>
            <tr>
              <th class="col-num">序号</th>
              <th class="col-subject">学科</th>
              <th class="col-title">我的问题</th>
              <th class="col-answer">正确答案</th>
              <th class="col-note">我的笔记</th>
              <th class="col-status">状态</th>
              <th class="col-date">创建时间</th>
            </tr>
          </thead>
          <tbody>
            <tr
              v-for="(q, index) in filteredQuestions"
              :key="q.id"
              @click="viewDetail(q.id)"
            >
              <td class="col-num"><span class="num-badge">{{ index + 1 }}</span></td>
              <td class="col-subject">
                <span v-if="q.subject" class="subject-tag">{{ q.subject }}</span>
                <span v-else class="subject-none">-</span>
              </td>
              <td class="col-title">{{ q.title }}</td>
              <td class="col-answer">{{ q.answer || '-' }}</td>
              <td class="col-note">{{ q.note || '-' }}</td>
              <td class="col-status">
                <span v-if="q.answer" class="tag tag-answer">已解答</span>
                <span v-else class="tag tag-pending">待解答</span>
              </td>
              <td class="col-date">{{ formatDate(q.created_at) }}</td>
            </tr>
          </tbody>
        </table>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue';
import { useRouter } from 'vue-router';
import { questionAPI } from '../api';

const router = useRouter();

const questions = ref([]);
const total = ref(0);
const loading = ref(true);
const todayStatus = ref({ added: false, question: null });
const searchQuery = ref('');
const searchTriggered = ref(false);
const statusFilter = ref('all');

// 筛选面板
const showFilterPanel = ref(false);
const filters = ref({
  subject: '',
  title: '',
  answer: '',
  note: '',
  status: [],
  dateStart: '',
  dateEnd: ''
});

// 已应用的筛选条件
const appliedFilters = ref({
  subject: '',
  title: '',
  answer: '',
  note: '',
  status: [],
  dateStart: '',
  dateEnd: ''
});

// 计算筛选数量
const filterCount = computed(() => {
  let count = 0;
  if (appliedFilters.value.subject) count++;
  if (appliedFilters.value.title) count++;
  if (appliedFilters.value.answer) count++;
  if (appliedFilters.value.note) count++;
  if (appliedFilters.value.status.length > 0) count++;
  if (appliedFilters.value.dateStart || appliedFilters.value.dateEnd) count++;
  return count;
});

const filteredQuestions = computed(() => {
  let result = questions.value;

  // 应用已保存的筛选条件
  const f = appliedFilters.value;

  // 学科筛选
  if (f.subject) {
    result = result.filter(q => q.subject === f.subject);
  }

  // 标题筛选
  if (f.title.trim()) {
    const query = f.title.toLowerCase().trim();
    result = result.filter(q => (q.title || '').toLowerCase().includes(query));
  }

  // 答案筛选
  if (f.answer.trim()) {
    const query = f.answer.toLowerCase().trim();
    result = result.filter(q => (q.answer || '').toLowerCase().includes(query));
  }

  // 笔记筛选
  if (f.note.trim()) {
    const query = f.note.toLowerCase().trim();
    result = result.filter(q => (q.note || '').toLowerCase().includes(query));
  }

  // 状态筛选（多选）
  if (f.status.length > 0) {
    result = result.filter(q => {
      const hasAnswer = !!q.answer;
      const isAnswered = f.status.includes('answered');
      const isPending = f.status.includes('pending');
      if (isAnswered && isPending) return true;
      if (isAnswered) return hasAnswer;
      if (isPending) return !hasAnswer;
      return true;
    });
  }

  // 时间筛选
  if (f.dateStart) {
    const startDate = new Date(f.dateStart);
    startDate.setHours(0, 0, 0, 0);
    result = result.filter(q => {
      if (!q.created_at) return false;
      return new Date(q.created_at) >= startDate;
    });
  }
  if (f.dateEnd) {
    const endDate = new Date(f.dateEnd);
    endDate.setHours(23, 59, 59, 999);
    result = result.filter(q => {
      if (!q.created_at) return false;
      return new Date(q.created_at) <= endDate;
    });
  }

  // 搜索筛选（只有点击搜索按钮后才生效）
  if (searchTriggered.value && searchQuery.value.trim()) {
    const query = searchQuery.value.toLowerCase().trim();
    result = result.filter(q => {
      const title = q.title || '';
      const answer = q.answer || '';
      const note = q.note || '';
      return title.toLowerCase().includes(query) ||
             answer.toLowerCase().includes(query) ||
             note.toLowerCase().includes(query);
    });
  }

  return result;
});

const doSearch = () => {
  searchTriggered.value = true;
};

const clearSearch = () => {
  searchQuery.value = '';
  searchTriggered.value = false;
};

const clearFilters = () => {
  filters.value = {
    subject: '',
    title: '',
    answer: '',
    note: '',
    status: [],
    dateStart: '',
    dateEnd: ''
  };
  appliedFilters.value = {
    subject: '',
    title: '',
    answer: '',
    note: '',
    status: [],
    dateStart: '',
    dateEnd: ''
  };
};

const applyFilters = () => {
  appliedFilters.value = JSON.parse(JSON.stringify(filters.value));
  showFilterPanel.value = false;
};

const fetchQuestions = async () => {
  try {
    const res = await questionAPI.list({ page: 1, limit: 100 });
    if (res.success) {
      questions.value = res.data.questions;
      total.value = res.data.pagination.total;
    }
  } catch (error) {
    console.error('获取问题列表失败:', error);
  } finally {
    loading.value = false;
  }
};

const fetchTodayStatus = async () => {
  try {
    const res = await questionAPI.todayStatus();
    if (res.success) {
      todayStatus.value = res.data;
    }
  } catch (error) {
    console.error('获取今日状态失败:', error);
  }
};

const viewDetail = (id) => {
  router.push(`/question/${id}`);
};

const formatDate = (date) => {
  if (!date) return '';
  return new Date(date).toLocaleDateString('zh-CN', {
    year: 'numeric',
    month: 'long',
    day: 'numeric'
  });
};

onMounted(() => {
  fetchQuestions();
  fetchTodayStatus();
});
</script>

<style scoped>
.question-list {
  padding-bottom: 40px;
}

.page-header {
  display: flex;
  justify-content: space-between;
  align-items: flex-start;
  margin-bottom: 24px;
  flex-wrap: wrap;
  gap: 16px;
}

.header-content h2 {
  font-size: 26px;
  color: var(--color-text-dark);
  display: flex;
  align-items: center;
  gap: 10px;
}

.header-content h2 .icon {
  font-size: 28px;
}

.total-count {
  color: var(--color-text-light);
  font-size: 14px;
  margin-top: 6px;
  display: flex;
  align-items: center;
  gap: 6px;
}

.btn-add {
  display: flex;
  align-items: center;
  gap: 8px;
}

.header-left {
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.search-filter-row {
  display: flex;
  align-items: center;
  gap: 12px;
  flex-wrap: wrap;
}

.search-box {
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 8px 16px;
  background: #FFFFFF;
  border: 1px solid rgba(255, 217, 61, 0.5);
  border-radius: 10px;
  box-shadow: 0 2px 8px rgba(255, 217, 61, 0.15);
  transition: all 0.2s ease;
}

.search-box:focus-within {
  border-color: var(--color-primary);
  box-shadow: 0 2px 12px rgba(255, 217, 61, 0.3);
}

.search-box svg {
  color: var(--color-text-light);
  flex-shrink: 0;
}

.search-input {
  border: none;
  outline: none;
  font-size: 14px;
  color: var(--color-text-dark);
  background: transparent;
  width: 200px;
}

.search-input::placeholder {
  color: var(--color-text-light);
}

.search-clear {
  display: flex;
  align-items: center;
  justify-content: center;
  width: 20px;
  height: 20px;
  border: none;
  background: var(--color-bg-gray);
  border-radius: 50%;
  cursor: pointer;
  color: var(--color-text-light);
  transition: all 0.2s ease;
}

.search-clear:hover {
  background: var(--color-primary);
  color: #4A3728;
}

.btn-search {
  padding: 6px 16px;
  background: linear-gradient(135deg, var(--color-primary) 0%, var(--color-primary-dark) 100%);
  border: none;
  border-radius: 8px;
  font-size: 14px;
  font-weight: 600;
  color: #4A3728;
  cursor: pointer;
  transition: all 0.2s ease;
}

.btn-search:hover {
  transform: translateY(-1px);
  box-shadow: 0 4px 12px rgba(255, 217, 61, 0.4);
}

.filter-box {
  display: flex;
  align-items: center;
  position: relative;
}

.status-select {
  padding: 8px 32px 8px 12px;
  background: #FFFFFF;
  border: 1px solid rgba(255, 217, 61, 0.5);
  border-radius: 10px;
  font-size: 14px;
  color: var(--color-text-dark);
  cursor: pointer;
  appearance: none;
  background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='12' height='12' viewBox='0 0 24 24' fill='none' stroke='%234A3728' stroke-width='2'%3E%3Cpolyline points='6 9 12 15 18 9'%3E%3C/polyline%3E%3C/svg%3E");
  background-repeat: no-repeat;
  background-position: right 10px center;
  box-shadow: 0 2px 8px rgba(255, 217, 61, 0.15);
  transition: all 0.2s ease;
}

.status-select:focus {
  outline: none;
  border-color: var(--color-primary);
  box-shadow: 0 2px 12px rgba(255, 217, 61, 0.3);
}

.status-select:hover {
  border-color: var(--color-primary);
}

.btn-filter {
  display: flex;
  align-items: center;
  gap: 6px;
  padding: 8px 16px;
  background: #FFFFFF;
  border: 1px solid rgba(255, 217, 61, 0.5);
  border-radius: 10px;
  font-size: 14px;
  color: var(--color-text-dark);
  cursor: pointer;
  box-shadow: 0 2px 8px rgba(255, 217, 61, 0.15);
  transition: all 0.2s ease;
  position: relative;
}

.btn-filter:hover {
  border-color: var(--color-primary);
  box-shadow: 0 2px 12px rgba(255, 217, 61, 0.3);
}

.filter-badge {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  min-width: 18px;
  height: 18px;
  padding: 0 5px;
  background: var(--color-primary);
  border-radius: 9px;
  font-size: 11px;
  font-weight: 700;
  color: #4A3728;
}

.filter-panel {
  position: absolute;
  top: 100%;
  right: 0;
  width: 320px;
  background: #FFFFFF;
  border: 1px solid rgba(255, 217, 61, 0.3);
  border-radius: 12px;
  box-shadow: 0 8px 24px rgba(255, 217, 61, 0.25);
  z-index: 100;
  margin-top: 8px;
  overflow: hidden;
}

.filter-panel-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 14px 16px;
  background: linear-gradient(135deg, #FFF8E7 0%, #FFF5D6 100%);
  border-bottom: 1px solid rgba(255, 217, 61, 0.3);
  font-weight: 600;
  color: #4A3728;
}

.filter-close {
  display: flex;
  align-items: center;
  justify-content: center;
  width: 24px;
  height: 24px;
  border: none;
  background: transparent;
  border-radius: 6px;
  cursor: pointer;
  color: #4A3728;
  transition: all 0.2s ease;
}

.filter-close:hover {
  background: rgba(255, 217, 61, 0.5);
}

.filter-section {
  padding: 12px 16px;
  border-bottom: 1px solid #F5F0E6;
}

.filter-section:last-of-type {
  border-bottom: none;
}

.filter-label {
  display: block;
  font-size: 13px;
  font-weight: 600;
  color: #4A3728;
  margin-bottom: 8px;
}

.filter-input {
  width: 100%;
  padding: 8px 12px;
  border: 1px solid #E2E8F0;
  border-radius: 8px;
  font-size: 14px;
  color: var(--color-text-dark);
  transition: all 0.2s ease;
  box-sizing: border-box;
}

.filter-input:focus {
  outline: none;
  border-color: var(--color-primary);
  box-shadow: 0 0 0 3px rgba(255, 217, 61, 0.2);
}

.filter-checkbox-group {
  display: flex;
  gap: 16px;
}

.filter-checkbox {
  display: flex;
  align-items: center;
  gap: 6px;
  cursor: pointer;
}

.filter-checkbox input[type="checkbox"] {
  width: 16px;
  height: 16px;
  accent-color: var(--color-primary);
  cursor: pointer;
}

.checkbox-label {
  font-size: 14px;
  color: var(--color-text-dark);
}

.filter-date-range {
  display: flex;
  align-items: center;
  gap: 8px;
}

.filter-date {
  flex: 1;
  padding: 8px 12px;
  border: 1px solid #E2E8F0;
  border-radius: 8px;
  font-size: 14px;
  color: var(--color-text-dark);
  transition: all 0.2s ease;
}

.filter-date:focus {
  outline: none;
  border-color: var(--color-primary);
  box-shadow: 0 0 0 3px rgba(255, 217, 61, 0.2);
}

.date-separator {
  color: var(--color-text-light);
  font-size: 14px;
}

.filter-panel-footer {
  display: flex;
  gap: 12px;
  padding: 14px 16px;
  background: #FAFAFA;
  border-top: 1px solid #F5F0E6;
}

.btn-clear-filters {
  flex: 1;
  padding: 8px 16px;
  background: #FFFFFF;
  border: 1px solid #E2E8F0;
  border-radius: 8px;
  font-size: 14px;
  color: var(--color-text-dark);
  cursor: pointer;
  transition: all 0.2s ease;
}

.btn-clear-filters:hover {
  border-color: var(--color-text-light);
  background: #F5F7FA;
}

.btn-apply-filters {
  flex: 1;
  padding: 8px 16px;
  background: linear-gradient(135deg, var(--color-primary) 0%, var(--color-primary-dark) 100%);
  border: none;
  border-radius: 8px;
  font-size: 14px;
  font-weight: 600;
  color: #4A3728;
  cursor: pointer;
  transition: all 0.2s ease;
}

.btn-apply-filters:hover {
  transform: translateY(-1px);
  box-shadow: 0 4px 12px rgba(255, 217, 61, 0.4);
}

.message-info {
  display: flex;
  align-items: flex-start;
  gap: 12px;
}

.message-info .hint {
  font-size: 14px;
  margin-top: 4px;
  opacity: 0.9;
}

.loading-container {
  text-align: center;
  padding: 60px 20px;
  color: var(--color-text-light);
}

.loading-container .loading-spinner {
  margin: 0 auto 16px;
}

.empty-state {
  text-align: center;
  padding: 60px 20px;
  background: var(--color-bg-white);
  border-radius: var(--radius-xl);
  box-shadow: var(--shadow-sm);
}

.empty-illustration {
  width: 200px;
  height: 160px;
  margin: 0 auto 24px;
}

.empty-illustration svg {
  width: 100%;
  height: 100%;
}

.empty-state h3 {
  font-size: 20px;
  color: var(--color-text-dark);
  margin-bottom: 8px;
  font-weight: 600;
}

.empty-state p {
  color: var(--color-text-light);
  font-size: 14px;
}

/* Questions Container */
.questions-container {
  max-height: calc(100vh - 240px);
  overflow: auto;
}

/* Table Wrapper */
.table-wrapper {
  background: #FFFFFF;
  border-radius: 16px;
  overflow-x: auto;
  box-shadow: 0 2px 8px rgba(255, 217, 61, 0.15);
  border: 1px solid rgba(255, 217, 61, 0.3);
}

/* Modern Table */
.questions-table {
  width: 100%;
  table-layout: fixed;
  border-collapse: collapse;
  font-size: 14px;
}

/* Table Header */
.questions-table thead {
  background: linear-gradient(135deg, #FFF8E7 0%, #FFF5D6 100%);
}

.questions-table th {
  padding: 14px 16px;
  text-align: left;
  font-weight: 600;
  color: #4A3728;
  font-size: 13px;
  white-space: nowrap;
  border-bottom: 2px solid var(--color-primary);
}

/* Table Body */
.questions-table tbody tr {
  cursor: pointer;
  transition: all 0.2s ease;
  border-bottom: 1px solid #F5F0E6;
}

.questions-table tbody tr:hover {
  background: linear-gradient(135deg, #FFF8E7 0%, #FFF5D6 100%);
}

.questions-table tbody tr:hover td:first-child {
  border-left: 3px solid var(--color-primary);
}

.questions-table tbody tr td:first-child {
  border-left: 3px solid transparent;
  transition: border-left 0.2s ease;
}

.questions-table td {
  padding: 14px 16px;
  color: #4A3728;
  vertical-align: middle;
}

/* Number badge - yellow theme */
.col-num .num-badge {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 32px;
  height: 32px;
  background: linear-gradient(135deg, var(--color-primary) 0%, var(--color-primary-dark) 100%);
  border-radius: 8px;
  font-weight: 700;
  font-size: 13px;
  color: #4A3728;
}

/* Column widths */
.col-num {
  width: 70px;
  text-align: center;
}

.col-subject {
  width: 80px;
  min-width: 80px;
  text-align: center;
}

.subject-tag {
  display: inline-block;
  padding: 4px 10px;
  background: linear-gradient(135deg, #E3F2FD 0%, #BBDEFB 100%);
  color: #1565C0;
  border-radius: 12px;
  font-size: 12px;
  font-weight: 600;
}

.subject-none {
  color: var(--color-text-light);
}

.col-title {
  min-width: 200px;
  max-width: 250px;
  font-weight: 500;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.col-answer {
  min-width: 120px;
  max-width: 180px;
  color: #6B5344;
  font-size: 13px;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.col-note {
  min-width: 120px;
  max-width: 180px;
  color: #9C8677;
  font-size: 13px;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.col-status {
  width: 100px;
  min-width: 100px;
  text-align: center;
}

.col-date {
  width: 120px;
  min-width: 120px;
  text-align: right;
  color: #9C8677;
  font-size: 13px;
  white-space: nowrap;
}

/* Tags - yellow/orange theme */
.tag {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  gap: 4px;
  padding: 5px 12px;
  border-radius: 20px;
  font-size: 12px;
  font-weight: 600;
}

.tag-answer {
  background: linear-gradient(135deg, #C8E6C9 0%, #A5D6A7 100%);
  color: #2E7D32;
}

.tag-pending {
  background: linear-gradient(135deg, var(--color-primary) 0%, var(--color-primary-dark) 100%);
  color: #4A3728;
}

@media (max-width: 600px) {
  .page-header {
    flex-direction: column;
  }

  .header-left {
    width: 100%;
  }

  .search-filter-row {
    width: 100%;
    position: relative;
  }

  .search-box {
    flex: 1;
    min-width: 200px;
  }

  .search-input {
    width: 100%;
  }

  .filter-box {
    width: 100%;
  }

  .btn-filter {
    width: 100%;
    justify-content: center;
  }

  .filter-panel {
    position: fixed;
    top: auto;
    bottom: 0;
    left: 0;
    right: 0;
    width: 100%;
    border-radius: 16px 16px 0 0;
    max-height: 80vh;
    overflow-y: auto;
  }

  .status-select {
    width: 100%;
  }

  .btn-add {
    width: 100%;
    justify-content: center;
  }

  .table-wrapper {
    overflow-x: auto;
  }

  .questions-table {
    min-width: 600px;
  }
}
</style>
