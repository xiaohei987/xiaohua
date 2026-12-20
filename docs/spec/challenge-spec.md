# 学习闯关模块 Spec

本文档记录学习闯关模块（视频课挑战 / 课文挑战 / AI 出题测验 / 判分与解锁）的当前行为，作为后续修改的对照基线。代码是唯一事实来源，本文与代码不一致时以代码为准并更新本文。

## 1. 范围与角色

| 角色 | 文件 | 职责 |
|------|------|------|
| 课文接口 | `src/backend/.../controller/LessonController.java` | `/api/challenge/**` 课本目录、课文、题目、AI 批改 |
| 视频接口 | `src/backend/.../controller/ChineseVideoController.java`、`EnglishVideoController.java`、`MathVideoController.java` | 三学科视频课（`/api/challenge/{subject}/**`） |
| 课文业务 | `src/backend/.../service/impl/LessonServiceImpl.java` | 目录聚合（`/textbooks/{bookId}/detail` 修复 N+1） |
| 视频出题 | `src/backend/.../service/impl/{Chinese,English,Math}VideoQuizServiceImpl.java` | LLM 按视频/字幕生成测验题 |
| 闯关金币 | `src/backend/.../service/impl/ChallengeCoinServiceImpl.java` | 闯关 / 练习的金币发放 |
| 前端列表 | `src/frontend/lib/pages/challenge/{chinese,english,math}_video_list_page.dart`、`lesson_list_page.dart` | 按章节分组、顺序解锁的列表 |
| 前端播放 | `src/frontend/lib/pages/challenge/*_video_play_page.dart`、`lesson_read_page.dart` 等 | 播放 / 阅读 + 字幕 + 断点续播 |
| 测验页 | `src/frontend/lib/pages/challenge/quiz_page.dart` | 选择/判断/填空/简答统一作答与判分 |
| 解锁 | `src/frontend/lib/services/unlock_service.dart` | 章节与学科的解锁规则 |
| 本地进度 | `src/frontend/lib/services/quiz_storage.dart` | `quiz.result.{lessonId}` 结果持久化 |

## 2. API 契约

### 2.1 课文挑战（LessonController，`/api/challenge`）

| 端点 | 方法 | 说明 |
|------|------|------|
| `/textbooks/{gradeId}/{subjectId}` | GET | 按年级 + 学科列课本 |
| `/textbooks/{bookId}/detail` | GET | 课本聚合详情（单元 + 课文一次取齐） |
| `/units/{bookId}` | GET | 课本下的单元 |
| `/lessons/unit/{unitId}`、`/lessons/book/{bookId}/unit/{unitId}` | GET | 单元下的课文 |
| `/lessons/{lessonId}` | GET | 课文详情 |
| `/questions/{lessonId}` | GET | 课文配套题库 |
| `/ai-grade` | POST | 主观题 AI 批改（`ChallengeAiGradeService`） |

### 2.2 视频挑战（三学科同构，`/api/challenge/{chinese|english|math}`）

| 端点 | 方法 | 说明 |
|------|------|------|
| `/videos` | GET | 视频列表（带 watched 标记；math 支持按 `grade` 过滤） |
| `/videos/{videoId}/subtitles` | GET | 字幕 JSON（**仅 chinese、math 提供**，英语无此端点） |
| `/videos/{videoId}/watched` | POST | 标记看完 |
| `/quiz/generate` | POST | LLM 生成测验题 |

### 2.3 数据表

`textbooks`、`units`、`lessons`、`questions`（type 1~6，options JSON，correct_answer，听写用 previous/next_line）、`user_lesson_completions`；视频侧 `chinese_videos`（subtitle_json）、`english_videos`、`math_videos`（grade）、`user_video_progress`。

## 3. 核心业务规则

### 3.1 AI 出题（quiz/generate）

- 三个 QuizService 常量一致：选择题 7 道 + 填空题 3 道（`CHOICE_COUNT=7`、`FILL_BLANK_COUNT/FILL_COUNT=3`）。
- LLM 分批生成、循环补齐：解析出的题按题型归并去重，不足指定数量则重试批次，凑满为止。
- 前端调用超时 6 分钟，等待期间可进入 `/game` 小游戏。

### 3.2 判分（quiz_page）

- 选择 / 判断：直接比对。
- 填空 / 简答：先本地匹配——文本归一化后走 `utils/text_matcher.dart`（字符 / 拼音 / 逐行 LCS），数学题走 `utils/math_answer_matcher.dart`（数值等价、Unicode 负号）；`aiGrading` 标记的题调 `POST /challenge/ai-grade` 取准确率与评语，失败回退本地匹配。
- 通过阈值：`challenge_accuracy_threshold`（默认 70%），经公共配置 `/api/config/practice-thresholds` 下发。

### 3.3 金币与进度（ChallengeCoinServiceImpl）

- `POST /tasks/challenge/reward`：accuracy ≥ `challenge_accuracy_threshold`（70）时——① 写 `user_lesson_completions`（已有记录只升不降）；② 首次通过发 `challenge_first_reward`（默认 5），以 `challenge_first` + lessonId 去重，重复通过不再发。

### 3.4 解锁（前端 UnlockService）

- 管理员全解锁；数学按年级整体解锁（该年级全部视频通过后开下一年级）；其他学科按学期课本内全部课文通过后解锁下一本；古诗与知识点按类型顺序解锁（背诵 / 默写各自独立）；调试用「视为普通用户」开关。

## 4. 前端行为

- 视频播放：字幕开关、倍速、断点续播（`video.progress.*`）；首次观看启用防拖拽进度条罩层（`video_progress_overlay.dart`），看完后解锁拖拽。
- `watched` 上报失败进本地补发队列，后续页面加载时回放。
- 测验完成写本地 `QuizStorage`、上报 `TaskTracker.onChallengeComplete`（复习模式走 `onPracticeComplete`），金币领取失败进补发队列；数学 / 英语错题同步上传错题本（见 [wrong-question-spec](wrong-question-spec.md)）。
- 课文阅读页渲染扫描课本页（`assets/textbook_pages/` + `data/textbook/page_map_*.dart` 页码映射）。

## 5. 已知边界与待办

- 英语视频无字幕端点，播放页字幕能力对英语不可用。
- AI 出题依赖外部 LLM 可用性，重试批次失败时整体报错，无降级题库。
- 闯关进度（解锁判定）完全依赖前端本地 `QuizStorage`，换设备未登录同一进度源时以服务端 `user_lesson_completions` 为准但解锁计算不读它。
