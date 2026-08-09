import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../data/recite/recite_point_source_images.dart';
import '../data/recite/recite_question_images.dart';

/// Displays the matching source-material crop above a recitation point.
///
/// Source crops exclude page headers, promotional banners, footers and empty
/// margins. The older extracted-figure map remains as a safe fallback.
class ReciteQuestionImages extends StatelessWidget {
  final String subject;
  final int sequence;
  final Color accentColor;

  const ReciteQuestionImages({
    super.key,
    required this.subject,
    required this.sequence,
    required this.accentColor,
  });

  List<String> get _paths {
    final sourcePaths =
        recitePointSourceImagePaths[subject]?[sequence] ?? const <String>[];
    if (sourcePaths.isNotEmpty) return sourcePaths;
    return reciteQuestionImagePaths[subject]?[sequence] ?? const <String>[];
  }

  String _urlFor(String path) {
    const apiBase = AppConfig.apiBase;
    final serverRoot = apiBase.endsWith('/api')
        ? apiBase.substring(0, apiBase.length - 4)
        : apiBase;
    return '$serverRoot/$path';
  }

  @override
  Widget build(BuildContext context) {
    final paths = _paths;
    if (paths.isEmpty) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.fromLTRB(10, 9, 10, 10),
      decoration: BoxDecoration(
        color: accentColor.withOpacity(0.045),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accentColor.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.menu_book_outlined, size: 18, color: accentColor),
              const SizedBox(width: 6),
              Text(
                paths.length == 1 ? '原资料知识点' : '原资料知识点 · ${paths.length} 张',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: accentColor,
                ),
              ),
              const Spacer(),
              const Text(
                '点击放大',
                style: TextStyle(fontSize: 11, color: Color(0xFF5F6368)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (int index = 0; index < paths.length; index++) ...[
            if (index > 0) const SizedBox(height: 8),
            _QuestionImage(
              url: _urlFor(paths[index]),
              semanticLabel: '第 $sequence 个复习知识点的原资料图文 ${index + 1}',
              accentColor: accentColor,
            ),
          ],
        ],
      ),
    );
  }
}

class _QuestionImage extends StatelessWidget {
  final String url;
  final String semanticLabel;
  final Color accentColor;

  const _QuestionImage({
    required this.url,
    required this.semanticLabel,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      image: true,
      label: '$semanticLabel，点击可放大查看',
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _showPreview(context),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: double.infinity,
              minHeight: 72,
              maxHeight: 420,
            ),
            child: Image.network(
              url,
              width: double.infinity,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.medium,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return SizedBox(
                  height: 120,
                  child: Center(
                    child: SizedBox(
                      width: 26,
                      height: 26,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: accentColor,
                        value: progress.expectedTotalBytes == null
                            ? null
                            : progress.cumulativeBytesLoaded /
                                progress.expectedTotalBytes!,
                      ),
                    ),
                  ),
                );
              },
              errorBuilder: (context, error, stackTrace) => SizedBox(
                height: 120,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.broken_image_outlined,
                        size: 34,
                        color: accentColor.withOpacity(0.55),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        '原资料图片暂时无法加载',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF5F6368),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showPreview(BuildContext context) {
    return showDialog<void>(
      context: context,
      barrierColor: Colors.black87,
      builder: (dialogContext) => Dialog.fullscreen(
        backgroundColor: const Color(0xFF121212),
        child: SafeArea(
          child: Stack(
            children: [
              Positioned.fill(
                child: Semantics(
                  image: true,
                  label: semanticLabel,
                  child: InteractiveViewer(
                    minScale: 0.8,
                    maxScale: 5,
                    child: Center(
                      child: Image.network(
                        url,
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.high,
                        loadingBuilder: (context, child, progress) {
                          if (progress == null) return child;
                          return CircularProgressIndicator(color: accentColor);
                        },
                        errorBuilder: (context, error, stackTrace) =>
                            const Text(
                          '原资料图片暂时无法加载',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: Semantics(
                  button: true,
                  label: '关闭图片预览',
                  child: IconButton.filled(
                    tooltip: '关闭',
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    icon: const Icon(Icons.close_rounded),
                    style: IconButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      backgroundColor: Colors.black54,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
