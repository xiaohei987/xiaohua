import 'package:flutter/material.dart';
import '../config/app_colors.dart';

/// 可复用的金币显示组件
class CoinDisplay extends StatelessWidget {
  final int coins;
  final double iconSize;
  final double fontSize;
  final Color? color;
  final bool showBackground;

  const CoinDisplay({
    super.key,
    required this.coins,
    this.iconSize = 18,
    this.fontSize = 14,
    this.color,
    this.showBackground = true,
  });

  @override
  Widget build(BuildContext context) {
    final displayColor = color ?? AppColors.warning;
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.monetization_on_rounded,
          size: iconSize,
          color: displayColor,
        ),
        const SizedBox(width: 4),
        Text(
          '$coins',
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
            color: displayColor,
          ),
        ),
      ],
    );

    if (!showBackground) return content;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: displayColor.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: content,
    );
  }
}
