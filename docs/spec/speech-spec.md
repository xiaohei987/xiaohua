# 语音识别模块 Spec

本文档记录语音识别模块（外部 Python ASR 子进程、并发控制、双管线）的当前行为，作为后续修改的对照基线。代码是唯一事实来源，本文与代码不一致时以代码为准并更新本文。

## 1. 范围与角色

| 角色 | 文件 | 职责 |
|------|------|------|
| 接口层 | `src/backend/.../controller/SpeechController.java` | `POST /api/speech/recognize`（需登录） |
| 业务层 | `src/backend/.../service/SpeechRecognitionService.java` | 子进程调度、并发信号量、超时处理 |
| 识别脚本 | `src/backend/scripts/speech_recognize.py` | sherpa-onnx SenseVoice 模型推理（模型目录由配置指定） |
| 前端服务 | `src/frontend/lib/services/speech_service.dart` | 录音（flutter_sound）+ 上传 |
| 防作弊管线 | `POST /api/anti-cheat/sessions/{id}/speech/recognize` | 会话内识别，转写落库（见 [anti-cheat-spec](anti-cheat-spec.md)） |

## 2. API 契约

| 端点 | 方法 | 鉴权 | 说明 |
|------|------|------|------|
| `/api/speech/recognize` | POST | Bearer | multipart 音频上传，返回转写文本（古诗背诵、知识点背诵使用） |
| `/api/anti-cheat/sessions/{id}/speech/recognize` | POST | Bearer | 防作弊会话内识别，转写写 `anti_cheat_speech_results`，供四学科背诵判分 |

## 3. 核心业务规则

- **子进程模型**：每次识别 spawn Python 进程执行 `speech_recognize.py`，模型为 SenseVoice（本地 `sensevoice_model/`，路径经 `application.yml` `xiaohua.speech.*` 配置，默认 `/opt/xiaohua/scripts/speech_recognize.py`），解析 stdout JSON。
- **并发限制**：`Semaphore(2)`（`MAX_CONCURRENT_RECOGNITIONS = 2`）——占满即 HTTP 429「识别排队已满，请稍后重试」；超时返回 504。
- **格式白名单**：`.m4a` `.wav` `.mp3` `.aac` `.ogg` `.amr` `.webm`；扩展名缺失或非法时回退按 `.m4a` 处理。
- CPU 密集，接口要求登录（限流兜底见 [login-spec](login-spec.md) §4.2）。

## 4. 前端行为

- 录音默认 `.m4a`；识别失败向用户展示超时 / 排队满提示，可重试。
- 四学科背诵任务中的录音走会话端点；古诗 / 知识点走公共端点。

## 5. 已知边界与待办

- 每次识别冷启动 Python 进程，延迟与 CPU 开销高；无常驻推理服务。
- 并发上限 2 为硬编码，扩容需改代码。
- 模型路径依赖部署机目录结构（Windows 开发环境经 `application-dev.yml` 覆盖）。
