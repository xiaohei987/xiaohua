import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../config/app_colors.dart';

class AppUpdateDialog extends StatefulWidget {
  final String versionName;
  final String changelog;
  final bool forceUpdate;
  final Future<String> Function(void Function(double) onProgress) onDownload;
  final Future<void> Function(String filePath) onInstall;

  const AppUpdateDialog({
    super.key,
    required this.versionName,
    required this.changelog,
    required this.forceUpdate,
    required this.onDownload,
    required this.onInstall,
  });

  @override
  State<AppUpdateDialog> createState() => _AppUpdateDialogState();
}

class _AppUpdateDialogState extends State<AppUpdateDialog> {
  bool _downloading = false;
  bool _backgroundStarted = false;
  double _progress = 0;
  String? _error;
  Timer? _pollTimer;
  static const _channel = MethodChannel('com.example.frontend/update');

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _startDownload() async {
    setState(() {
      _downloading = true;
      _progress = 0;
      _error = null;
    });

    try {
      final result = await widget.onDownload((progress) {
        // 下载是长操作，期间对话框可能已被关闭（页面退出）
        if (!mounted) return;
        setState(() => _progress = progress);
      });

      // Android 后台下载：结果为 downloadId 字符串
      if (Platform.isAndroid && int.tryParse(result) != null) {
        final downloadId = int.parse(result);
        if (!mounted) return;
        setState(() {
          _backgroundStarted = true;
          _downloading = false;
        });
        _startPolling(downloadId);
      } else {
        // 前台下载完成，直接安装
        await widget.onInstall(result);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _downloading = false;
          _error = '下载失败：$e';
        });
      }
    }
  }

  void _startPolling(int downloadId) {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 2), (timer) async {
      try {
        final status = await _channel.invokeMethod<Map>('getDownloadStatus', {'downloadId': downloadId});
        if (!mounted) { timer.cancel(); return; }

        final state = status?['status'] as String? ?? '';
        final progress = (status?['progress'] as num?)?.toDouble() ?? 0.0;
        setState(() => _progress = progress);

        if (state == 'success') {
          timer.cancel();
          final filePath = status?['filePath'] as String? ?? '';
          if (filePath.isNotEmpty) {
            // 通过原生 MethodChannel 安装，更可靠
            try {
              await _channel.invokeMethod('installApk', {'path': filePath});
            } catch (_) {
              await widget.onInstall(filePath);
            }
          }
        } else if (state == 'failed') {
          timer.cancel();
          setState(() {
            _backgroundStarted = false;
            _error = '后台下载失败，请重试';
          });
        }
      } catch (_) {
        // 轮询异常不中断，下次继续
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // 前台下载进行中也不允许关闭：对话框销毁后下载进度回调会
      // setState after dispose，且安装器会在无对话框的情况下自行弹出
      canPop: !widget.forceUpdate && !_downloading && !_backgroundStarted,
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
              // 顶部图标
              Container(
                width: 64, height: 64,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [AppColors.primaryLight, AppColors.primary], begin: Alignment.topLeft, end: Alignment.bottomRight),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 14, offset: const Offset(0, 6))],
                ),
                child: Icon(
                  _backgroundStarted
                      ? Icons.downloading_rounded
                      : _downloading
                          ? Icons.downloading_rounded
                          : Icons.system_update_rounded,
                  color: Colors.white, size: 32,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                _backgroundStarted
                    ? '后台下载中...'
                    : _downloading
                        ? '正在下载...'
                        : '发现新版本',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.textDark, letterSpacing: 0.5),
              ),
              const SizedBox(height: 6),
              Text('v${widget.versionName}', style: const TextStyle(fontSize: 15, color: AppColors.primary, fontWeight: FontWeight.w700)),
              const SizedBox(height: 18),

              // 下载进度（前台或后台都显示）
              if (_downloading || _backgroundStarted) ...[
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
                        _backgroundStarted && _progress <= 0
                            ? '正在准备下载...'
                            : '${(_progress * 100).toStringAsFixed(0)}%',
                        style: const TextStyle(fontSize: 14, color: AppColors.primary, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
                if (_backgroundStarted) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 16, height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation(Colors.blue.shade700),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '下载完成后将自动弹出安装页面',
                            style: TextStyle(fontSize: 12, color: Colors.blue.shade700, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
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
                  onPressed: _downloading || _backgroundStarted ? null : _startDownload,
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
              if (!widget.forceUpdate && !_downloading && !_backgroundStarted) ...[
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

/// 显示更新弹窗，返回 true 表示用户选择退出
Future<bool> showAppUpdateDialog(
  BuildContext context, {
  required String versionName,
  required String changelog,
  required bool forceUpdate,
  required Future<String> Function(void Function(double) onProgress) onDownload,
  required Future<void> Function(String filePath) onInstall,
}) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AppUpdateDialog(
      versionName: versionName,
      changelog: changelog,
      forceUpdate: forceUpdate,
      onDownload: onDownload,
      onInstall: onInstall,
    ),
  ).then((result) => result ?? false);
}
