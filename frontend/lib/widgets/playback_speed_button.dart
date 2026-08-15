import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

/// 倍速切换按钮：在 0.75 / 1.0 / 1.25 / 1.5 / 2.0 间循环切换。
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
      decoration: const BoxDecoration(
        color: Colors.black26,
        shape: BoxShape.circle,
      ),
      child: IconButton(
        icon: Text(
          '${speed.toString().replaceAll('.0', '')}x',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
        tooltip: '播放倍速',
        onPressed: () {
          final index = speeds.indexOf(speed);
          final next = speeds[(index + 1) % speeds.length];
          controller.setPlaybackSpeed(next);
          onChanged(next);
        },
      ),
    );
  }
}
