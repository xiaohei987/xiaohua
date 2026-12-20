import 'package:flutter/material.dart';
import '../../../config/app_colors.dart';
import '../keyboard_controller.dart';

/// 数字键盘 Widget。
///
/// 为数学计算等纯数字输入场景提供紧凑的数字键盘。
/// 支持 0-9、小数点、负号、分数线等数学符号。
///
/// 用法：
/// ```dart
/// XiaohuaKeyboard(
///   controller: keyboardController,
///   builder: (ctx, ctrl) => NumericKeyboard(controller: ctrl),
/// )
/// ```
class NumericKeyboard extends StatelessWidget {
  /// 键盘状态控制器。
  final XiaohuaKeyboardController controller;

  const NumericKeyboard({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFE8E0D8),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildRow(['7', '8', '9', '/']),
          _buildRow(['4', '5', '6', '%']),
          _buildRow(['1', '2', '3', '-']),
          _buildBottomRow(),
        ],
      ),
    );
  }

  Widget _buildRow(List<String> keys) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: keys.map((key) => _buildKey(key)).toList(),
    );
  }

  Widget _buildBottomRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // 负号/正负切换
        _buildKey('±', isSpecial: true),
        // 0（占两格）
        _buildKey('0', flex: 2),
        // 小数点
        _buildKey('.'),
        // 确认
        _buildActionKey(
          '确认',
          icon: Icons.check_rounded,
          color: AppColors.primary,
          textColor: Colors.white,
          onTap: () => controller.insertText('\n'),
        ),
      ],
    );
  }

  Widget _buildKey(String label, {bool isSpecial = false, int flex = 1}) {
    final isOperator = '/%-.±'.contains(label) && label.length == 1;
    final bgColor = isOperator
        ? const Color(0xFFD5CDC4)
        : isSpecial
            ? const Color(0xFFD5CDC4)
            : Colors.white;

    return Expanded(
      flex: flex,
      child: GestureDetector(
        onTap: () => controller.insertText(label),
        child: Container(
          height: 44,
          margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 1,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 22,
              fontWeight: isOperator ? FontWeight.w700 : FontWeight.w500,
              color: isOperator ? AppColors.primary : AppColors.textDark,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionKey(
    String label, {
    required Color color,
    required Color textColor,
    IconData? icon,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 44,
          margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 1,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: icon != null
              ? Icon(icon, size: 22, color: textColor)
              : Text(
                  label,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
        ),
      ),
    );
  }
}
