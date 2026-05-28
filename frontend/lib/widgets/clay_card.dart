import 'package:flutter/material.dart';
import '../config/app_colors.dart';

/// Claymorphism 风格卡片组件。
///
/// 双层阴影（外投影 + 内高光）模拟柔和 3D 凸起感。
/// 传入 [onTap] 时自动包裹按压缩放动画。
class ClayCard extends StatefulWidget {
  final Widget child;
  final Color color;
  final Color shadowColor;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final double? width;
  final double? height;

  const ClayCard({
    super.key,
    required this.child,
    this.color = Colors.white,
    this.shadowColor = AppColors.shadowOuter,
    this.borderRadius = 22,
    this.padding = const EdgeInsets.all(20),
    this.onTap,
    this.width,
    this.height,
  });

  @override
  State<ClayCard> createState() => _ClayCardState();
}

class _ClayCardState extends State<ClayCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isPressable = widget.onTap != null;

    return GestureDetector(
      onTapDown:
          isPressable ? (_) => setState(() => _pressed = true) : null,
      onTapCancel:
          isPressable ? () => setState(() => _pressed = false) : null,
      onTapUp:
          isPressable
              ? (_) {
                setState(() => _pressed = false);
                widget.onTap!();
              }
              : null,
      child: AnimatedScale(
        duration: const Duration(milliseconds: 120),
        scale: _pressed ? 0.97 : 1.0,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: widget.width,
          height: widget.height,
          padding: widget.padding,
          decoration: BoxDecoration(
            color: widget.color,
            borderRadius: BorderRadius.circular(widget.borderRadius),
            border: Border.all(
              color: Colors.white.withOpacity(0.6),
              width: 1.5,
            ),
            boxShadow: [
              // 外层投影
              BoxShadow(
                color: widget.shadowColor,
                blurRadius: _pressed ? 6 : 20,
                offset: Offset(0, _pressed ? 3 : 10),
              ),
              // 内层高光（通过叠加实现粘土凸起感）
              BoxShadow(
                color: AppColors.innerHighlight,
                blurRadius: 2,
                offset: const Offset(0, -1),
              ),
            ],
          ),
          child: widget.child,
        ),
      ),
    );
  }
}
