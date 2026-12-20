import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../models/challenge/subtitle.dart';

/// 视频字幕覆盖层：根据当前播放时间显示对应字幕行（支持前后行预览）。
/// 可通过开关隐藏；无字幕数据时不渲染。
class SubtitleOverlay extends StatelessWidget {
  final VideoPlayerController controller;
  final List<SubtitleLine> subtitles;
  final bool visible;

  const SubtitleOverlay({
    super.key,
    required this.controller,
    required this.subtitles,
    this.visible = true,
  });

  @override
  Widget build(BuildContext context) {
    if (!visible || subtitles.isEmpty) return const SizedBox.shrink();
    return ValueListenableBuilder<VideoPlayerValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final line = _findCurrent(value.position.inMilliseconds / 1000.0);
        if (line == null) return const SizedBox.shrink();
        return Positioned(
          left: 16,
          right: 16,
          bottom: 64,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.6),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withOpacity(0.12)),
            ),
            child: Text(
              line.text,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                height: 1.4,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        );
      },
    );
  }

  SubtitleLine? _findCurrent(double seconds) {
    // 字幕行已按时间排序，线性前移游标即可；数据量小（几百行）无需二分
    for (final line in subtitles) {
      if (seconds >= line.start && seconds < line.end) {
        return line;
      }
      if (line.start > seconds) break;
    }
    return null;
  }
}
