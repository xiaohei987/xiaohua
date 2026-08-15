import 'package:flutter/material.dart';

import '../config/app_colors.dart';

/// 视频暂停时的半透明遮罩与中央黏土风播放按钮。
/// 播放页与全屏页共用。
class VideoPauseOverlay extends StatelessWidget {
  const VideoPauseOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black38,
      alignment: Alignment.center,
      child: Container(
        width: 72,
        height: 72,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black54,
              blurRadius: 18,
              offset: Offset(0, 6),
            ),
            BoxShadow(
              color: AppColors.innerHighlight,
              blurRadius: 2,
              offset: Offset(0, -1),
            ),
          ],
        ),
        child: const Icon(Icons.play_arrow, color: AppColors.primary, size: 46),
      ),
    );
  }
}
