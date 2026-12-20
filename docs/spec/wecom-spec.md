# 企业微信通知模块 Spec

本文档记录企业微信通知模块（自建应用推送、每日学情报告、绑定关系）的当前行为，作为后续修改的对照基线。代码是唯一事实来源，本文与代码不一致时以代码为准并更新本文。

## 1. 范围与角色

| 角色 | 文件 | 职责 |
|------|------|------|
| 推送服务 | `src/backend/.../service/WeComAppService.java` | access_token 缓存、文本（2048 字节上限）/ 图片（先传素材库）消息，同步 / 异步双形态，异常不外抛 |
| 定时报告 | `src/backend/.../service/WeComReminderService.java` | 每日 00:00 汇总昨日学情 |
| 配置 | `src/backend/.../config/WeComConfigProvider.java` | 读 `wecom_settings` 表，热加载；不完整时通知功能静默关闭 |
| 用户接口 | `src/backend/.../controller/UserWeComController.java` | `/api/user/wecom`：查看 / 绑定自己的企微 userid、查看通知人 |
| 管理接口 | `src/backend/.../controller/AdminWeComController.java`、`AdminWeComSettingController.java` | 绑定管理、测试消息、企业凭证配置 |

## 2. API 契约

| 端点 | 方法 | 说明 |
|------|------|------|
| `/api/user/wecom` | GET/PUT | 查看 / 绑定当前用户 `wecom_userid` |
| `/api/user/wecom/notifier` | GET | 查看自己的通知人 |
| `/api/admin/users/wecom` | GET | 用户绑定列表 |
| `/api/admin/users/wecom/{userId}` | PUT/DELETE | 设置 / 清除某用户的 `wecom_userid` |
| `/api/admin/users/wecom/{userId}/notifier` | PUT/DELETE | 设置 / 清除某用户的通知人 |
| `/api/admin/users/wecom/test` | POST | 发送测试消息 |
| `/api/admin/users/wecom/test/{userId}` | GET | 查看某用户绑定态 |
| `/api/admin/users/wecom/available-notifiers` | GET | 可选通知人列表 |
| `/api/admin/wecom/settings` | GET/PUT | 企业凭证（脱敏展示） |

## 3. 核心业务规则

### 3.1 凭证与推送

- 凭证存 `wecom_settings` 表：`corp_id`、`agent_id`、`secret`（管理端可改，热生效）；历史 JSON 配置路径（`backend/config/`）仅为遗留兼容。
- 文本超 2048 字节需截断；图片先上传素材库取 media_id 再发送。

### 3.2 绑定关系

- `users.wecom_userid`：学生本人企微账号（接收私发提醒）。
- `users.wecom_notifier`：通知人，**`|` 分隔可多值**（接收打卡截图、任务完成、违规、提现 / 借款通知）。
- 防作弊另有独立监考绑定 `anti_cheat_proctors`（见 [anti-cheat-spec](anti-cheat-spec.md)）。

### 3.3 每日报告（定时 `0 0 0 * * ?`）

对每个活跃学生汇总昨日：每日任务、两类打卡、艾宾浩斯背诵完成情况——

- 全部完成 → 汇入其通知人的日报；
- 有缺项 → 私发学生提醒（需已绑 `wecom_userid`）并计入通知人日报；
- 已处理记录写 `task_notifications` 防重发。

## 4. 使用方（业务接入点）

任务完成通知、截图打卡（文本 + 图片）、防作弊违规、提现 / 借款打款通知、每日报告——分别见 [task-spec](task-spec.md)、[anti-cheat-spec](anti-cheat-spec.md)、[withdraw-spec](withdraw-spec.md)、[loan-spec](loan-spec.md)。

## 5. 已知边界与待办

- 推送全部尽力而为（失败只记日志），无重试队列。
- 通知人 `|` 分隔多值是字符串约定，无独立绑定表；改名 / 离职需人工维护。
- 每日报告遍历全部活跃学生，学生量大时单次任务耗时线性增长。
