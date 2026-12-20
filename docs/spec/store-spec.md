# 商店模块 Spec

本文档记录商店模块（道具购买 / 使用、双倍金币限时效果）的当前行为，作为后续修改的对照基线。代码是唯一事实来源，本文与代码不一致时以代码为准并更新本文。

## 1. 范围与角色

| 角色 | 文件 | 职责 |
|------|------|------|
| 接口层 | `src/backend/.../controller/StoreController.java` | `/api/store/**` 四个端点 |
| 业务层 | `src/backend/.../service/impl/StoreServiceImpl.java` | 商品定义、购买扣币、效果生命周期 |
| 前端页面 | `src/frontend/lib/pages/store/store_page.dart` | 商店 / 库存 / 生效效果 |

## 2. API 契约

| 端点 | 方法 | 说明 |
|------|------|------|
| `/api/store/purchase` | POST | 购买道具（itemId + quantity） |
| `/api/store/inventory` | GET | 我的库存 |
| `/api/store/active-effects` | GET | 生效中的效果（含剩余时间） |
| `/api/store/use-item` | POST | 使用道具 |

## 3. 核心业务规则

### 3.1 商品

| itemId | 名称 | 价格 key | 说明 |
|--------|------|----------|------|
| `hint_pack` | 提示道具包 | `store_hint_pack_price`（数量由 `store_hint_pack_quantity` 决定） | 练习时消耗获取提示 |
| `double_coins_1h` | 双倍金币卡 | `store_double_coins_price`（默认 50） | 购买即生效 1 小时（不走库存，直接激活效果） |

- 购买统一 `deductCoins(store_purchase)`（不参与双倍翻倍），写 `user_items` 库存或直接激活效果。
- `double_coins` 效果：`user_active_effects` 记录 expiresAt；重复购买刷新 / 延长；已有生效效果时先过期旧的再激活。生效期间的奖励类加币全部翻倍，规则见 [coin-spec](coin-spec.md) §3.2。

### 3.2 效果生命周期

- 查询 `active-effects` 返回生效中效果与倒计时；过期效果惰性清理（金币服务触碰时）或显式 `expireUserEffects`。

## 4. 前端行为

- 商店页两卡片（提示道具包 / 双倍金币卡），展示价格与说明；购买后余额即时扣减。
- 双倍效果倒计时同步展示在银行页「兑换」标签。

## 5. 数据表

`user_items`（库存）、`user_active_effects`（effectType=double_coins、expiresAt）。

## 6. 已知边界与待办

- 商品硬编码于 `StoreServiceImpl` 的定义表，新增道具需改代码。
- 提示道具的消耗入口在练习作答中，消耗不入流水（仅购买入流水）。
