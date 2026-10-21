# 防作弊模块 Spec

本文档记录防作弊模块（背诵监考会话 / 违规检测 / 监考人绑定 / 企微通知 / 保护判分入口）的当前行为，作为后续修改的对照基线。代码是唯一事实来源，本文与代码不一致时以代码为准并更新本文。

## 1. 范围与角色

| 角色 | 文件 | 职责 |
|------|------|------|
| 用户接口 | `src/backend/.../controller/AntiCheatController.java` | `/api/anti-cheat/**` 会话生命周期 |
| 管理接口 | `src/backend/.../controller/AdminAntiCheatController.java` | `/api/admin/anti-cheat/**` 配置与监考人 |
| 业务层 | `src/backend/.../service/AntiCheatService.java` | 会话创建 / 事件处理 / 上限判定 / 过期清理 |
| 通知 | `src/backend/.../service/AntiCheatNotificationService.java` | 违规后异步推送监考人（企微） |
| 保护判分 | `src/backend/.../service/ProtectedReciteCompletionService.java` | complete 前置校验会话归属与匹配 |
| 前端服务 | `src/frontend/lib/services/anti_cheat_service.dart` | 会话管理、违规事件上报（ChangeNotifier） |
| 前端检测 | Android 原生层经 MethodChannel 上报 | 应用切换 / 多窗口检测 |
| 前端 UI | `src/frontend/lib/widgets/anti_cheat_widgets.dart` | 状态角标、多窗拦截罩层 |
| 管理卡片 | `src/frontend/lib/pages/settings/admin_anti_cheat_card.dart` | 监考人绑定 / 测试 / 配置 |

## 2. API 契约

| 端点 | 方法 | 说明 |
|------|------|------|
| `/api/anti-cheat/sessions` | POST | 开启监考会话（subject + pointId），返回 sessionId / expiresAt |
| `/api/anti-cheat/sessions/{id}/events` | POST | 上报违规事件（按 eventId 幂等） |
| `/api/anti-cheat/sessions/{id}/speech/recognize` | POST | 会话内语音识别（转写文本落库供判分使用） |
| `/api/anti-cheat/sessions/{id}/abandon` | POST | 主动放弃任务，关闭会话 |
| `/api/admin/anti-cheat/config` | GET/PUT | 读取 / 修改配置（违规上限等） |
| `/api/admin/anti-cheat/proctors` | GET | 监考绑定列表 |
| `/api/admin/anti-cheat/proctors/{userId}` | PUT/DELETE | 设置 / 解除学生的监考人 |
| `/api/admin/anti-cheat/proctors/{userId}/test` | POST | 向绑定监考人发测试消息 |

## 3. 核心业务规则

- **会话**：创建时 `expiresAt = now + 24h`；状态含 active / terminated / expired / abandoned。读取时惰性过期（status=expired）。
- **违规事件**：类型 `app_switch`（应用切换）、`multi_window`（多窗口/分屏）；同一 eventId 幂等去重。
- **违规上限**：`anti_cheat_max_violations`（存 `app_settings`，默认 3）。达到上限时会话置 terminated，后续判分请求全部拒绝。
- **通知**：会话终止时异步推送全部绑定监考人（企业微信文本，含事件快照 `proctor_snapshot`）；发送结果写回 `notification_status`，失败不影响业务流。
- **保护判分**：`POST /api/{subject}-recite/complete` 委托 `ProtectedReciteCompletionService`——会话必须属于当前用户、学科与背诵点匹配、未过期未终止；语音转写以会话内 `/speech/recognize` 的落库结果为准，客户端不直接提交转写文本（见 [recite-spec](recite-spec.md)）。
- **绑定关系**：`anti_cheat_proctors`（学生 ↔ 监考人多对多）；监考人使用其 `users.wecom_userid` 接收推送。

## 4. 前端行为

- 进入 ReciteTask 时创建会话；任务页全程挂检测：切后台 / 多窗口触发即本地记录并上报事件。
- 事件上报失败进本地持久化队列（`anti_cheat.pending_events`），恢复后补发；存在「毒消息」防护（反复失败的事件被丢弃，避免死循环）。
- 语音背诵调用会话端点而非公共 `/speech/recognize`。
- 达到上限 / 会话被终止时前端弹出拦截并结束任务。
- 上报请求可能因会话已过期被拒，前端按状态码静默收敛，不再重试。

## 5. 数据表

`anti_cheat_sessions`（subject、point_id、violation_count、expires）、`anti_cheat_events`（event_type、action_taken、proctor_snapshot、notification_status）、`anti_cheat_proctors`、`anti_cheat_speech_results`（transcript）。

## 6. 已知边界与待办

- 检测依赖客户端上报，拔网线 / 杀进程可延迟事件到达（离线补发队列缓解但不防篡改）。
- 违规上限只有全局一档，不支持按学科配置。
- 管理端配置写入 `app_settings`，暂无变更审计。
