/// 应用全局配置
class AppConfig {
  AppConfig._();

  /// 后端 API 根地址
  ///
  /// 生产服务器：`http://134.175.173.109/api`
  /// 域名（DNS 配置后）：`http://www.xiaohuabuxiban.cloud/api`
  /// Android 模拟器访问宿主机：`http://10.0.2.2:8080/api`
  /// 本地浏览器调试：`http://localhost:8080/api`
  static const String apiBase = 'http://134.175.173.109/api';

  /// SharedPreferences 键
  static const String kToken = 'auth.token';
  static const String kRemember = 'auth.remember';
  static const String kUser = 'auth.user';
}
