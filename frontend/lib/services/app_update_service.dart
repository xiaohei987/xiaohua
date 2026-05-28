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

  /// 是否已有更新弹窗正在显示
  bool _dialogShowing = false;
  bool get dialogShowing => _dialogShowing;
  set dialogShowing(bool v) => _dialogShowing = v;

  /// 获取当前 APP 版本号
  Future<int> getCurrentVersionCode() async {
    final info = await PackageInfo.fromPlatform();
    final buildNumber = int.tryParse(info.buildNumber);
    if (buildNumber != null && buildNumber > 0) return buildNumber;
    return 1;
  }

  /// 从 GitHub Release 检查更新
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

      // Parse version from tag: "v1.0.28+29" -> versionName "1.0.28", versionCode 29
      final tag = (data['tag_name'] ?? '') as String;
      if (!tag.startsWith('v')) return null;
      final tagBody = tag.substring(1);
      final plusIdx = tagBody.indexOf('+');
      final versionName = plusIdx >= 0 ? tagBody.substring(0, plusIdx) : tagBody;
      final versionCode =
          plusIdx >= 0 ? int.tryParse(tagBody.substring(plusIdx + 1)) ?? 0 : 0;

      final currentCode = await getCurrentVersionCode();
      if (versionCode > currentCode) {
        // Find APK asset download URL
        final assets = data['assets'] as List? ?? [];
        String downloadUrl = '';
        for (final asset in assets) {
          final name = (asset['name'] ?? '') as String;
          if (name.endsWith('.apk')) {
            // 优先使用 url（API endpoint），次选 browser_download_url
            downloadUrl = (asset['url'] ?? '') as String;
            if (downloadUrl.isEmpty) {
              downloadUrl = (asset['browser_download_url'] ?? '') as String;
            }
            break;
          }
        }
        if (downloadUrl.isEmpty) return null;

        return AppUpdateInfo(
          versionCode: versionCode,
          versionName: versionName,
          downloadUrl: downloadUrl,
          changelog: data['body'] ?? '',
          forceUpdate: true,
        );
      }
    } catch (e) {
      debugPrint('AppUpdateService: 检查更新失败 - $e');
    }
    return null;
  }

  /// 下载 APK，Android 优先使用系统 DownloadManager 后台下载
  Future<String> downloadApk(
    String url, {
    void Function(double progress)? onProgress,
  }) async {
    if (Platform.isAndroid) {
      // 尝试解析可直接下载的 CDN URL
      final cdnUrl = await _resolveCdnUrl(url);
      if (cdnUrl != null) {
        try {
          final id = await _channel.invokeMethod<int>('enqueueDownload', {
            'url': cdnUrl,
            'fileName': 'xiaohua.apk',
          });
          if (id != null && id > 0) return id.toString();
        } catch (e) {
          debugPrint('AppUpdateService: 后台下载失败，降级前台 - $e');
        }
      }
    }
    return _githubDownload(url, onProgress: onProgress);
  }

  /// 解析 GitHub asset URL 为 CDN 签名 URL（302 重定向地址）
  Future<String?> _resolveCdnUrl(String assetUrl) async {
    // 如果已经是 CDN URL，直接返回
    if (assetUrl.contains('objects.githubusercontent.com') ||
        assetUrl.contains('github-releases.githubusercontent.com') ||
        assetUrl.contains('productionfilesossa')) {
      return assetUrl;
    }

    HttpClient? client;
    try {
      client = HttpClient();
      final request = await client.getUrl(Uri.parse(assetUrl));
      request.followRedirects = false;
      request.headers.set('Authorization', 'Bearer ${AppConfig.githubToken}');
      request.headers.set('Accept', 'application/octet-stream');
      final response = await request.close();
      await response.drain();
      if (response.statusCode == 302) {
        return response.headers.value('location');
      }
      // 某些情况下可能是 301
      if (response.statusCode == 301) {
        return response.headers.value('location');
      }
    } catch (e) {
      debugPrint('AppUpdateService: resolveCdnUrl 失败 - $e');
    } finally {
      client?.close();
    }
    return null;
  }

  /// GitHub Release 需要带 Authorization header 下载
  Future<String> _githubDownload(
    String assetUrl, {
    void Function(double progress)? onProgress,
  }) async {
    final dir = await getTemporaryDirectory();
    final filePath = '${dir.path}/xiaohua.apk';

    await _dio.download(
      assetUrl,
      filePath,
      options: Options(
        headers: {
          'Authorization': 'Bearer ${AppConfig.githubToken}',
          'Accept': 'application/octet-stream',
        },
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

  /// 打开 APK 文件，触发系统安装
  Future<void> installApk(String filePath) async {
    await OpenFilex.open(
      filePath,
      type: 'application/vnd.android.package-archive',
    );
  }
}
