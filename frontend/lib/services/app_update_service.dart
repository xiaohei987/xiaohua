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

  factory AppUpdateInfo.fromJson(Map<String, dynamic> json) {
    return AppUpdateInfo(
      versionCode: json['versionCode'] ?? 0,
      versionName: json['versionName'] ?? '',
      downloadUrl: json['downloadUrl'] ?? '',
      changelog: json['changelog'] ?? '',
      forceUpdate: json['forceUpdate'] ?? false,
    );
  }
}

class AppUpdateService {
  static final AppUpdateService _instance = AppUpdateService._();
  factory AppUpdateService() => _instance;
  static AppUpdateService get I => _instance;
  AppUpdateService._();

  final Dio _dio = Dio();
  static const _channel = MethodChannel('com.example.frontend/update');

  /// 获取当前 APP 版本号
  Future<int> getCurrentVersionCode() async {
    final info = await PackageInfo.fromPlatform();
    final buildNumber = int.tryParse(info.buildNumber);
    if (buildNumber != null && buildNumber > 0) return buildNumber;
    return 1;
  }

  /// 检查是否有新版本，返回更新信息或 null
  Future<AppUpdateInfo?> checkUpdate() async {
    try {
      final response = await _dio.get(
        '${AppConfig.apiBase.replaceAll('/api', '')}/version.json',
      );
      final data = response.data;
      if (data is Map && data['code'] == 200 && data['data'] != null) {
        final info = AppUpdateInfo.fromJson(data['data']);
        final currentCode = await getCurrentVersionCode();
        if (info.versionCode > currentCode) {
          return info;
        }
      }
    } catch (e) {
      debugPrint('AppUpdateService: 检查更新失败 - $e');
    }
    return null;
  }

  /// 下载 APK（Android 使用系统后台下载，其他平台用 Dio）
  Future<String> downloadApk(
    String url, {
    void Function(double progress)? onProgress,
  }) async {
    if (Platform.isAndroid) {
      return _backgroundDownload(url);
    }
    return _dioDownload(url, onProgress: onProgress);
  }

  /// 通过系统 DownloadManager 后台下载，返回下载路径
  Future<String> _backgroundDownload(String url) async {
    final downloadId = await _channel.invokeMethod<int>(
      'enqueueDownload',
      {'url': url, 'fileName': 'xiaohua.apk'},
    );
    if (downloadId == null) throw Exception('启动下载失败');
    return downloadId.toString();
  }

  /// 查询下载进度
  Future<Map<String, dynamic>?> getDownloadStatus(int downloadId) async {
    if (!Platform.isAndroid) return null;
    final result = await _channel.invokeMethod<Map>('getDownloadStatus', {
      'downloadId': downloadId,
    });
    return result?.cast<String, dynamic>();
  }

  /// Dio 前台下载（iOS / 非 Android 平台备用）
  Future<String> _dioDownload(
    String url, {
    void Function(double progress)? onProgress,
  }) async {
    final dir = await getExternalStorageDirectory();
    final downloadDir = Directory('${dir!.path}/download');
    if (!await downloadDir.exists()) {
      await downloadDir.create(recursive: true);
    }
    final filePath = '${downloadDir.path}/xiaohua.apk';

    await _dio.download(
      url,
      filePath,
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
