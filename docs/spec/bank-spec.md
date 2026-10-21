# 小银行模块 Spec

本文档记录小银行模块（活期 / 定期账户、存取、周利息结算）的当前行为，作为后续修改的对照基线。代码是唯一事实来源，本文与代码不一致时以代码为准并更新本文。

## 1. 范围与角色

| 角色 | 文件 | 职责 |
|------|------|------|
| 接口层 | `src/backend/.../controller/BankController.java` | `/api/bank/**` 四个端点 |
| 业务层 | `src/backend/.../service/impl/BankServiceImpl.java` | 存取校验、惰性结息、每周利息定时结算 |
| 管理接口 | `src/backend/.../controller/AdminBankSettingController.java` | `/api/admin/bank-settings` GET/POST |
| 前端页面 | `src/frontend/lib/pages/bank/bank_page.dart` | 四标签页：我的资产 / 操作 / 记录 / 兑换 |
| 前端服务 | `src/frontend/lib/services/bank_service.dart` | API 封装 |

## 2. API 契约

| 端点 | 方法 | 说明 |
|------|------|------|
| `/api/bank/account` | GET | 账户信息（读取时惰性结算应得利息） |
| `/api/bank/deposit` | POST | 金币 → 活期 / 定期 |
| `/api/bank/withdraw` | POST | 银行 → 金币（定期取出收手续费，见 §3.3） |
| `/api/bank/transactions` | GET | 交易记录 |
| `/api/admin/bank-settings` | GET/POST | 利率等设置（校验非负） |

## 3. 核心业务规则

### 3.1 账户与存取

- `user_bank_accounts`：活期 / 定期两个余额 + 各自 `next_*_interest_at` 结息时点。
- 存入：`deductCoins(bank_deposit)` → 账户加钱（存款不参与双倍金币）。
- 取出：账户扣钱 → `addCoins(bank_withdraw)`；**定期取出收 20% 手续费**（前端展示规则，扣款在服务端结算）。

### 3.2 每周利息（定时任务 `0 0 0 * * SUN`）

- 利率：`bank_current_weekly_rate`（默认 0.001）、`bank_fixed_weekly_rate`（默认 0.01），`app_settings` 可改，管理端校验非负。
- 结算方式（活期 / 定期同构）：利息 = 余额 × 周利率；**整数部分以金币发放到金币账户**（`bank_interest`，同样不参与翻倍），**零头转回存款本金继续计息**；写 `bank_transactions`（txType `interest_current` / `interest_fixed`，记录 interestEarned 与描述文案）。

### 3.3 与其他模块的联动

- 定期余额可作借款的信用参考之一（见 [loan-spec](loan-spec.md)）。
- 双倍金币卡效果倒计时在银行页展示（来自商店，见 [store-spec](store-spec.md)）。

## 4. 前端行为

- 四标签页：我的资产（两账户余额 + 应得利息）、操作（存 / 取表单，定期取出提示 20% 手续费）、记录（交易流水，含利息明细）、兑换（双倍金币卡剩余时间）。
- 读取账户即触发服务端惰性结息，前端无需单独结算调用。

## 5. 数据表

`user_bank_accounts`（current/fixed 余额、next_current_interest_at、next_fixed_interest_at）、`bank_transactions`（txType：deposit/withdraw/interest_current/interest_fixed 等，interestEarned）。

## 6. 已知边界与待办

- 周利息定时任务只在周日零点跑一次；期间读取账户的「惰性结息」只做展示结算，与定时任务写库的一致性以定时任务为准。
- 20% 定期取出手续费为固定值，不可配置。
