# 四学科背诵模块 Spec

本文档记录历史 / 地理 / 政治 / 生物四学科背诵模块（背诵点 RecitePoint、背诵进度 ReciteRecord、排期算法 ReciteSchedule、保护判分）的当前行为，作为后续修改的对照基线。代码是唯一事实来源，本文与代码不一致时以代码为准并更新本文。术语遵循 [GLOSSARY](../../GLOSSARY.md)。

## 1. 范围与角色

四学科结构完全一致、仅分表存储，由同一套代码参数化驱动：

| 角色 | 文件 | 职责 |
|------|------|------|
| 接口层 | `src/backend/.../controller/{History,Geography,Politics,Biology}ReciteController.java` | `/api/{subject}-recite/**` 五个端点，仅 `ReciteSubject` 枚举取值不同 |
| 学科枚举 | `src/backend/.../common/ReciteSubject.java` | id → 中文名 + 动态表名（学科身份唯一事实来源之一） |
| 业务层 | `src/backend/.../service/impl/SubjectReciteServiceImpl.java` | today / complete / progress / points / settings 全部逻辑 |
| 动态表访问 | `src/backend/.../mapper/ReciteStoreMapper.java` | 按 `ReciteSubject` 注入 `{subject}_recite_points` / `{subject}_recite_records` 表名（枚举来源，无用户输入） |
| 排期算法 | `src/backend/.../service/ReciteSchedule.java` | 艾宾浩斯阶梯的纯静态算法 |
| 保护判分 | `src/backend/.../service/ProtectedReciteCompletionService.java`、`ProtectedReciteGrader.java` | 校验监考会话后服务端判分（见 [anti-cheat-spec](anti-cheat-spec.md)） |
| 前端页面 | `src/frontend/lib/pages/recite/recite_home_page.dart`、`recite_list_page.dart`、`recite_task_page.dart` | 按 `subjectId` 参数化的共用页面（路由在 `main.dart` 由 `_reciteSubjectRoutesConfig` 程序化生成） |
| 前端模型 | `src/frontend/lib/models/recite/recite_point.dart` | RecitePoint（`{答案}` 挖空解析、`isTable` 表格题） |

## 2. API 契约（每学科相同，以 history 为例）

| 端点 | 方法 | 说明 |
|------|------|------|
| `/api/history-recite/today` | GET | 今日待办：到期复习 + 当日新学（受每日新学额度限制） |
| `/api/history-recite/complete` | POST | 提交一次 ReciteTask 五步结果（保护路径） |
| `/api/history-recite/progress` | GET | 学科进度统计 |
| `/api/history-recite/points` | GET | 背诵点分页列表 |
| `/api/history-recite/settings` | GET | 阈值与额度配置展示 |

`complete` 请求体（`ProtectedReciteCompletionRequest`）：`fillAnswers: List<String>`、`speechResultId: String`、`dictationAnswers: List<String>`。服务端要求存在属于当前用户、学科与背诵点均匹配且未过期的防作弊会话，否则拒绝判分；语音转写文本取自该会话的 `anti_cheat_speech_results`。

## 3. 核心业务规则

### 3.1 背诵点（RecitePoint）

- `content` 中以 `{答案}` 占位符标注挖空；`isTable=1` 为表格题（单元格 `|` 分隔、行换行分隔）。
- 种子数据：`src/backend/src/main/resources/db/seed/*_recite_points_seed.sql`，由 `DatabaseUpgradeRunner` 启动装载。

### 3.2 判分（ProtectedReciteGrader，服务端权威）

| 步骤 | 算法 | 阈值 key | 默认 |
|------|------|----------|------|
| 填空 | 逐空精确匹配 | `knowledge_recite_fill_threshold` | 100 |
| 背诵（语音） | 拼音序列 LCS 相似度（pinyin4j） | `knowledge_recite_recite_threshold` | 70 |
| 默写 | 逐行比对 | `knowledge_recite_dictation_threshold` | 100 |

三步均达阈值才算通过。阈值与每日新学额度 `knowledge_recite_daily_new`（默认 1）四科共用，存于 `coin_settings`。

### 3.3 排期（ReciteSchedule）

- 默认阶梯 `INTERVALS = {3, 8, 20}` 天；`MAX_ROUNDS = 12`。
- 可配置：`knowledge_recite_rounds`（轮数）+ `knowledge_recite_interval_1..N`（各轮天数）；rounds 越界（<1 或 >12）整体回退默认阶梯，单轮缺失或 <1 回退该轮默认值。
- stage 语义：0=学了未掌握（留在「今日新学」反复出现）；1..N=复习中；>N=毕业。通过一次进下一 stage，`dueDate = 今天 + 该轮间隔`。
- 同日重复提交不推进 stage、不重复发奖。
- 阶梯缩短后，stage 已超轮数的在途记录不再进入复习池，按已毕业计（不改库，轮数调回即恢复）。

### 3.4 金币

当日某学科 `today` 列表清空时发 `task_ebbinghaus_reward`（默认 2），按 subject+date 去重；该数据同时聚合进每日任务的「艾宾浩斯复习」组（见 [task-spec](task-spec.md)）。

## 4. 前端行为

- ReciteTask 五步流程：学习 → 填空 → 背诵（语音经防作弊会话管线）→ 默写 → 结果；进度与结果页支持漏写 / 多写回顾（`widgets/recite_error_review.dart`）。
- 背诵任务进行中启用防作弊（切屏 / 多窗检测、语音识别走会话端点，见 [anti-cheat-spec](anti-cheat-spec.md)）。
- 原始资料图库 `recite_reference_gallery_page.dart` 从后端静态目录读取。

## 5. 已知边界与待办

- 四科共用一套阈值配置，无法按学科差异化。
- 判分严格依赖防作弊会话可用：会话过期 / 丢失时 complete 直接失败，需重新开始任务。
- `ReciteStoreMapper` 为全项目唯一动态表名 SQL，表名仅来自枚举，新增学科需同步枚举 + 建表 + 种子。
