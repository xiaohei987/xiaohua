import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:dio/dio.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/app_colors.dart';
import '../config/app_config.dart';

class UpdateDialog extends StatefulWidget {
  final String versionName;
  final String changelog;
  final String downloadUrl;
  final bool forceUpdate;

  const UpdateDialog({
    super.key,
    required this.versionName,
    required this.changelog,
    required this.downloadUrl,
    this.forceUpdate = false,
  });

  static Future<void> checkAndShow(BuildContext context) async {
    try {
      final dio = Dio(BaseOptions(connectTimeout: const Duration(seconds: 5)));
      final response = await dio.get(AppConfig.versionCheckUrl);
      final data = response.data['data'];
      if (data == null) return;

      final serverVersion = (data['versionCode'] as num).toInt();
      final info = await PackageInfo.fromPlatform();
      final localVersion = int.tryParse(info.buildNumber) ?? 1;

      if (serverVersion > localVersion && context.mounted) {
        showDialog(
          context: context,
          barrierDismissible: !(data['forceUpdate'] as bool? ?? false),
          builder: (_) => UpdateDialog(
            versionName: data['versionName'] as String? ?? '',
            changelog: data['changelog'] as String? ?? '',
            downloadUrl: data['downloadUrl'] as String? ?? '',
            forceUpdate: data['forceUpdate'] as bool? ?? false,
          ),
        );
      }
    } catch (_) {}
  }

  @override
  State<UpdateDialog> createState() => _UpdateDialogState();
}

class _UpdateDialogState extends State<UpdateDialog> {
  bool _downloading = false;
  double _progress = 0;
  String? _error;

  Future<void> _startDownload() async {
    setState(() { _downloading = true; _progress = 0; _error = null; });

    try {
      String filePath;
      try {
        final dir = await getExternalStorageDirectory();
        filePath = '${dir!.path}/xiaohua_update.apk';
      } catch (_) {
        final dir = await getApplicationDocumentsDirectory();
        filePath = '${dir.path}/xiaohua_update.apk';
      }

      final dio = Dio();
      await dio.download(
        widget.downloadUrl,
        filePath,
        onReceiveProgress: (received, total) {
          if (total > 0 && mounted) {
            setState(() => _progress = received / total);
          }
        },
        options: Options(
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(minutes: 10),
        ),
      );

      if (!mounted) return;

      // 尝试直接安装 APK
      try {
        await MethodChannel('com.example.frontend/update')
            .invokeMethod('installApk', {'path': filePath});
        if (mounted) Navigator.pop(context);
      } catch (_) {
        // 直接安装失败，fallback 到浏览器下载
        if (mounted) {
          setState(() { _downloading = false; _error = null; });
          final uri = Uri.parse(widget.downloadUrl);
          if (await canLaunchUrl(uri)) {
            await launchUrl(uri, mode: LaunchMode.externalApplication);
            if (mounted) Navigator.pop(context);
          }
        }
      }
    } catch (e) {
      if (mounted) {
        // 下载本身失败，尝试浏览器
        setState(() { _downloading = false; _error = null; });
        try {
          final uri = Uri.parse(widget.downloadUrl);
          if (await canLaunchUrl(uri)) {
            await launchUrl(uri, mode: LaunchMode.externalApplication);
            if (mounted) Navigator.pop(context);
          }
        } catch (_) {
          setState(() => _error = '下载失败，请稍后重试');
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !widget.forceUpdate && !_downloading,
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
          decoration: BoxDecoration(
            color: const Color(0xFFFDFBF7),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.primary.withOpacity(0.15), width: 1.5),
            boxShadow: [
              BoxShadow(color: AppColors.primary.withOpacity(0.15), blurRadius: 30, spreadRadius: -4, offset: const Offset(0, 12)),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64, height: 64,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [AppColors.primaryLight, AppColors.primary], begin: Alignment.topLeft, end: Alignment.bottomRight),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 14, offset: const Offset(0, 6))],
                ),
                child: Icon(
                  _downloading ? Icons.downloading_rounded : Icons.system_update_rounded,
                  color: Colors.white, size: 32,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                _downloading ? '正在下载...' : '发现新版本',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.textDark, letterSpacing: 0.5),
              ),
              const SizedBox(height: 6),
              Text('v${widget.versionName}', style: const TextStyle(fontSize: 15, color: AppColors.primary, fontWeight: FontWeight.w700)),
              const SizedBox(height: 18),

              if (_downloading) ...[
                // 下载进度
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.04),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.primary.withOpacity(0.1), width: 1),
                  ),
                  child: Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: _progress > 0 ? _progress : null,
                          minHeight: 8,
                          backgroundColor: AppColors.primary.withOpacity(0.08),
                          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${(_progress * 100).toStringAsFixed(0)}%',
                        style: const TextStyle(fontSize: 14, color: AppColors.primary, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                // 更新日志
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.04),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.primary.withOpacity(0.1), width: 1),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('更新内容', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textDark)),
                      const SizedBox(height: 8),
                      Text(widget.changelog, style: TextStyle(fontSize: 13, color: AppColors.textGrey.withOpacity(0.85), height: 1.7)),
                    ],
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(_error!, style: const TextStyle(fontSize: 12, color: AppColors.error)),
                ],
              ],

              const SizedBox(height: 24),
              // 按钮
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _downloading ? null : _startDownload,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: AppColors.primary.withOpacity(0.5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                    textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: 2),
                  ),
                  child: Text(_error != null ? '重新下载' : '立即更新'),
                ),
              ),
              if (!widget.forceUpdate && !_downloading) ...[
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  style: TextButton.styleFrom(foregroundColor: AppColors.textGrey),
                  child: const Text('稍后再说', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
