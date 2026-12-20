# 版本更新模块 Spec

本文档记录应用版本更新模块（版本检查接口、应用内下载安装）的当前行为，作为后续修改的对照基线。代码是唯一事实来源，本文与代码不一致时以代码为准并更新本文。

## 1. 范围与角色

| 角色 | 文件 | 职责 |
|------|------|------|
| 接口层 | `src/backend/.../controller/AppVersionController.java` | `GET /api/app/version`（匿名） |
| 前端配置 | `src/frontend/lib/config/app_config.dart` | `versionCheckUrl`（默认 `http://localhost:8080/api/app/version`） |
| 前端检查 | `main.dart` 启动时检查更新 | 触发更新弹窗 |
| 更新 UI | `src/frontend/lib/widgets/app_update_dialog.dart`、`update_dialog.dart` | 强更 / 可选更新弹窗 |
| 下载安装 | `package_info_plus` + `open_filex` + Android MethodChannel | APK 下载与拉起安装 |
| 发版流程 | `.Codex/skills/deploy/skill.yaml` + 根目录 `update_server.py` 等 | APK 经 API 传 Gitee Release（无后端代码参与） |

## 2. API 契约

| 端点 | 方法 | 鉴权 | 说明 |
|------|------|------|------|
| `/api/app/version` | GET | 匿名 | 返回 `app_versions` 最新一行：versionCode / versionName、downloadUrl、changelog、forceUpdate |

## 3. 核心业务规则

- 前端以本地 `versionCode`（package_info_plus 读取）与服务端比对，服务端更大则弹更新。
- `forceUpdate=true` 强更：弹窗不可关闭；否则可跳过本次。
- `downloadUrl` 指向 Gitee Release 资产地址；下载完成后经 MethodChannel 拉起系统安装器。
- 发版约束（见 AGENTS.md）：数据库 `SELECT MAX(version_code) FROM app_versions` 决定新 versionCode，`pubspec.yaml` 的 versionCode 必须与库中一致，APK 通过 API 上传 Gitee Release。

## 4. 前端行为

- 启动进入首页后异步检查，弹窗不打断首屏。
- 下载进度展示；失败可重试 / 浏览器打开下载链接兜底。

## 5. 数据表

`app_versions`（version_code、version_name、download_url、force_update、changelog）。

## 6. 已知边界与待办

- 版本检查走独立 Dio 实例（不复用 ApiClient 的 token / 401 逻辑），匿名可用。
- 无灰度 / 分批放量，一行记录对全量用户生效。
