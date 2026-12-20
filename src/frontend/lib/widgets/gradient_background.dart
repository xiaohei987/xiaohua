import 'dart:ui';
import 'package:flutter/material.dart';

import '../config/app_colors.dart';

/// 公共暖色渐变背景：奶油底色 + 三枚柔光斑（橙色 / 深绿 / 淡蓝）+ 装饰圆环。
/// 在所有 Auth/Home 页面共用，统一视觉语言。
class GradientBackground extends StatelessWidget {
  final Widget child;
  const GradientBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFFCF6EA),
                Color(0xFFFAF1E0),
                Color(0xFFF3E9D6),
              ],
              stops: [0.0, 0.55, 1.0],
            ),
          ),
        ),
        // 右上角橙色光斑
        Positioned(
          top: -80,
          right: -60,
          child: _Blob(
            size: 260,
            color: AppColors.primary.withOpacity(0.28),
          ),
        ),
        // 左下角深绿光斑
        Positioned(
          bottom: -100,
          left: -80,
          child: _Blob(
            size: 280,
            color: AppColors.secondary.withOpacity(0.18),
          ),
        ),
        // 中右淡蓝光斑（新增，增加层次）
        Positioned(
          top: 200,
          right: 40,
          child: _Blob(
            size: 140,
            color: const Color(0xFFB8D4E3).withOpacity(0.16),
          ),
        ),
        // 左上装饰圆环（claymorphism 点缀）
        Positioned(
          top: 60,
          left: -30,
          child: _DecoRing(size: 50, color: AppColors.primary.withOpacity(0.06)),
        ),
        // 右下装饰圆环
        Positioned(
          bottom: 80,
          right: -15,
          child: _DecoRing(
            size: 36,
            color: AppColors.secondary.withOpacity(0.06),
          ),
        ),
        child,
      ],
    );
  }
}

class _Blob extends StatelessWidget {
  final double size;
  final Color color;
  const _Blob({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return ImageFiltered(
      imageFilter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
        ),
      ),
    );
  }
}

class _DecoRing extends StatelessWidget {
  final double size;
  final Color color;
  const _DecoRing({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 1.2),
      ),
    );
  }
}
