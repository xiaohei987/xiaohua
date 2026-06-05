# 企业微信通知人管理可视化 — PRD

| 项目 | 内容 |
|------|------|
| **分支名** | `ralph/wecom-bot-notification` |
| **标题** | 企业微信通知人管理可视化 — 查看和设置通知人，支持管理员批量管理 |
| **版本** | 1.0 |
| **创建日期** | 2026-06-06 |

---

## 📌 概述

当前系统支持为学生设置企业微信通知人（`wecom_notifier` 字段），但管理体验存在两个短板：

1. **看不到通知人数** — 管理员为一个学生设置好通知人后，无法从页面直观地看到「哪些学生设置了通知人」「每个学生有几个通知人」
2. **管理员管理不够方便** — 当前只能通过下拉选择一个学生 → 设置/查看该学生的通知人，无法一览全貌

本 PRD 旨在解决这两个问题，让通知人管理变得可视化、可量化。UI 上不显示「全局 touser」概念，无通知人时直接显示「未设置」。

### 现有基础

- User 实体已有 `wecom_notifier` 字段（varchar(64)，nullable），支持 `|` 分隔多个 UserID
- 后端已有 `GET /api/admin/users/wecom/notifier` 返回所有用户的 wecom_notifier 状态
- 后端已有 `PUT/DELETE /api/admin/users/wecom/{userId}/notifier` 设置/清除通知人
- 前端设置页已有「企业微信通知」管理卡片（下拉选学生 → 设通知人）

---

## 📖 用户故事

| # | 标题 | 优先级 | 状态 |
|---|------|--------|------|
| US-001 | 管理员通知人概览列表 — 显示全部学生的通知人数和详情 | P0 | ✅ |
| US-002 | 管理员通知人批量管理 — 在列表中直接设置/修改/清除通知人 | P0 | ✅ |
| US-003 | 学生端查看自己的通知人信息 | P1 | ❌ |

---

### US-001 — 管理员通知人概览列表 (P0 ✅)

**当前问题：** 管理员只能在设置页下拉选中一个学生，才能看到该学生的通知人是谁。无法一目了然地知道「哪些学生有通知人」「每个学生有几个通知人」。

**需求：**
- 将当前的「选择学生 → 看通知人」替换为**通知人概览列表**
- 列表中包含所有学生，每行展示：
  - 学生姓名（realName）
  - 通知人数量（由 `wecom_notifier` 按 `|` 拆分计数）
  - 通知人详细列表（多个 UserID 以 tag 形式展示）
  - 未设置通知人的学生显示「未设置」
- 列表按通知人数降序排列（有通知人的排在前面）
- 通知人数量用数字 badge 展示
- 展开可查看具体通知人 UserID 列表

**API：** 复用现有 `GET /api/admin/users/wecom/notifier`

**文件：**
- `frontend/lib/pages/settings/settings_page.dart`（重写 _buildNotifierConfigCard）

---

### US-002 — 管理员通知人批量管理 (P0)

**当前问题：** 管理员要设置通知人必须先选学生 → 填 UserID → 保存，操作繁琐。批量场景（如开学给全班设同一通知人）效率低。

**需求：**
- 在通知人概览列表中支持**行内编辑**：
  - 每行右侧有「设置」按钮，点击展开输入框
  - 输入框支持输入多个 UserID（用 `|` 分隔）
  - 保存后刷新列表
  - 已有通知人的行显示「清除」按钮
- 支持**批量设置**：
  - 列表顶部有一键批量操作区
  - 输入一个通知人 UserID + 勾选多个学生 → 批量设置
  - 简化「全班设置同一个通知人」的场景

**API：** 复用现有 `PUT/DELETE /api/admin/users/wecom/{userId}/notifier`

**文件：**
- `frontend/lib/pages/settings/settings_page.dart`

---

### US-003 — 学生端查看通知人 (P1)

**当前问题：** 学生只能绑定自己的 `wecom_userid`（用于接收私信），但看不到谁是自己的通知人。

**需求：**
- 学生端的「企业微信」设置区域增加「我的通知人」信息
- 显示当前有几个通知人、分别是谁
- 未设通知人时显示「暂未设置通知人」

**API：** 新增 `GET /api/user/wecom/notifier`

后端返回格式：
```json
{
  "code": 200,
  "data": {
    "userId": 1,
    "username": "zhangsan",
    "realName": "张三",
    "wecomNotifier": "LiHaoYuan|TeacherA",
    "notifierCount": 2,
    "notifierList": ["LiHaoYuan", "TeacherA"]
  }
}
```

**后端文件：**
- `backend/.../controller/UserWeComController.java`（新增端点）

**前端文件：**
- `frontend/lib/pages/settings/settings_page.dart`

---

## 🔧 API 变更

| 方法 | 路径 | 说明 | 变更类型 |
|------|------|------|----------|
| GET | `/api/user/wecom/notifier` | 学生查看自己的通知人信息 | **新增** |

其余 API 复用现有实现，不需变动。

---

## 🗂 涉及文件

### 后端
- `UserWeComController.java` — 新增 `GET /api/user/wecom/notifier`

### 前端
- `settings_page.dart` — 重写通知人配置卡片为概览列表 + 批量管理

---

## 📌 备注

- `wecom_notifier` 字段保持现有 `|` 分隔格式不变，只在前端做拆分展示和计数
- 前端计数逻辑：`notifier` 为空 → 0；不为空 → `notifier.split('|').length`
- 批量设置时，后台合并多个 UserID 用 `|` 拼接
- 此 PRD 不改变通知发送逻辑，仅优化管理体验
