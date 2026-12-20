# 错题本模块 Spec

本文档记录错题本模块（错题录入 / 统计、AI 相似题训练、训练判分与奖励）的当前行为，作为后续修改的对照基线。代码是唯一事实来源，本文与代码不一致时以代码为准并更新本文。

## 1. 范围与角色

| 角色 | 文件 | 职责 |
|------|------|------|
| 接口层 | `src/backend/.../controller/WrongQuestionController.java` | `/api/wrong-questions/**` 八个端点 |
| 业务层 | `src/backend/.../service/impl/WrongQuestionServiceImpl.java` | 录入 / 统计 / AI 训练会话 / 判分 |
| 前端页面 | `src/frontend/lib/pages/wrong_questions/wrong_question_{home,list,training}_page.dart` | 首页（学科计数）/ 列表 / 训练 |
| 前端上报 | 各作答页 `_reportWrongQuestions` | 错题录入来源 |

## 2. API 契约

| 端点 | 方法 | 说明 |
|------|------|------|
| `/api/wrong-questions` | POST | 录入错题（sourceType + 题面 / 答案） |
| `/api/wrong-questions/stats` | GET | 按学科统计数量 |
| `/api/wrong-questions/list` | GET | 分页列表 |
| `/api/wrong-questions/{id}` | DELETE | 删除单条 |
| `/api/wrong-questions/training` | POST | 发起 AI 训练会话（按学科取错题生成相似题） |
| `/api/wrong-questions/training/{sessionId}` | GET | 取训练题（AI 标记 `needsImage` 的题生成配图，失败降级文本） |
| `/api/wrong-questions/training/submit` | POST | 提交单题作答（AI 判分，DeepSeek） |
| `/api/wrong-questions/training/finish` | POST | 结束训练结算奖励 |

## 3. 核心业务规则

- **录入来源**：数学 / 英语视频测验（`quiz_page.dart` 作答后自动上传）、数学计算练习（`sourceType: math_calc`）、考试交卷（服务端 finish 时写入）。
- **训练判分**（submit）：填空答案先归一化——LaTeX 分数、全角字符、数值等价（如 `0.5` = `1/2`）——再交 AI 判分，AI 结果带回退（包含关系兜底）。
- **结算**（finish）：训练正确率 ≥ `wrong_training_accuracy_threshold`（默认 50）时发 `wrong_training_reward`（默认 5）金币。
- 配图生成带缓存，避免重复消耗图片接口额度。

## 4. 前端行为

- 训练页发起 `POST /training` 后轮询 `GET /training/{sessionId}`，调用超时 120 秒；等待期提示生成中。
- 训练完成上报 `TaskTracker.onWrongQuestionTrainingComplete`（驱动每日任务「错题回炉」，见 [task-spec](task-spec.md)）。
- 列表页支持分页加载与单条删除；首页按学科展示未消化数量。

## 5. 数据表

`wrong_questions`、`wrong_training_sessions`、`wrong_training_answers`。

## 6. 已知边界与待办

- 相似题由 LLM 生成，难度与原题的对齐无量化控制。
- 录入仅依赖前端主动上报（考试外），刷题页异常退出可能漏录。
- 训练奖励按会话结算，无每日上限（对比练习模块的 `practice_daily_limit`）。
