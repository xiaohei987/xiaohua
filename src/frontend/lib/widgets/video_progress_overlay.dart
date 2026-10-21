import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../config/app_colors.dart';

/// 视频底部进度覆盖层。
/// 首次模式（reviewMode=false）显示时间文本与渐变观看进度条（禁拖动）；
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
              trackHeight: 5,
              thumbShape: RoundSliderThumbShape(enabledThumbRadius: 7),
              overlayShape: RoundSliderOverlayShape(overlayRadius: 14),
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
          Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: Text(timeText,
                style: const TextStyle(
                    color: Colors.white, fontSize: 11, letterSpacing: 0.3)),
          ),
        ],
      );
    }
    // 首次观看：文本 + 不可拖动的渐变进度条，让观看进度可视化
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Text(timeText,
                style: const TextStyle(
                    color: Colors.white, fontSize: 11, letterSpacing: 0.3)),
            const Spacer(),
            const Text('首次观看 · 进度条不可拖动',
                style: TextStyle(color: Colors.white70, fontSize: 10)),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          height: 4,
          decoration: BoxDecoration(
            color: Colors.white24,
            borderRadius: BorderRadius.circular(2),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: percent == 0 ? 0.001 : percent,
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primaryLight, AppColors.primary],
                ),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ),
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
