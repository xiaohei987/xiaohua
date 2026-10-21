# 每日任务模块 Spec

本文档记录每日任务模块（任务生成 / 事件上报 / 艾宾浩斯聚合 / 截图打卡 / 学习时长）的当前行为，作为后续修改的对照基线。代码是唯一事实来源，本文与代码不一致时以代码为准并更新本文。

## 1. 范围与角色

| 角色 | 文件 | 职责 |
|------|------|------|
| 接口层 | `src/backend/.../controller/TaskController.java` | `/api/tasks/**` 六个端点（含截图打卡，打卡逻辑直接写在控制器） |
| 业务层 | `src/backend/.../service/impl/TaskServiceImpl.java` | 任务生成、事件消费、进度推进、金币发放、完成通知（约 1400 行核心逻辑） |
| 任务定义种子 | `src/backend/.../config/TaskDefinitionInitializer.java` | 启动时幂等同步 `task_definitions` |
| 管理端 | `src/backend/.../controller/AdminTaskTestController.java` | 刷新 / 换任务 |
| 前端页面 | `src/frontend/lib/pages/task/task_page.dart` | 任务列表页（daily / weekly / ebbinghaus 三组卡片） |
| 前端上报 | `src/frontend/lib/services/task/task_tracker.dart` | 全 App 学习事件的统一上报入口（内存队列，上限 200） |
| 学习时长 | `src/frontend/lib/services/task/study_time_clock.dart` + `main.dart` | 60 秒 tick、仅前台计时的专注时长统计 |
| 模型 | `src/frontend/lib/models/task/task.dart`、`ebbinghaus_task.dart` | Task / EbbinghausTask |

## 2. API 契约

| 端点 | 方法 | 说明 |
|------|------|------|
| `/api/tasks/today` | GET | 返回今日 `daily` / `weekly` / `ebbinghaus` 三组任务 |
| `/api/tasks/report` | POST | 学习事件上报，推进任务进度 |
| `/api/tasks/challenge/reward` | POST | 闯关完成领币（见 [challenge-spec](challenge-spec.md)） |
| `/api/tasks/practice/reward` | POST | 专项练习领币（见 [practice-spec](practice-spec.md)、[coin-spec](coin-spec.md)） |
| `/api/tasks/checkin/today?type=` | GET | 查询某类型当日打卡状态与奖励额度 |
| `/api/tasks/checkin/screenshot` | POST | multipart 截图打卡（`file` + `type`） |
| `/api/admin/tasks/refresh/{userId}` | POST | 删除并按最新 refresh epoch 重新生成该用户任务 |
| `/api/admin/tasks/swap` | POST | 替换用户某一个任务 |

## 3. 任务模型与生成规则

### 3.1 任务定义（`task_definitions`）

| task_type | 名称 | 槽位 slot | 说明 |
|-----------|------|-----------|------|
| `lesson_learning` | 今日课程 | mainline | 完成一次{subject}学习闯关 |
| `special_practice` | 今日专项 | practice | 完成一次指定专项练习 |
| `mistake_replay` | 错题回炉 | review | 完成一次错题训练 |
| `focus_session` | 专注时段 | review | 累计专注学习达到 15 分钟 |
| `weekly_exam` | 每周试炼 | —（每周） | 完成一次{subject}科目试炼 |

- 分类 `category`：1=每日、2=每周（另有期限类的取值保留）。
- 每日任务按三个槽位（mainline / practice / review）生成；主线课文科目按日期轮换。
- 生成使用「每用户内存锁 + 数据库锁」防并发重复生成。

### 3.2 艾宾浩斯聚合

`ebbinghaus` 组不是独立任务定义，而是实时聚合四学科背诵模块的到期数据（`buildEbbinghausTasks`），详情见 [recite-spec](recite-spec.md)。

### 3.3 金币

| 配置 key | 默认 | 时机 |
|----------|------|------|
| `task_daily_reward` | 2 | 每日任务全部完成 |
| `task_weekly_reward` | 10 | 每周任务完成 |
| `task_ebbinghaus_reward` | 2 | 当日某学科背诵任务清空（按 subject+date 去重） |

全部今日任务（含打卡）完成后触发 `checkAndNotifyCompletion()`，经 `task_notifications` 表去重后发企业微信通知（见 [wecom-spec](wecom-spec.md)）。

## 4. 事件上报协议

### 4.1 前端事件（TaskTracker → `POST /tasks/report`）

| eventType | 触发点 | 携带 |
|-----------|--------|------|
| `challenge_complete` | 闯关 / 复习模式测验完成 | lessonId、subjectId、accuracy 等 |
| `question_answer` | 单题作答 | 正确数等 |
| `practice_complete` | 专项练习完成（poem_recite / poem_dictation / chinese_review 等 refId） | practiceType、accuracy |
| `exam_complete` | 考试交卷 | resultId、accuracy |
| `ai_chat` | AI 老师问答 | — |
| `poem_random` | 古诗随机练习 | type、accuracy |
| `knowledge_random` | 知识点随机练习 | type、accuracy、subjectId |
| `wrong_question_training_complete` | 错题训练完成 | — |
| `study_time` | 学习时长上报 | 秒数 |

内存 pending 队列上限 200 条，任务页加载时 `flushPending()` 补发；`study_time` 由前端 60 秒 tick 累计、仅前台计时、按账号重置。

### 4.2 后端消费（TaskServiceImpl）

- 按 `task_type` 与事件类型映射推进 `user_tasks.current`；`focus_session` 由 `study_time` 事件驱动；达标后置 `status=1` 并发币（§3.3）。
- 后端另有内部事件名（`knowledge_recite`、`poem_random_recite`、`duration`、`accuracy`、`correct_count` 等）用于兼容历史与细分场景；判分阈值见各模块 spec。
- 每任务的金币发放以任务状态为准，不重复发。

## 5. 截图打卡

- 类型白名单：`duolingo`（多邻国打卡）、`beiwords`（背单词打卡）；每类型每日一次。
- 截图扩展名白名单：jpg / jpeg / png / webp / gif / bmp / heic（复用 `FileController.safeImageExtension`，防 html/svg 内联渲染 XSS）。
- 存储：`uploads/{uuid}{ext}`，URL 为 `/api/file/download/{filename}`。
- 金币 key：`checkin_duolingo_reward` / `checkin_beiwords_reward`（默认 3，未知类型回退 `checkin_screenshot_reward`），流水 refId `checkin-{type}-{date}` 保证按日去重。
- 打卡成功后异步推送企业微信：先文本「📸 {realName} 同学完成了{label}打卡」，图片 ≤2MB 时再推图片。

## 6. 前端行为

- 任务页三组卡片：每日（进度环 + 奖励角标）、每周、艾宾浩斯（按学科展示今日新学 / 复习数）；页面加载时顺带触发金币补发队列 flush。
- `main.dart` 持有全局计时器向 `StudyTimeClock` 供 tick；深后台 / 切账号时停止。
- 管理端「刷新任务」入口在设置页（admin 区块）。

## 7. 已知边界与待办

- 事件上报为尽力而为：队列丢失（App 被杀）时进度可能少记，任务进度以后端 `user_tasks` 为准，无自动对账。
- 任务生成强依赖 `task_definitions` 种子与 refresh epoch，管理端换库重播种子后需调 refresh。
- 打卡图片直接读盘推企微（≤2MB 限制），无压缩管线。
