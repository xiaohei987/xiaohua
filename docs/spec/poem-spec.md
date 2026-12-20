# 古诗模块 Spec

本文档记录古诗模块（离线诗库、语音背诵、逐句默写、进度同步）的当前行为，作为后续修改的对照基线。代码是唯一事实来源，本文与代码不一致时以代码为准并更新本文。

## 1. 范围与角色

| 角色 | 文件 | 职责 |
|------|------|------|
| 离线数据 | `src/frontend/lib/data/poems/poem_data.dart` | 全部诗词（前端内置，离线可用） |
| 接口层 | `src/backend/.../controller/ProgressController.java` | `/api/progress/sync`（下行）、`/api/progress/poem`（上行） |
| 业务层 | `src/backend/.../service/impl/PoemProgressServiceImpl.java` | 古诗进度存取 |
| 前端页面 | `src/frontend/lib/pages/poem/poem_{grade_select,home,select,recite,dictation}_page.dart` | 页面流 |
| 前端进度 | `src/frontend/lib/services/poem/poem_storage.dart` | 本地进度 `poem.{type}.{poemId}` |
| 语音 | `src/frontend/lib/services/speech_service.dart` → `/api/speech/recognize` | 背诵录音识别（见 [speech-spec](speech-spec.md)） |
| 判分 | `src/frontend/lib/utils/text_matcher.dart` | 拼音 LCS（背诵）/ 字符 LCS（默写） |
| 金币 | `src/frontend/lib/services/coin_service.dart` `rewardPractice` | 领币与补发队列 |

## 2. API 契约

| 端点 | 方法 | 说明 |
|------|------|------|
| `/api/progress/poem` | POST | 上行保存某诗的背诵 / 默写准确率 |
| `/api/progress/sync` | GET | 一次性下行全部进度（课文完成、古诗、知识点），进首页时由 `ProgressSyncService` 拉取合并 |

古诗内容本体不下发接口，全量内置前端。

## 3. 核心业务规则

- **背诵**：录音 → `/api/speech/recognize` 转写 → `TextMatcher.pinyinLcsCompare` 计算拼音相似度为准确率。
- **默写**：逐句在自研键盘输入 → 字符 LCS 逐句判分。
- **金币**：完成后 `rewardPractice('poem_recite' | 'poem_dictation', accuracy)`。金币门槛走通用练习阈值 `practice_accuracy_threshold`（默认 60，见 [coin-spec](coin-spec.md)）；`poem_recite_accuracy_threshold` / `poem_dictation_accuracy_threshold`（默认 60）用于**任务进度判定**（`TaskServiceImpl.isPassing`）与前端展示，不直接作用于领币。
- **任务**：普通完成上报 `practice_complete`（refId=poem_recite/poem_dictation），随机练习上报 `poem_random`（见 [task-spec](task-spec.md)）。

## 4. 前端行为

- 页面流：年级学期选择 → 该册古诗主页（含随机练习入口）→ 选诗 → 背诵 / 默写。
- 进度先写本地（`poem.{type}.{poemId}`），再上行 `/progress/poem`；下行同步不覆盖本地更好成绩。
- 领币失败进 SharedPreferences 补发队列，任务页加载时统一 flush。
- 解锁：同类型（背诵 / 默写独立）顺序解锁，见 [challenge-spec](challenge-spec.md) §3.4。

## 5. 数据表

`poems`、`poem_progress`（服务端进度镜像）。

## 6. 已知边界与待办

- 诗库纯前端内置，新增诗词需发版；服务端 `poems` 表仅作进度关联。
- 语音走公共识别端点，无防作弊保护（对比四学科背诵模块）。
- 领币门槛（`practice_accuracy_threshold`）与展示门槛（`poem_*_accuracy_threshold`）是两个 key，调参时需同时核对，易误解。
