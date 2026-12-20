import 'package:flutter/material.dart';

import '../config/app_colors.dart';

/// 主操作按钮：粘土风格渐变填充 + 内高光 + 按压下沉动画。
class PrimaryButton extends StatefulWidget {
  final String label;
  final bool loading;
  final VoidCallback? onPressed;
  final double height;
  final IconData? icon;

  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.height = 52,
    this.icon,
  });

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final bool disabled = widget.loading || widget.onPressed == null;

    return GestureDetector(
      onTapDown: disabled ? null : (_) => setState(() => _pressed = true),
      onTapCancel: disabled ? null : () => setState(() => _pressed = false),
      onTapUp:
          disabled
              ? null
              : (_) {
                setState(() => _pressed = false);
                widget.onPressed!();
              },
      child: AnimatedScale(
        duration: const Duration(milliseconds: 120),
        scale: _pressed ? 0.97 : 1.0,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: double.infinity,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors:
                  disabled
                      ? [
                        AppColors.primary.withOpacity(0.55),
                        AppColors.primaryDark.withOpacity(0.55),
                      ]
                      : const [
                        AppColors.primaryLight,
                        AppColors.primary,
                        AppColors.primaryDark,
                      ],
            ),
            boxShadow:
                disabled
                    ? []
                    : [
                      // 外层投影（按压时缩小）
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.40),
                        blurRadius: _pressed ? 6 : 18,
                        offset: Offset(0, _pressed ? 2 : 8),
                      ),
                      // 更深投影（按压时合并为单层）
                      if (!_pressed)
                        BoxShadow(
                          color: AppColors.primaryDark.withOpacity(0.15),
                          blurRadius: 4,
                          offset: const Offset(0, 14),
                        ),
                      // 内高光（粘土凸起感）
                      const BoxShadow(
                        color: AppColors.innerHighlight,
                        blurRadius: 1.5,
                        offset: Offset(0, -1),
                      ),
                    ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: null,
              borderRadius: BorderRadius.circular(16),
              child: Center(
                child:
                    widget.loading
                        ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            color: Colors.white,
                          ),
                        )
                        : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (widget.icon != null) ...[
                              Icon(widget.icon, color: Colors.white, size: 20),
                              const SizedBox(width: 8),
                            ],
                            Text(
                              widget.label,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 4,
                              ),
                            ),
                          ],
                        ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
