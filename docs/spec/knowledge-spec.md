# 知识点背诵模块 Spec

本文档记录知识点背诵模块（学科 / 课本 / 知识点目录、语音关键词判分、随机练习）的当前行为，作为后续修改的对照基线。代码是唯一事实来源，本文与代码不一致时以代码为准并更新本文。

> 定位说明：这是较早的关键词背诵模块（语文 / 数学 / 英语等文化课的知识点），与四学科 RecitePoint 背诵模块（[recite-spec](recite-spec.md)）相互独立；新需求优先走四学科模块。

## 1. 范围与角色

| 角色 | 文件 | 职责 |
|------|------|------|
| 接口层 | `src/backend/.../controller/KnowledgeController.java` | `/api/knowledge/**` 七个端点 |
| 业务层 | `src/backend/.../service/impl/KnowledgeServiceImpl.java`、`KnowledgeReciteServiceImpl.java` | 目录查询、判分发币 |
| 前端页面 | `src/frontend/lib/pages/knowledge/knowledge_{subject,grade,mode,select,recite,dictation}_page.dart` | 六层页面流 |
| 前端仓库 | `src/frontend/lib/services/knowledge/knowledge_repository.dart` | API 封装 |
| 前端进度 | `src/frontend/lib/services/knowledge/knowledge_progress_storage.dart` | 本地进度（SharedPreferences），经 `/progress/sync` 上下同步 |
| 数据 | `src/frontend/lib/data/{history,politics,biology,geography}/` | 离线知识点内容与题库（前端自带一份） |

## 2. API 契约

| 端点 | 方法 | 说明 |
|------|------|------|
| `/api/knowledge/subjects` | GET | 学科列表 |
| `/api/knowledge/books` | GET | 学科下的课本（`subjectId` 过滤） |
| `/api/knowledge/points` | GET | 知识点列表（分页） |
| `/api/knowledge/points/random` | GET | 随机一个未通过的知识点 |
| `/api/knowledge/points/random/passed` | GET | 随机一个已通过（accuracy ≥ 0.5）的知识点 |
| `/api/knowledge/points/{pointId}` | GET | 知识点详情（含 keywords） |
| `/api/knowledge/recite` | POST | 提交语音背诵结果判分 |

## 3. 核心业务规则

- **判分**（`KnowledgeReciteServiceImpl`）：提交语音转写文本，与知识点 `keywords`（JSON 数组）匹配，准确率 = 命中关键词占比；阈值 `recite_accuracy_threshold`（`KnowledgeReciteServiceImpl` 内默认 **80**）。
- **金币**：选中练习通过发 `recite_select_reward`（默认 5），随机练习通过发 `recite_random_reward`（默认 2）。
- **注意**：同一 key 在 `PublicConfigController`（`/api/config/practice-thresholds`）里回退默认值为 60，与判分处的 80 不一致——数据库有值时无影响，未配置时以判分处 80 生效。已知不一致点，待统一。
- 判分阈值同时被任务系统复用（`TaskServiceImpl.isPassing` 对 `knowledge_recite` / `knowledge_random_*` 事件用同一 key，默认 80）。

## 4. 前端行为

- 页面流：学科 → 年级 → 模式（背诵 / 默写 × 普通 / 随机）→ 知识点列表（顺序解锁）→ 作答页。
- 语音背诵经公共 `/api/speech/recognize`（不经过防作弊会话，与四学科模块不同）。
- 进度写本地 `knowledge.{type}.{pointId}`，并通过 `POST /progress/poem` 之外的 `/progress/sync` 体系与服务端 `knowledge_recite_records` 同步（下行合并，不覆盖本地更好成绩）。
- 完成上报 `TaskTracker.onKnowledgeRandomComplete`（随机模式）进任务系统。

## 5. 数据表

`knowledge_subjects`、`knowledge_books`、`knowledge_points`（keywords JSON）、`knowledge_recite_records`。

## 6. 已知边界与待办

- 同一阈值 key 两处默认值不一致（80 / 60），需统一或拆 key。
- 知识点内容前端离线、后端判分用 keywords，两侧内容无一致性校验。
- 不接入防作弊；语音转写由客户端直接提交文本，可被伪造（对比四学科模块的服务端管线）。
