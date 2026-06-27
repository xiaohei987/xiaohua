/// 应用全局配置
class AppConfig {
  AppConfig._();

  /// 后端 API 根地址
  ///
  /// 本地测试（Android 模拟器）：`http://10.0.2.2:8080/api`
  /// 本地测试（Windows/Web）：`http://localhost:8080/api`
  /// 真机测试（同一局域网）：`http://你电脑IP:8080/api`
  /// 生产服务器：`http://your-server-ip/api`
  /// 域名（DNS 配置后）：`https://www.xiaohuabuxiban.cloud/api`
  static const String apiBase = 'http://10.0.2.2:8080/api';

  /// 版本检查接口地址
  /// 本地测试（Android 模拟器）：`http://10.0.2.2:8080/api/app/version`
  /// 本地测试（Windows/Web）：`http://localhost:8080/api/app/version`
  /// 生产服务器：`http://your-server-ip/api/app/version`
  static const String versionCheckUrl = 'http://10.0.2.2:8080/api/app/version';

  /// SharedPreferences 键
  static const String kToken = 'auth.token';
  static const String kRemember = 'auth.remember';
  static const String kUser = 'auth.user';
}
