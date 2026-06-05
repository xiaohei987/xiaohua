# 企业微信应用消息推送 — PRD

| 项目 | 内容 |
|------|------|
| **分支名** | `ralph/wecom-bot-notification` |
| **标题** | 企业微信应用消息推送 — 每日任务完成/逾期私信提醒 + 打卡截图推送 |
| **版本** | 1.0 |
| **创建日期** | 2026-06-05 |

---

## 📌 概述

为小桦补习班 APP 接入企业微信自建应用消息推送 API，实现通知场景：
1. **完成任务通知** — 学生完成所有每日任务和打卡任务后，实时推送完成通知到指定账号
2. **凌晨日报** — 每天 00:00 定时任务检查前一天任务完成情况：完成的学生推送 🎉 通知，未完成的学生**私信提醒本人**
3. **截图打卡推送** — 学生完成截图打卡后，推送打卡截图到指定账号

所有配置通过两个 JSON 文件管理：
- `config/wecom_config.json` — 企业ID / AgentID / Secret
- `config/wecom_accounts.json` — 接收通知的账号列表

另提供管理员任务测试工具（刷新用户任务 / 更换单个任务），方便测试验证通知流程。

---

## 📖 用户故事

| # | 标题 | 优先级 | 状态 |
|---|------|--------|------|
| US-001 | 创建 WeComAppService — 企业微信应用消息推送基础服务 | P0 | ✅ |
| US-002 | 学生完成任务后自动推送通知到指定账号 | P0 | ✅ |
| US-003 | 定时任务：每天凌晨检查前一天任务完成情况并私信提醒 | P0 | ✅ |
| US-004 | 截图打卡后自动推送图片到指定账号 | P1 | ✅ |
| US-005 | 创建 wecom_config.json — 企业微信凭证配置 | P0 | ✅ |
| US-006 | 创建 wecom_accounts.json — 接收通知账号管理 | P0 | ✅ |
| US-007 | 用户表增加 wecom_userid 字段 + 绑定 API | P1 | ✅ |
| US-008 | 管理员任务测试工具：刷新用户任务 + 更换单个任务 | P1 | ✅ |

---

### US-001 — WeComAppService 基础消息推送服务 (P0 ✅)

封装企业微信自建应用消息推送的完整流程：
1. 从 `wecom_config.json` 读取 CorpID、AgentID、Secret
2. 调用 `/cgi-bin/gettoken` 获取 access_token 并缓存（有效期 2 小时，提前 5 分钟刷新）
3. 调用 `/cgi-bin/message/send` 发送消息

支持 Text 和 Image 两种消息类型。发送目标通过 `touser` 参数指定。
所有异常被捕获并用 log.warn 记录，不中断调用方业务流程。access_token 失效时自动重试一次。

**文件：**
- `backend/src/main/java/com/xiaohua/classapp/service/WeComAppService.java`
- `backend/src/main/java/com/xiaohua/classapp/config/AppConfig.java`（RestTemplate + @EnableAsync + @EnableScheduling）
- `backend/src/main/java/com/xiaohua/classapp/config/WeComConfigLoader.java`

---

### US-002 — 完成任务后推送通知 (P0 ✅)

在 `TaskServiceImpl.handleProgressEvent()` 末尾添加完成检查逻辑。

**关键规则：只检查该学生当天实际拥有的任务类型。** 没有每周任务（未解锁考试）或没有截图打卡任务的学生，不计入检查，通知文案也不显示不存在的分类。

判断逻辑：从 `user_tasks` 表查询当天该学生的所有任务（daily + weekly），从 `daily_checkins` 表查询当天打卡记录。全部完成时推送通知到 `wecom_accounts.json` 的 touser。

通知文案动态组装示例：
```
🎉 xxx 同学已完成了今天的全部任务！
📅 日期：2026-06-05
✅ 每日任务：3/3
（如果有每周任务）✅ 每周任务：1/1
（如果有打卡）✅ 截图打卡：2/2
💪 继续加油！
```

**文件：**
- `backend/src/main/java/com/xiaohua/classapp/service/impl/TaskServiceImpl.java`
- `backend/src/main/java/com/xiaohua/classapp/entity/TaskNotification.java`
- `backend/src/main/java/com/xiaohua/classapp/mapper/TaskNotificationMapper.java`

---

### US-003 — 凌晨日报定时任务 (P0 ✅)

`@Scheduled(cron = "0 0 0 * * ?")` 每天凌晨 00:00 执行。

查询所有学生**前一天**的任务完成情况（只检查实际拥有的任务类型）：
- **全部完成的学生** → 推送 🎉 通知到 `wecom_accounts.json` 配置的 touser
- **有未完成任务且绑定了 wecom_userid 的学生** → 私信提醒该学生本人（不公开点名）

用 `task_notifications` 表防重复发送。没有绑定 wecom_userid 的学生跳过私信。

**文件：**
- `backend/src/main/java/com/xiaohua/classapp/service/WeComReminderService.java`
- `backend/src/main/java/com/xiaohua/classapp/entity/User.java`（增加 wecomUserid 字段）

---

### US-004 — 截图打卡推送图片 (P1 ✅)

用户在截图打卡（screenshotCheckin）成功后：
1. 先发文字通知：`📸 xxx同学完成了多邻国打卡`
2. 再发截图图片（从文件系统读取，计算 base64 + md5）
3. 图片超过 2MB → 只发文字，提示「图片超过大小限制」
4. 文件读取失败 → 只发文字通知
5. 异步发送，不阻塞截图打卡主流程

**文件：**
- `backend/src/main/java/com/xiaohua/classapp/controller/TaskController.java`

---

### US-005 — wecom_config.json 凭证配置 (P0 ✅)

```json
{
  "corpId": "wwf9b9bf069138df6b",
  "agentId": 1000003,
  "secret": "${WECOM_SECRET}"
}
```

支持 `${WECOM_SECRET}` 环境变量语法，敏感信息不硬编码。
JSON 不存在或格式错误时 log.error 提示，系统正常启动，通知功能静默关闭。
提供 `wecom_config.json.example` 模板文件。

**文件：**
- `backend/config/wecom_config.json`
- `backend/config/wecom_config.json.example`

---

### US-006 — wecom_accounts.json 账号配置 (P0 ✅)

```json
{
  "touser": "LiHaoYuan"
}
```

支持多个 UserID（用 `|` 分隔）。支持热重载（reload() 方法），修改 JSON 后无需重启后端。
JSON 不存在时 log.warn 提示，通知功能静默关闭。

**文件：**
- `backend/config/wecom_accounts.json`
- `backend/config/wecom_accounts.json.example`

---

### US-007 — wecom_userid 绑定 API (P1 ✅)

`users` 表新增 `wecom_userid` 字段（varchar(64)，nullable）。

**管理员 API：**
- `GET /api/admin/users/wecom` — 查看所有用户的绑定状态
- `PUT /api/admin/users/wecom/{userId}` — 设置用户的 wecom_userid
- `DELETE /api/admin/users/wecom/{userId}` — 解绑用户的 wecom_userid

**学生端 API：**
- `GET /api/user/wecom` — 查看自己的 wecom_userid
- `PUT /api/user/wecom` — 绑定自己的 wecom_userid

**文件：**
- `backend/src/main/java/com/xiaohua/classapp/controller/AdminWeComController.java`
- `backend/src/main/java/com/xiaohua/classapp/controller/UserWeComController.java`

---

### US-008 — 管理员任务测试工具 (P1 ✅)

**刷新用户所有任务：** `POST /api/admin/tasks/refresh/{userId}`
- 删除该用户当天所有 user_tasks，重新生成
- 管理员可刷新自己或其他用户的
- 方便测试「全部完成」「部分完成」等场景

**更换单个任务：** `POST /api/admin/tasks/swap`
- 指定 taskId，换成另一个不同类型的任务
- 自动排除当天已有任务类型

**文件：**
- `backend/src/main/java/com/xiaohua/classapp/controller/AdminTaskTestController.java`
- `backend/src/main/java/com/xiaohua/classapp/service/TaskService.java`
- `backend/src/main/java/com/xiaohua/classapp/service/impl/TaskServiceImpl.java`

---

## 📂 配置文件

### wecom_config.json

```json
{
  "corpId": "你的企业ID",
  "agentId": 1000003,
  "secret": "${WECOM_SECRET}"
}
```

路径：`backend/config/wecom_config.json`

### wecom_accounts.json

```json
{
  "touser": "LiHaoYuan|UserID2|UserID3"
}
```

路径：`backend/config/wecom_accounts.json`

---

## 🔧 API 接口汇总

| 方法 | 路径 | 说明 | 权限 |
|------|------|------|------|
| POST | `/api/admin/tasks/refresh/{userId}` | 刷新用户所有任务 | admin |
| POST | `/api/admin/tasks/swap` | 更换单个任务 | admin |
| GET | `/api/admin/users/wecom` | 查看所有用户的 wecom_userid | admin |
| PUT | `/api/admin/users/wecom/{userId}` | 设置用户的 wecom_userid | admin |
| DELETE | `/api/admin/users/wecom/{userId}` | 解绑用户的 wecom_userid | admin |
| GET | `/api/user/wecom` | 查看自己的 wecom_userid | 登录用户 |
| PUT | `/api/user/wecom` | 绑定自己的 wecom_userid | 登录用户 |
