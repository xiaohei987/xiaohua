import 'package:flutter/material.dart';
import '../../../config/app_colors.dart';
import '../keyboard_controller.dart';

/// 数学符号键盘 Widget。
///
/// 提供常用数学符号输入，分四大类（核心 / 几何 / 集合 / 希腊字母），
/// 通过内部子分类标签栏切换。为数学、物理等相关作答场景服务。
///
/// 作为 [XiaohuaKeyboard] 的 `InputMode.math` 面板使用：
/// ```dart
/// XiaohuaKeyboard(
///   controller: keyboardController,
///   defaultMode: InputMode.math,
/// )
/// ```
class MathKeyboard extends StatefulWidget {
  /// 键盘状态控制器。
  final XiaohuaKeyboardController controller;

  const MathKeyboard({
    super.key,
    required this.controller,
  });

  @override
  State<MathKeyboard> createState() => _MathKeyboardState();
}

class _MathKeyboardState extends State<MathKeyboard> {
  /// 当前选中的子分类。
  _MathCategory _current = _MathCategory.core;

  /// 各分类符号（每行 6 个，2 行）。
  static const _coreSymbols = [
    ['°', 'π', '×', '÷', '±', '≈'],
    ['√', '≤', '≥', '≠', '²', '³'],
  ];
  static const _geometrySymbols = [
    ['′', '″', '∠', '△', '⊥', '∥'],
    ['∶', '≅', '∼', '∝', '⊙', '⇌'],
  ];
  static const _algebraSymbols = [
    ['∵', '∴', '⇒', '⇔', '∞', '∪'],
    ['∩', '∈', '∉', '∅', '⊂', '⊆'],
  ];
  static const _greekSymbols = [
    ['α', 'β', 'γ', 'δ', 'θ', 'λ'],
    ['μ', 'σ', 'φ', 'ω', 'Δ', 'Σ'],
  ];

  /// 运算符 / 关系符 —— 用强调色区分于纯字母数字符号。
  static const _operatorChars = {
    '×', '÷', '±', '≈', '√', '≤', '≥', '≠', '⊥', '∥', '≅', '∼', '∝', '⊙', '⇌',
    '⇒', '⇔', '∪', '∩', '∈', '∉', '⊂', '⊆', '∠',
  };

  List<List<String>> get _symbols => switch (_current) {
    _MathCategory.core => _coreSymbols,
    _MathCategory.geometry => _geometrySymbols,
    _MathCategory.algebra => _algebraSymbols,
    _MathCategory.greek => _greekSymbols,
  };

  @override
  Widget build(BuildContext context) {
    final rows = _symbols;
    return Container(
      color: const Color(0xFFE8E0D8),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildCategoryBar(),
          ...rows.map(_buildRow),
          _buildActionRow(),
        ],
      ),
    );
  }

  // ========================================
  // 子分类标签栏：核心 | 几何 | 集合 | 希腊
  // ========================================

  Widget _buildCategoryBar() {
    const categories = _MathCategory.values;
    const labels = {
      _MathCategory.core: '核心',
      _MathCategory.geometry: '几何',
      _MathCategory.algebra: '集合',
      _MathCategory.greek: '希腊',
    };
    return Container(
      height: 32,
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: categories.map((c) {
          final isActive = _current == c;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _current = c),
              behavior: HitTestBehavior.opaque,
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border(
                    bottom: isActive
                        ? const BorderSide(
                            color: AppColors.primary, width: 2)
                        : BorderSide.none,
                  ),
                ),
                child: Text(
                  labels[c]!,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
                    color: isActive ? AppColors.primary : AppColors.textGrey,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ========================================
  // 符号按键
  // ========================================

  Widget _buildRow(List<String> keys) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: keys.map(_buildKey).toList(),
    );
  }

  Widget _buildKey(String label) {
    final isOperator = _operatorChars.contains(label);
    final bgColor = isOperator ? const Color(0xFFD5CDC4) : Colors.white;

    return Expanded(
      child: GestureDetector(
        onTap: () => widget.controller.insertText(label),
        child: Container(
          height: 42,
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

  // ========================================
  // 操作行：删除 / 确认
  // ========================================

  Widget _buildActionRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // 删除（光标前退格）
        _buildActionKey(
          icon: Icons.backspace_outlined,
          color: const Color(0xFFD5CDC4),
          textColor: AppColors.textDark,
          onTap: () => widget.controller.deleteText(),
        ),
        // 确认（提交，与数字键盘一致）
        _buildActionKey(
          label: '确认',
          icon: Icons.check_rounded,
          color: AppColors.primary,
          textColor: Colors.white,
          onTap: () => widget.controller.insertText('\n'),
        ),
      ],
    );
  }

  Widget _buildActionKey({
    required Color color,
    required Color textColor,
    IconData? icon,
    String? label,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 42,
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
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20, color: textColor),
                if (label != null) const SizedBox(width: 4),
              ],
              if (label != null)
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 数学符号子分类。
enum _MathCategory {
  core,     // 核心常用
  geometry, // 几何 / 单位
  algebra,  // 代数 / 集合
  greek,    // 希腊字母
}
