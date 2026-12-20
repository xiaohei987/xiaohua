# 针对练习模块 Spec

本文档记录针对练习模块（练习聚合页、数学计算 AI 练习、语文专项复习）的当前行为，作为后续修改的对照基线。代码是唯一事实来源，本文与代码不一致时以代码为准并更新本文。

## 1. 范围与角色

| 角色 | 文件 | 职责 |
|------|------|------|
| 聚合页 | `src/frontend/lib/pages/practice/targeted_practice_page.dart` | 四个练习入口 |
| 计算接口 | `src/backend/.../controller/MathCalcController.java` | `/api/math-calc/**` |
| 计算业务 | `src/backend/.../service/impl/MathCalcServiceImpl.java` | 题库练习与 AI 生成 |
| 公共配置 | `src/backend/.../controller/PublicConfigController.java` | `/api/config/math-calc-grades`（年级开放开关） |
| 计算练习页 | `src/frontend/lib/pages/practice/math_calc_practice_page.dart` | 作答 + 错题上传 |
| 语文复习页 | `src/frontend/lib/pages/chinese_review/chinese_review_page.dart` | 按章节的 AI 出题复习 |

## 2. API 契约

| 端点 | 方法 | 说明 |
|------|------|------|
| `/api/math-calc/grade-semesters` | GET | 可用年级学期（7a~9b） |
| `/api/math-calc/problems/{gradeSemester}` | GET | 从 `math_calc_problems` 题库取题 |
| `/api/math-calc/generate` | POST | AI 现场生成 10 道计算题（不落库） |
| `/api/config/math-calc-grades` | GET（匿名） | 各年级默认开放开关 |

聚合页其余三个入口为页面路由，无独立接口：古诗默写 → `/poem/grade`（[poem-spec](poem-spec.md)）、知识点 → `/knowledge/subjects`（[knowledge-spec](knowledge-spec.md)）。

## 3. 核心业务规则

### 3.1 数学计算

- 每次练习 10 题：优先 AI 生成（`/generate`），题库 `/problems/{gradeSemester}` 作为内容源。
- 金币：完成后 `rewardPractice('math_calc', accuracy)`——门槛 `math_calc_accuracy_threshold`（默认 60）、每次 `practice_reward`（默认 2）、每日上限 `practice_daily_limit`（默认 10），按 `user_practice_coin_records` 以日累计（见 [coin-spec](coin-spec.md)）。
- 错题自动上传错题本，`sourceType: math_calc`（见 [wrong-question-spec](wrong-question-spec.md)）。
- 作答判分在前端走 `MathAnswerMatcher`（数值等价、Unicode 负号、分数归一化）。

### 3.2 语文专项复习

- 复用语文视频挑战的 AI 出题（`POST /challenge/chinese/quiz/generate`，按章节），进入 quiz 页时带 `isReview: true`。
- 结果按练习上报：`TaskTracker.onPracticeComplete`（refId=`chinese_review`），领币走 `rewardPractice('chinese_review', accuracy)`（通用练习阈值 `practice_accuracy_threshold`）。
- 解锁依赖闯关进度（对应章节视频已通过才可复习）。

## 4. 前端行为

- 数学计算页：作答完即时判分展示；完成页显示正确率与所得金币（含达每日上限提示）。
- 语文复习页按章节分组，标题带解锁态。
- 聚合页四宫格入口固定顺序：古诗默写 / 数学计算 / 知识点 / 语文专项复习。

## 5. 数据表

`math_calc_problems`（题库种子 `database/seed_math_calc_*.sql`）、`user_practice_coin_records`（练习金币日累计，与金币模块共用）。

## 6. 已知边界与待办

- AI 生成计算题不持久化，同题重复率无去重（对比考试组卷的 0.60 指纹去重）。
- `/problems` 题库与 `/generate` 生成题并存，前端取用策略以页面代码为准，无服务端编排。
