import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

/// 倍速切换按钮：在 0.75 / 1.0 / 1.25 / 1.5 / 2.0 间循环切换。
/// 磨砂胶囊样式，与画面上的圆形控制按钮同层浮于视频之上。
/// 播放页与全屏页共用（controller 共享，倍速对其全局生效）。
class PlaybackSpeedButton extends StatelessWidget {
  final VideoPlayerController controller;
  final double speed;
  final ValueChanged<double> onChanged;

  const PlaybackSpeedButton({
    super.key,
    required this.controller,
    required this.speed,
    required this.onChanged,
  });

  static const List<double> speeds = [0.75, 1.0, 1.25, 1.5, 2.0];

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(6),
      child: Tooltip(
        message: '播放倍速',
        child: Material(
          color: Colors.black38,
          borderRadius: BorderRadius.circular(999),
          child: InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: () {
              final index = speeds.indexOf(speed);
              final next = speeds[(index + 1) % speeds.length];
              controller.setPlaybackSpeed(next);
              onChanged(next);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: Colors.white.withOpacity(0.15)),
              ),
              child: Text(
                '${speed.toString().replaceAll('.0', '')}x',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
