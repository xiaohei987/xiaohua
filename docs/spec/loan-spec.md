# 借款模块 Spec

本文档记录借款模块（人民币借款、金币分期还款、信用额度、逾期处理、Vmq 打款）的当前行为，作为后续修改的对照基线。代码是唯一事实来源，本文与代码不一致时以代码为准并更新本文。

## 1. 范围与角色

| 角色 | 文件 | 职责 |
|------|------|------|
| 用户接口 | `src/backend/.../controller/LoanController.java` | `/api/loan/**` 六个端点 |
| 业务层 | `src/backend/.../service/impl/LoanServiceImpl.java` | 申请 / 还款 / 额度 / 逾期全流程（约 990 行） |
| 管理接口 | `src/backend/.../controller/AdminLoanController.java`、`AdminLoanSettingController.java` | 放款确认、借款设置 |
| 支付通道 | `src/backend/.../service/VmqClient.java` | V 免签（Vmq）下单 / 查单 / 关单（与提现共用，见 [withdraw-spec](withdraw-spec.md)） |
| 前端页面 | `src/frontend/lib/pages/bank/loan_page.dart` | 借款 / 还款 UI |
| 前端服务 | `src/frontend/lib/services/loan_service.dart` | API 封装 |

## 2. API 契约

| 端点 | 方法 | 说明 |
|------|------|------|
| `/api/loan/info` | GET | 额度 / 费率 / 可借期限 / 进行中借款 |
| `/api/loan/apply` | POST | 申请借款（金额 + 期限） |
| `/api/loan/loans` | GET | 我的借款列表 |
| `/api/loan/loans/{id}` | GET | 借款详情（含分期） |
| `/api/loan/installments/{id}/repay` | POST | 偿还一期 |
| `/api/loan/loans/{id}/cancel` | POST | 取消待放款借款 |
| `/api/admin/loan/loans` | GET | 全部借款 |
| `/api/admin/loan/loans/{id}/mark-disbursed` | POST | 管理员确认已打款 |
| `/api/admin/loan-settings` | GET/POST | 借款参数 |

## 3. 核心业务规则

### 3.1 业务模型

「反向提现」式借款：平台先经 Vmq 通道向学生收款码付人民币，学生之后用金币按周分期偿还。

### 3.2 申请（apply）

1. 额度校验（`user_credit_limits`：初始额度 - 已占用）。
2. 锁定额度 → 生成 pending 借款，`loan_no` = Vmq 订单号。
3. 创建 Vmq 订单（应付金额用返回的 `reallyPrice` 处理找零偏移）。
4. 企微通知绑定的付款人（QR + 金额）。

### 3.3 还款（repay）

- 每期金额 = 本金 + 利息（+ 逾期罚息）；金币 `deductCoins` 结算。
- CAS 抢占分期（防并发重复还同一期）。
- 全部还清：释放占用额度，且额度上浮（`loan_credit_increase_rate`）。

### 3.4 参数（`app_settings`，`LoanServiceImpl` 默认值）

| key | 默认 | 说明 |
|-----|------|------|
| `loan_weekly_rate` | 0.02 | 周利率 |
| `loan_terms` | `7,14,30` | 可借期限（天，逗号分隔） |
| `loan_initial_credit_limit` | 100 | 初始额度 |
| `loan_max_credit_limit` | 500 | 额度上限 |
| `loan_credit_increase_rate` | 0.2 | 还清后额度上浮比例 |
| `loan_overdue_credit_penalty` | 30 | 逾期额度扣减 |
| `loan_penalty_daily_rate` | 0.005 | 逾期日罚息率 |
| `loan_disburse_timeout_hours` | 24 | 待放款超时 |
| `loan_withdraw_ban_enabled` | 1 | 逾期期间冻结提现开关 |

### 3.5 提现联动

`checkWithdrawBlock`：存在逾期借款或处于 ban 期时拒绝提现申请（见 [withdraw-spec](withdraw-spec.md)）。

## 4. 定时任务

| Cron | 作用 |
|------|------|
| `0 */10 * * * ?` | 待放款超时扫描：过 `loan_disburse_timeout_hours` 仍未打款 → 取消借款、释放额度 |
| `0 0 3 * * ?` | 到期分期自动扣币（CAS + 逐笔事务） |
| `0 0 4 * * ?` | 逾期扫描：标记逾期、按日累计罚息、扣减额度 |

另有 Vmq 对账扫描（与提现共用，每 5 分钟，见 [withdraw-spec](withdraw-spec.md) §3.4）。

## 5. 前端行为

- 借款页展示可用额度 / 费率试算 / 期限选择；申请后状态机 pending → active →（repaid / overdue / cancelled）。
- 分期列表逐期「偿还」；管理端确认打款后借款激活。
- 首页 / 银行页不直接展示借款状态，需进借款页查看。

## 6. 数据表

`loans`（loan_no=Vmq 订单号、status、principal、rate、vmq_* 字段）、`loan_installments`（本金 / 利息 / 罚息到期额、coin_amount、status）、`user_credit_limits`（used_limit、withdraw_ban_until）。

## 7. 已知边界与待办

- 打款依赖 Vmq 通道与管理员人工确认双轨，通道单点（Vmq 不可用时只能人工标记）。
- 自动扣币对余额不足的分期处理以代码为准（跳过 / 顺延），无催缴通知之外的用户提醒。
