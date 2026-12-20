import 'package:flutter/material.dart';

import '../config/app_colors.dart';

/// 视频暂停时的半透明遮罩与中央黏土风播放按钮。
/// 播放页与全屏页共用。
class VideoPauseOverlay extends StatelessWidget {
  const VideoPauseOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    // 纯装饰层：Container(color:) 渲染为 ColoredBox，对命中测试是 opaque，
    // 会吞掉整片点击导致暂停后无法恢复播放；必须放行点击给下层画面手势
    return IgnorePointer(
      child: Container(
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
      ),
    );
  }
}
