# 提现与支付监控模块 Spec

本文档记录提现模块（收款码、金币提现、Vmq 回调与对账）与支付监控模块（设备绑定、到账事件）的当前行为，作为后续修改的对照基线。代码是唯一事实来源，本文与代码不一致时以代码为准并更新本文。

## 1. 范围与角色

| 角色 | 文件 | 职责 |
|------|------|------|
| 用户接口 | `src/backend/.../controller/WithdrawController.java` | `/api/withdraw/**` 五个端点 |
| 回调 | `src/backend/.../controller/WithdrawNotifyController.java` | `/api/withdraw/notify`（**匿名**，Vmq 服务端回调） |
| 管理接口 | `src/backend/.../controller/AdminWithdrawController.java` | 设置 / 申请列表 / 人工标记已付 |
| 业务层 | `src/backend/.../service/impl/WithdrawServiceImpl.java` | 申请、过期、对账 |
| 支付通道 | `src/backend/.../service/VmqClient.java` | Vmq 下单（MD5 签名、reallyPrice）、回调验签、查单、关单 |
| 支付监控 | `src/backend/.../controller/PaymentMonitorController.java` + `service/PaymentMonitorService.java` | 设备注册、到账事件上报 |
| 前端页面 | `src/frontend/lib/pages/bank/withdraw_page.dart` | 提现流程 UI |
| 前端监控 | `src/frontend/lib/services/payment_monitor_service.dart` | 注册监控设备 + Android 通知监听自动确认 |

## 2. API 契约

| 端点 | 方法 | 鉴权 | 说明 |
|------|------|------|------|
| `/api/withdraw/info` | GET | Bearer | 收款码、汇率、进行中申请 |
| `/api/withdraw/qrcode` | POST | Bearer | 上传个人收款码图片 |
| `/api/withdraw/apply` | POST | Bearer | 提现申请（扣币 → 建 pending → Vmq 下单 → 企微通知付款人） |
| `/api/withdraw/requests` | GET | Bearer | 我的申请列表 |
| `/api/withdraw/cancel/{id}` | POST | Bearer | 取消（退币 + Vmq 关单） |
| `/api/withdraw/notify` | GET/POST | **匿名** | Vmq 回调：MD5 验签、幂等 markPaid、双向通知 |
| `/api/admin/withdraw/settings` | GET/PUT | admin | 汇率 / 超时 / 通知文案 |
| `/api/admin/withdraw/requests` | GET | admin | 申请列表 |
| `/api/admin/withdraw/requests/{id}/mark-paid` | POST | admin | 人工标记已付 |
| `/api/payment-monitor/enroll` | POST | Bearer | 绑定监控设备（设备 id + 名称 → 每用户密钥，SHA-256 存储；设备不可绑他人） |
| `/api/payment-monitor/report` | POST | **匿名** | 设备凭密钥哈希上报到账事件（渠道 / 金额 / 时间窗） |

文件上传（收款码）走 `/api/file/upload`，见 [login-spec](login-spec.md) 体系下的文件模块约定。

## 3. 核心业务规则

### 3.1 申请（apply）

1. 逾期借款 / ban 期校验（`checkWithdrawBlock`，见 [loan-spec](loan-spec.md) §3.5）。
2. 按汇率扣金币：`withdraw_coin_rate`（默认 **10 币 = 1 元**）。
3. 建 pending 申请，**12 小时过期**（`withdraw_timeout_hours` 默认 12）。
4. Vmq 下单（`reallyPrice` 找零偏移处理），企微推送付款人（收款码图 + 金额）。

### 3.2 回调（notify）

- GET/POST 均可（适配 Vmq 两种配置）；MD5 参数签名验证。
- 幂等 `markPaid`：状态置 paid 后通知付款人与学生双方。

### 3.3 支付监控（Vmq 的自托管替代）

- enroll 绑定 Android 设备；设备端开启通知监听，捕获到账通知后凭密钥上报 `report`。
- 事件写 `payment_monitor_events`，按金额匹配 pending 的提现 / 借款打款，实现自动确认。

## 4. 定时任务

| Cron | 作用 |
|------|------|
| `0 */10 * * * ?` | 过期扫描：超时未付 → Vmq 查单核对 → 失败 + 退币 + 关单 |
| `30 */5 * * * ?` | Vmq 对账扫描：轮询「已付但回调丢失」的订单（提现 + 借款打款） |

## 5. 前端行为

- 提现页：上传 / 更换收款码 → 输入金额（实时换算人民币）→ 提交；列表可取消未完成申请。
- `PaymentMonitorService` 首次使用时引导注册设备并申请通知监听权限；此后到账通知自动上报。

## 6. 数据表

`user_pay_qrcodes`、`withdraw_requests`（status pending/paid/failed、12h 过期、vmq 字段）、`payment_monitor_devices`（secret_hash）、`payment_monitor_events`。

## 7. 已知边界与待办

- `/api/withdraw/notify` 与 `/api/payment-monitor/report` 为匿名端点，安全完全依赖 Vmq MD5 签名 / 设备密钥哈希；MD5 强度有限。
- 人工 mark-paid 与回调 / 对账三条路径都可能改状态，依赖幂等保护，无显式状态机校验器。
- 支付监控事件按金额匹配，同一金额多笔 pending 时可能错配（以先创建者优先的代码行为为准）。
