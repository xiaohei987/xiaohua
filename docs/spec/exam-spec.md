# 考试试炼模块 Spec

本文档记录考试试炼模块（固定试卷 / AI 随机组卷、作答与交卷、AI 批改、题目配图生成与缓存）的当前行为，作为后续修改的对照基线。代码是唯一事实来源，本文与代码不一致时以代码为准并更新本文。

## 1. 范围与角色

| 角色 | 文件 | 职责 |
|------|------|------|
| 接口层 | `src/backend/.../controller/ExamController.java` | `/api/exam/**` 15 个端点 |
| 固定卷业务 | `src/backend/.../service/impl/ExamServiceImpl.java` | 开考 / 交卷 / 判分 / 历史 |
| 随机组卷 | `src/backend/.../service/impl/RandomPaperService.java` | LLM 按科目生卷（约 2200 行） |
| 出题器 | `src/backend/.../service/impl/{Math,Geography,History,Politics,Biology}AiQuestionGeneratorService.java`、`AiQuestionGeneratorService.java`（语文） | 各学科题库生成（语文题库 id `ai-chinese-bank`，去重阈值 0.60） |
| 配图服务 | `src/backend/.../service/impl/{BiologyQuizImage,ExamQuestionImage,HistoryExamImage,GeographyImage,PoliticsExamImage,MathVideoImage}Service(.Impl).java` | 并行 AI 配图 + 落盘缓存 |
| 前端页面 | `src/frontend/lib/pages/exam/exam_{home,subject,paper_list,math_chapter_select,practice,result}_page.dart` | 考试全流程 |
| 前端仓库 | `src/frontend/lib/services/exam/exam_repository.dart` | API 封装（生成类调用 360 秒超时） |

## 2. API 契约

| 端点 | 方法 | 说明 |
|------|------|------|
| `/api/exam/subjects` | GET | 可考学科（带锁定态） |
| `/api/exam/papers` | GET | 试卷列表（按学科 / 年级 / 学期、paperType 过滤） |
| `/api/exam/papers/{paperId}` | GET | 试卷详情（优先读图片缓存，缺图降级文本） |
| `/api/exam/start` | POST | 固定卷开考（同时只允许一场进行中） |
| `/api/exam/submit` | POST | 逐题提交 |
| `/api/exam/finish` | POST | 交卷结算（算分、AI 批改、记错题、发币） |
| `/api/exam/ongoing` | GET | 查询进行中的考试（断点续考） |
| `/api/exam/abandon` | POST | 放弃当前考试 |
| `/api/exam/history` | GET | 历史成绩（学情分析数据源） |
| `/api/exam/results/{resultId}` | GET | 成绩单 |
| `/api/exam/results/{resultId}/answers` | GET | 逐题作答明细 |
| `/api/exam/generate` | POST | AI 随机组卷（`GeneratePaperRequest{subjectId, gradeId, semester, chapter}`） |
| `/api/exam/generate/{randomPaperId}` | GET | 取生成的卷子 |
| `/api/exam/generate/{randomPaperId}/start` | POST | 随机卷开考 |
| `/api/exam/category-stats` | GET | 按大题分类的掌握统计 |

## 3. 核心业务规则

### 3.1 试卷类型（paperType）

- `1` 固定试卷（`exam_papers` + `exam_questions`）、`2` AI 题库、`3` 网络真题（`paper_sources`，联网搜卷）。
- 随机卷存 `exam_random_papers`（sections JSON），**7 天过期**。

### 3.2 判分与结算（finish）

- 客观题自动判分；综合题按关键词覆盖率 ≥ 50% 给分。
- 主观题由 `AiGradingService`（LLM）批改，结果写 `exam_user_answers.ai_comment / is_ai_graded`。
- 错题自动写入错题本（见 [wrong-question-spec](wrong-question-spec.md)）。
- 正确率 ≥ `exam_accuracy_threshold`（默认 60）发金币（经金币中心，按次去重）。

### 3.3 AI 配图

- 各学科配图并行生成，限额：生物每卷 6 张（90 秒超时）、数学每卷 6 张且每题型 ≤2 张（几何 / 情境图走白名单策略）。
- 缓存表 `exam_question_image_cache`（30 天）与 `math_video_image_cache`，命中直接回图，未命中生成后落盘。
- 每日凌晨 3:00 起依次跑各缓存维护任务（见 §6 定时任务）。

### 3.4 进行中约束

一个用户同时只有一场「进行中」；重复 start 被拒，需先 finish 或 abandon。前端计时器到点自动 finish。

## 4. 前端行为

- 流程：学科（锁定态）→ 年级 / 学期 / 模式 →（固定卷列表 | 数学章节选择 | AI 随机生成）→ 作答页（倒计时、逐题 submit、可退出后经 `ongoing` 续考）→ 结果页（可重做）。
- AI 生卷等待 360 秒超时，等待期可进 `/game` 小游戏（同闯关）。
- 历史成绩供学情分析页消费（见 [analytics-spec](analytics-spec.md)）。

## 5. 数据表

`exam_papers`、`exam_questions`（type、category、svg_content、image_urls、parent_id）、`exam_random_papers`、`exam_user_results`、`exam_user_answers`、`paper_sources`、`exam_question_image_cache`、`math_video_image_cache`、`biology_figure_library`（管理端图形库 `/api/admin/biology-figures`）。

## 6. 定时任务

| Cron | 作用 |
|------|------|
| `0 0 3 * * ?` | 数学视频配图缓存维护 |
| `0 5 3 * * ?` | 试题配图缓存维护（30 天） |
| `0 10 3 * * ?` | 生物配图缓存维护 |
| `0 20 3 * * ?` | 历史配图缓存维护 |

## 7. 已知边界与待办

- 随机组卷强依赖外部 LLM 与图片服务可用性；图片生成失败降级为纯文本卷。
- `RandomPaperService` 体量大（约 2200 行），学科出题器各自实现，缺少统一抽象。
- 综合题关键词覆盖率判分较粗，与 AI 批改结果可能不一致（以 AI 批改为最终展示）。
