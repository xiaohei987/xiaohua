/// 应用全局配置
class AppConfig {
  AppConfig._();

  /// 后端 API 根地址
  ///
  /// 部署时请替换为实际服务器地址，例如：
  /// 生产服务器：`http://your-server-ip/api`
  /// 域名（DNS 配置后）：`https://www.xiaohuabuxiban.cloud/api`
  /// Android 模拟器访问宿主机：`http://10.0.2.2:8080/api`
  /// 本地浏览器调试：`http://localhost:8080/api`
  static const String apiBase = 'http://your-server-ip/api';

  /// 版本检查接口地址（部署时替换为实际地址）
  static const String versionCheckUrl = 'http://your-server-ip:9100/api/app/version';

  /// SharedPreferences 键
  static const String kToken = 'auth.token';
  static const String kRemember = 'auth.remember';
  static const String kUser = 'auth.user';
}
