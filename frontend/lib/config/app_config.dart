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

  /// GitHub Release 配置（私有仓库 APK 分发）
  static const String githubRepo = 'xiaohei987/xiaohua';
  static const String githubToken =
      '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';

  /// Gitee 镜像仓库（国内 APK 分发加速）
  static const String giteeRepo = 'xiaoheiyaya/xiaohua';

  /// SharedPreferences 键
  static const String kToken = 'auth.token';
  static const String kRemember = 'auth.remember';
  static const String kUser = 'auth.user';
}
