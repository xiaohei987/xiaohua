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

  /// 从 GitHub Release 检查更新，但下载地址替换为 Gitee 镜像
  Future<AppUpdateInfo?> checkUpdate() async {
    try {
      final response = await _dio.get(
        'https://api.github.com/repos/${AppConfig.githubRepo}/releases/latest',
        options: Options(headers: {
          'Authorization': 'Bearer ${AppConfig.githubToken}',
          'Accept': 'application/vnd.github+json',
        }),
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

        // 优先使用 Gitee 镜像下载
        final giteeUrl =
            'https://gitee.com/${AppConfig.giteeRepo}/releases/download/$tag/$apkName';

        return AppUpdateInfo(
          versionCode: versionCode,
          versionName: versionName,
          downloadUrl: giteeUrl,
          changelog: data['body'] ?? '',
          forceUpdate: true,
        );
      }
    } catch (e) {
      debugPrint('AppUpdateService: 检查更新失败 - $e');
    }
    return null;
  }

  /// 下载 APK，优先 Gitee 镜像，失败回退 GitHub CDN
  Future<String> downloadApk(
    String url, {
    void Function(double progress)? onProgress,
  }) async {
    // Gitee 直链下载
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

    // Dio 前台下载
    return _foregroundDownload(url, onProgress: onProgress);
  }

  Future<String> _foregroundDownload(
    String url, {
    void Function(double progress)? onProgress,
  }) async {
    final dir = await getTemporaryDirectory();
    final filePath = '${dir.path}/xiaohua.apk';

    final headers = <String, String>{};
    if (url.contains('api.github.com')) {
      headers['Authorization'] = 'Bearer ${AppConfig.githubToken}';
      headers['Accept'] = 'application/octet-stream';
    }

    await _dio.download(
      url,
      filePath,
      options: Options(
        headers: headers,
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
