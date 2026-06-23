import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:open_filex/open_filex.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

import '../config/app_config.dart';

class AppUpdateInfo {
  final int versionCode;
  final String versionName;
  final String downloadUrl;
  final String changelog;
  final bool forceUpdate;

  AppUpdateInfo({
    required this.versionCode,
    required this.versionName,
    required this.downloadUrl,
    required this.changelog,
    required this.forceUpdate,
  });
}

class AppUpdateService {
  static final AppUpdateService _instance = AppUpdateService._();
  factory AppUpdateService() => _instance;
  static AppUpdateService get I => _instance;
  AppUpdateService._();

  final Dio _dio = Dio();
  static const _channel = MethodChannel('com.example.frontend/update');

  bool _dialogShowing = false;
  bool get dialogShowing => _dialogShowing;
  set dialogShowing(bool v) => _dialogShowing = v;

  Future<int> getCurrentVersionCode() async {
    final info = await PackageInfo.fromPlatform();
    final buildNumber = int.tryParse(info.buildNumber);
    if (buildNumber != null && buildNumber > 0) return buildNumber;
    return 1;
  }

  /// 检查更新：优先服务器 API，失败时降级 Gitee Release
  Future<AppUpdateInfo?> checkUpdate() async {
    // 1. 优先服务器 API（app_versions 表）
    final serverInfo = await _checkFromServer();
    if (serverInfo != null) return serverInfo;

    // 2. 服务器失败时降级到 Gitee Release
    final giteeInfo = await _checkFromGitee();
    if (giteeInfo != null) return giteeInfo;

    return null;
  }

  /// 从服务器 API 检查更新（读 app_versions 表）
  Future<AppUpdateInfo?> _checkFromServer() async {
    try {
      final response = await _dio.get(
        '${AppConfig.apiBase}/app/version',
        options: Options(receiveTimeout: const Duration(seconds: 5)),
      );
      final data = response.data;
      if (data == null || data['code'] != 200) return null;
      final versionData = data['data'];
      if (versionData == null) return null;

      final serverVersion = (versionData['versionCode'] as num).toInt();
      final currentCode = await getCurrentVersionCode();
      if (serverVersion > currentCode) {
        return AppUpdateInfo(
          versionCode: serverVersion,
          versionName: versionData['versionName'] as String? ?? '',
          downloadUrl: versionData['downloadUrl'] as String? ?? '',
          changelog: versionData['changelog'] as String? ?? '',
          forceUpdate: versionData['forceUpdate'] as bool? ?? false,
        );
      }
    } catch (e) {
      debugPrint('AppUpdateService: 服务器检查更新失败，尝试 Gitee - $e');
    }
    return null;
  }

  /// 从 Gitee Release 检查更新（兜底）
  Future<AppUpdateInfo?> _checkFromGitee() async {
    try {
      final response = await _dio.get(
        'https://gitee.com/api/v5/repos/xiaoheiyaya/xiaohua/releases/latest',
        options: Options(receiveTimeout: const Duration(seconds: 10)),
      );

      final data = response.data;
      if (data is! Map) return null;

      final tag = (data['tag_name'] ?? '') as String;
      if (!tag.startsWith('v')) return null;
      final tagBody = tag.substring(1);
      final plusIdx = tagBody.indexOf('+');
      final versionName = plusIdx >= 0 ? tagBody.substring(0, plusIdx) : tagBody;
      final versionCode =
          plusIdx >= 0 ? int.tryParse(tagBody.substring(plusIdx + 1)) ?? 0 : 0;

      final currentCode = await getCurrentVersionCode();
      if (versionCode > currentCode) {
        final assets = data['assets'] as List? ?? [];
        String apkName = '';
        for (final asset in assets) {
          final name = (asset['name'] ?? '') as String;
          if (name.endsWith('.apk')) {
            apkName = name;
            break;
          }
        }
        if (apkName.isEmpty) return null;

        return AppUpdateInfo(
          versionCode: versionCode,
          versionName: versionName,
          downloadUrl:
              'https://gitee.com/xiaoheiyaya/xiaohua/releases/download/$tag/$apkName',
          changelog: data['body'] ?? '',
          forceUpdate: true,
        );
      }
    } catch (e) {
      debugPrint('AppUpdateService: Gitee 检查更新失败 - $e');
    }
    return null;
  }

  /// 下载 APK
  Future<String> downloadApk(
    String url, {
    void Function(double progress)? onProgress,
  }) async {
    if (Platform.isAndroid) {
      try {
        final id = await _channel.invokeMethod<int>('enqueueDownload', {
          'url': url,
          'fileName': 'xiaohua.apk',
        });
        if (id != null && id > 0) return id.toString();
      } catch (e) {
        debugPrint('AppUpdateService: 系统下载失败，尝试 Dio - $e');
      }
    }

    return _foregroundDownload(url, onProgress: onProgress);
  }

  Future<String> _foregroundDownload(
    String url, {
    void Function(double progress)? onProgress,
  }) async {
    final dir = await getTemporaryDirectory();
    final filePath = '${dir.path}/xiaohua.apk';

    await _dio.download(
      url,
      filePath,
      options: Options(
        receiveTimeout: const Duration(minutes: 30),
        sendTimeout: const Duration(minutes: 5),
      ),
      onReceiveProgress: (received, total) {
        if (total > 0 && onProgress != null) {
          onProgress(received / total);
        }
      },
    );

    return filePath;
  }

  Future<void> installApk(String filePath) async {
    await OpenFilex.open(
      filePath,
      type: 'application/vnd.android.package-archive',
    );
  }
}
