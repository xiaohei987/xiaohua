# 金币模块 Spec

本文档记录金币模块（中心金币服务、流水、设置项、双倍效果、前端补发）的当前行为，作为后续修改的对照基线。代码是唯一事实来源，本文与代码不一致时以代码为准并更新本文。

## 1. 范围与角色

| 角色 | 文件 | 职责 |
|------|------|------|
| 用户接口 | `src/backend/.../controller/CoinController.java` | `/api/coins/balance`、`/api/coins/transactions` |
| 管理接口 | `src/backend/.../controller/AdminCoinController.java` | `/api/admin/coin-settings`（GET/POST 全量设置）、`/users`（余额查询）、`/user-coins`（管理员设置 / 增减币） |
| 中心服务 | `src/backend/.../service/impl/CoinServiceImpl.java` | `addCoins` / `deductCoins` / `hasReward`，全项目金币变动唯一入口 |
| 前端服务 | `src/frontend/lib/services/coin_service.dart` | 余额 / 流水 / 领币 + 补发队列 |
| 前端展示 | `src/frontend/lib/widgets/coin_display.dart`、各完成页 | 金币角标 |

## 2. API 契约

| 端点 | 方法 | 说明 |
|------|------|------|
| `/api/coins/balance` | GET | 当前余额（首页拉取） |
| `/api/coins/transactions` | GET | 金币流水（分页） |
| `/api/admin/coin-settings` | GET/POST | 读取 / 保存全部奖励与阈值 key |
| `/api/admin/coin-settings/users` | GET | 用户余额列表 |
| `/api/admin/coin-settings/user-coins` | POST | 管理员直接设置 / 增减某用户金币 |

## 3. 核心业务规则

### 3.1 中心服务（所有模块经此变更金币）

- `addCoins`：`users.coins` 原子自增（`incrementCoins`）+ 写 `coin_transactions`（含变动后余额快照）；金额 ≤0 拒绝。
- `deductCoins`：余额不足拒绝；同样落流水。
- `hasReward(userId, sourceType, sourceId)`：按来源去重（如 `challenge_first` + lessonId），防重复发奖。

### 3.2 双倍金币卡

- 生效条件：`user_active_effects` 中存在 `double_coins` 效果且未过期；**每次**奖励性加币都翻倍（非一次性），描述追加「（双倍金币卡加成）」。
- 不翻倍来源白名单 `NON_REWARD_SOURCES`：`store_purchase`、`admin_add`、`admin_set`、`bank_deposit`、`bank_interest`、`bank_withdraw`、`withdraw_refund`。
- 已过期的效果在下次触碰时惰性清理。

### 3.3 主要设置 key（`coin_settings`，管理端可改）

| key | 默认 | 用途 |
|-----|------|------|
| `challenge_first_reward` | 5 | 课文/视频闯关首过 |
| `practice_reward` / `practice_accuracy_threshold` / `practice_daily_limit` | 2 / 60 / 10 | 通用练习（诗、语文复习等）每次 / 门槛 / 每日上限 |
| `math_calc_accuracy_threshold` | 60 | 数学计算练习门槛 |
| `exam_accuracy_threshold` | 60 | 考试奖励门槛 |
| `recite_select_reward` / `recite_random_reward` / `recite_accuracy_threshold` | 5 / 2 / 80 | 知识点背诵 |
| `task_daily_reward` / `task_weekly_reward` / `task_ebbinghaus_reward` | 2 / 10 / 2 | 任务系统 |
| `wrong_training_accuracy_threshold` / `wrong_training_reward` | 50 / 5 | 错题训练 |
| `checkin_duolingo_reward` / `checkin_beiwords_reward` | 3 / 3 | 截图打卡 |

各业务模块的领取规则见各自 spec；练习类每日上限经 `user_practice_coin_records` 以 practiceType + 日期累计。

### 3.4 公共配置下发

`/api/config/practice-thresholds`（匿名）向前端暴露各准确率阈值与句子展示秒数；注意其中 `recite_accuracy_threshold` 的回退默认值为 60，与判分处（`KnowledgeReciteServiceImpl` 的 80）不一致，见 [knowledge-spec](knowledge-spec.md)。

## 4. 前端行为

- 领币调用（`/tasks/challenge/reward`、`/tasks/practice/reward`）失败时把参数写入 SharedPreferences 补发队列，任务页 / 首页加载时统一 flush；flush 结果幂等（服务端按来源去重）。
- 首页头像旁展示余额；各完成页展示本次所得。

## 5. 数据表

`users.coins`（余额，原子更新）、`coin_transactions`（全量流水）、`coin_settings`（key-value 设置）、`user_practice_coin_records`（练习日累计）、`user_active_effects`（限时效果，与商店共用）。

## 6. 已知边界与待办

- `addCoins` 中「自增 + 查余额快照」非同一行锁语义，极端并发下流水中的 balanceAfter 可能与最终余额有微小偏差（金额本身不丢）。
- 阈值 key 分散在各 Service 的回退默认值里，同一 key 多处默认值可能不一致（已知：recite_accuracy_threshold 80/60）。
