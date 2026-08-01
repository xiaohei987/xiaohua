import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

/// 视频底部进度覆盖层。
/// 首次模式（reviewMode=false）只显示进度文本（禁拖动）；
/// 复习模式（reviewMode=true）显示可拖动进度条。
/// 播放页与全屏页共用。
class VideoProgressOverlay extends StatelessWidget {
  final VideoPlayerController controller;
  final bool reviewMode;

  const VideoProgressOverlay({
    super.key,
    required this.controller,
    required this.reviewMode,
  });

  @override
  Widget build(BuildContext context) {
    // 订阅 controller 进度：播放中/拖动 seek 后实时刷新，避免进度条停留在旧值
    return ValueListenableBuilder<VideoPlayerValue>(
      valueListenable: controller,
      builder: (context, value, _) => _buildContent(value),
    );
  }

  Widget _buildContent(VideoPlayerValue value) {
    final position = value.position;
    final duration = value.duration;
    final percent = duration.inMilliseconds > 0
        ? (position.inMilliseconds / duration.inMilliseconds).clamp(0.0, 1.0)
        : 0.0;
    final timeText = '${_fmt(position)} / ${_fmt(duration)}';

    if (reviewMode) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SliderTheme(
            data: const SliderThemeData(
              trackHeight: 4,
              thumbShape: RoundSliderThumbShape(enabledThumbRadius: 6),
              overlayShape: RoundSliderOverlayShape(overlayRadius: 12),
              activeTrackColor: Colors.white,
              inactiveTrackColor: Colors.white24,
              thumbColor: Colors.white,
            ),
            child: Slider(
              value: percent,
              onChanged: (v) {
                controller.seekTo(Duration(
                  milliseconds: (v * controller.value.duration.inMilliseconds).round(),
                ));
              },
            ),
          ),
          Text(timeText, style: const TextStyle(color: Colors.white, fontSize: 11)),
        ],
      );
    }
    return Row(
      children: [
        Text(timeText, style: const TextStyle(color: Colors.white, fontSize: 11)),
        const Spacer(),
        const Text('首次观看 · 进度条不可拖动',
            style: TextStyle(color: Colors.white70, fontSize: 10)),
      ],
    );
  }

  String _fmt(Duration d) {
    final h = d.inHours;
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }
}
