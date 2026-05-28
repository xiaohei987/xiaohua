import 'package:flutter/material.dart';

import '../config/app_colors.dart';

/// 圆形 logo + 应用名 + slogan
/// - 外圈柔光环
/// - 内层 white 描边
/// - 标题加渐变
class BrandLogo extends StatelessWidget {
  final double logoSize;
  final bool showSlogan;
  const BrandLogo({super.key, this.logoSize = 96, this.showSlogan = true});

  @override
  Widget build(BuildContext context) {
    final ringSize = logoSize + 16;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // logo + 双层光环
        Container(
          width: ringSize,
          height: ringSize,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                AppColors.primary.withOpacity(0.18),
                AppColors.primary.withOpacity(0.0),
              ],
              stops: const [0.55, 1.0],
            ),
          ),
          child: Container(
            width: logoSize,
            height: logoSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.40),
                  blurRadius: 22,
                  offset: const Offset(0, 10),
                ),
                BoxShadow(
                  color: Colors.white.withOpacity(0.6),
                  blurRadius: 6,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Image.asset('assets/logo.png', fit: BoxFit.cover),
          ),
        ),
        const SizedBox(height: 16),
        ShaderMask(
          shaderCallback: (rect) => const LinearGradient(
            colors: [AppColors.secondary, Color(0xFF5A7B5D)],
          ).createShader(rect),
          child: const Text(
            '小桦补习班',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: 2.0,
            ),
          ),
        ),
        if (showSlogan) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.10),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              '开启学习之旅',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.warning,
                fontWeight: FontWeight.w500,
                letterSpacing: 1.0,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
