# AI 老师模块 Spec

本文档记录 AI 老师模块（对话会话、消息流、AI 服务配置）的当前行为，作为后续修改的对照基线。代码是唯一事实来源，本文与代码不一致时以代码为准并更新本文。

## 1. 范围与角色

| 角色 | 文件 | 职责 |
|------|------|------|
| 接口层 | `src/backend/.../controller/ChatController.java` | `/api/chat/**` 五个端点 |
| 业务层 | `src/backend/.../service/impl/ChatServiceImpl.java` | 会话 / 消息持久化，调 LLM 生成回复 |
| AI 服务 | `src/backend/.../service/AiService.java` | OpenAI 兼容文本 / 图片调用（全项目 AI 出题、批改、组卷共用） |
| 管理配置 | `src/backend/.../controller/AdminAiSettingController.java` | `/api/admin/ai-settings`（key 脱敏展示） |
| 前端页面 | `src/frontend/lib/pages/chat/chat_detail_page.dart` | 对话 UI + 会话抽屉（分组 / 多选删除） |
| 前端服务 | `src/frontend/lib/services/chat_service.dart` | API 封装 |

## 2. API 契约

| 端点 | 方法 | 说明 |
|------|------|------|
| `/api/chat/conversations` | POST | 创建会话（title + language：zh / en） |
| `/api/chat/conversations` | GET | 会话列表 |
| `/api/chat/conversations/{conversationId}` | DELETE | 删除会话 |
| `/api/chat/conversations/{conversationId}/messages` | GET | 历史消息 |
| `/api/chat/conversations/{conversationId}/messages` | POST | 发消息（同步返回助手回复） |

## 3. 核心业务规则

- 发消息流程：持久化用户消息 → 调 LLM → 持久化助手消息 → 返回；无流式（同步一次性返回）。
- `AiService` 为全项目统一 AI 网关：文本（chat / JSON 模式带降级）与图片（generations）调用，也被出题、批改、组卷、配图使用（见 [challenge-spec](challenge-spec.md)、[exam-spec](exam-spec.md)、[wrong-question-spec](wrong-question-spec.md)）。
- 模型配置存 `ai_settings` 表：`text_endpoint` / `text_api_key` / `text_model`、`image_endpoint`（默认 `https://yujianwidi.top/v1`）/ `image_api_key` / `image_model`（默认 `gpt-image-2`）；配置文件回退 `ai_teacher_config.json`。
- 发送消息上报 `ai_chat` 任务事件（见 [task-spec](task-spec.md)）。

## 4. 前端行为

- 消息气泡对话界面；Drawer 中会话按时间分组、支持多选删除。
- 创建会话时选择语言（中文 / 英文），语言影响系统提示词。
- 无本地草稿持久化；断网重发需手动。

## 5. 数据表

`chat_conversations`（language zh/en）、`chat_messages`、`ai_settings`。

## 6. 已知边界与待办

- 同步长回复占用请求连接，前端超时需覆盖 LLM 延迟；无 SSE / WebSocket 流式。
- 会话无标题自动摘要，创建时的 title 即最终标题。
