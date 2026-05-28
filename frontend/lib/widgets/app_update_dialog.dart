import 'dart:io';

import 'package:flutter/material.dart';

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

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !widget.forceUpdate && !_backgroundStarted,
      child: Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.system_update,
                size: 56,
                color: Theme.of(context).primaryColor,
              ),
              const SizedBox(height: 16),
              Text(
                '发现新版本 v${widget.versionName}',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              if (widget.changelog.isNotEmpty) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    widget.changelog,
                    style: const TextStyle(fontSize: 14, color: Colors.black87),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              // 非 Android 前台下载进度
              if (_downloading && !_backgroundStarted) ...[
                LinearProgressIndicator(value: _progress),
                const SizedBox(height: 8),
                Text(
                  '下载中... ${(_progress * 100).toInt()}%',
                  style: const TextStyle(fontSize: 13, color: Colors.grey),
                ),
              ],
              // Android 后台下载提示
              if (_backgroundStarted) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.download_done, color: Colors.blue[700], size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '已加入后台下载，请在通知栏查看进度，下载完成后将自动弹出安装',
                          style: TextStyle(fontSize: 13, color: Colors.blue[700]),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (_error != null) ...[
                Text(
                  _error!,
                  style: const TextStyle(color: Colors.red, fontSize: 13),
                ),
              ],
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (!widget.forceUpdate && !_backgroundStarted)
                    TextButton(
                      onPressed: _downloading ? null : () => Navigator.of(context).pop(),
                      child: const Text('暂不更新'),
                    ),
                  if (_backgroundStarted && !widget.forceUpdate)
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('知道了'),
                    ),
                  if (!_backgroundStarted) ...[
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _downloading ? null : _startDownload,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).primaryColor,
                        foregroundColor: Colors.white,
                      ),
                      child: Text(_downloading ? '下载中' : '立即更新'),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _startDownload() async {
    setState(() {
      _downloading = true;
      _error = null;
    });

    try {
      final result = await widget.onDownload((progress) {
        setState(() => _progress = progress);
      });

      // Android 后台下载：结果为 downloadId 字符串
      if (Platform.isAndroid && int.tryParse(result) != null) {
        setState(() {
          _backgroundStarted = true;
          _downloading = false;
        });
        // 非强制更新时自动关闭弹窗
        if (!widget.forceUpdate) {
          Future.delayed(const Duration(seconds: 2), () {
            if (mounted) Navigator.of(context).pop();
          });
        }
      } else {
        // 前台下载完成，直接安装
        await widget.onInstall(result);
      }
    } catch (e) {
      setState(() {
        _downloading = false;
        _error = '下载失败：$e';
      });
    }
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
