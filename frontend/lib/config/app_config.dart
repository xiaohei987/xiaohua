import 'package:flutter/foundation.dart';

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
  /// Debug builds keep the adb-reverse endpoint. Release builds default to the
  /// production HTTPS endpoint, while API_BASE_URL can still override either
  /// value in CI or an environment-specific build.
  static const String apiBase = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: kReleaseMode
        ? 'https://www.xiaohuabuxiban.cloud/api'
        : 'http://localhost:8080/api',
  );

  /// Keep the version check endpoint consistent with apiBase by default.
  static const String versionCheckUrl = String.fromEnvironment(
    'VERSION_CHECK_URL',
    defaultValue: kReleaseMode
        ? 'https://www.xiaohuabuxiban.cloud/api/app/version'
        : 'http://localhost:8080/api/app/version',
  );

  /// SharedPreferences 键
  static const String kToken = 'auth.token';
  static const String kRemember = 'auth.remember';
  static const String kUser = 'auth.user';
}
