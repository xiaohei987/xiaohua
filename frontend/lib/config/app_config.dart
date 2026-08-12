/// 应用全局配置
class AppConfig {
  AppConfig._();

  /// 后端 API 根地址
  ///
  /// ⚠️ 本地调试（含 Android 模拟器）一律保持 `http://localhost:8080/api`：
  ///   - Android 模拟器内的 localhost 本来指向模拟器自己，但 F5 时由
  ///     .vscode/tasks.json 的「adb: 端口转发」任务自动执行
  ///     `adb reverse tcp:8080 tcp:8080`，把模拟器内 localhost:8080 桥接到本机 8080。
  ///   - **不要改成 `10.0.2.2`**：本机 pixel6 模拟器的 10.0.2.2 虚拟路由已损坏
  ///     （Network is unreachable）。
  ///   - **不要改成云端地址做本地调试**：本机代码改动不会生效。
  ///   - 真机测试（同一局域网）：`http://你电脑IP:8080/api`
  /// 发布 APK 前才改回云端：构建时临时填真实地址，构建后立即 `git checkout` 恢复
  /// localhost —— ⚠️ 永远不要把真实服务器 IP 写进注释或代码（会随 git 推送到公开仓库）。
  /// 域名（DNS 配置后）：`https://www.xiaohuabuxiban.cloud/api`
  static const String apiBase = 'https://www.xiaohuabuxiban.cloud/api';

  /// 版本检查接口地址（与 apiBase 同一后端：本地用 localhost，发布用云端）
  /// 本地测试（含 Android 模拟器）：`http://localhost:8080/api/app/version`
  /// 发布 APK 前：构建时临时改成云端 `/api/app/version`，构建后立即恢复（勿写死真实 IP）
  static const String versionCheckUrl = 'https://www.xiaohuabuxiban.cloud/api/app/version';

  /// SharedPreferences 键
  static const String kToken = 'auth.token';
  static const String kRemember = 'auth.remember';
  static const String kUser = 'auth.user';
}
