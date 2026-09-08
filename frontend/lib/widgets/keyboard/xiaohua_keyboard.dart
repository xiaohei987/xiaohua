import 'package:flutter/material.dart';
import '../../config/app_colors.dart';
import '../../services/keyboard_settings.dart';
import 'handwriting/handwriting_keyboard.dart';
import 'keyboard_controller.dart';
import 'keyboard_scope.dart';
import 'math/math_keyboard.dart';
import 'numeric/numeric_keyboard.dart';
import 'pinyin/pinyin_keyboard.dart';
import 't9/t9_keyboard.dart';

/// 自定义输入法面板 Widget。
///
/// 替代系统键盘，在底部显示自定义输入法面板。
/// 内置模式切换栏，支持 26键拼音/9键拼音/手写/英文/数字/数学 六种模式。
///
/// 退出行为：
/// - 点击键盘面板上的收起按钮（↓）可关闭键盘
/// - 点击页面空白区域（非 TextField、非键盘面板）可关闭键盘
/// - 键盘不会因 TextField 失焦而自动收起
/// - 点击 TextField 可重新弹出键盘
///
/// 用法：
/// ```dart
/// Column(
///   children: [
///     Expanded(child: GestureDetector(
///       behavior: HitTestBehavior.opaque,
///       onTap: () => keyboardController.collapse(),
///       child: SingleChildScrollView(child: content),
///     )),
///     XiaohuaKeyboard(
///       controller: keyboardController,
///       textEditingController: textController,
///       focusNode: focusNode,
///     ),
///   ],
/// )
/// ```
class XiaohuaKeyboard extends StatefulWidget {
  /// 键盘状态控制器。
  final XiaohuaKeyboardController controller;

  /// 关联的 TextEditingController（可选）。
  ///
  /// 提供此参数和 [focusNode] 后，Widget 会自动监听焦点变化，
  /// 实现单输入框场景的自动绑定。
  final TextEditingController? textEditingController;

  /// 关联的 FocusNode（可选）。
  ///
  /// 提供此参数和 [textEditingController] 后，Widget 会自动监听焦点变化。
  final FocusNode? focusNode;

  /// 键盘面板内容构建器（可选，向后兼容）。
  ///
  /// 如果提供此参数，将使用自定义内容替代内置模式切换键盘。
  /// 新代码建议不提供此参数，使用内置模式切换栏。
  final Widget Function(
      BuildContext context, XiaohuaKeyboardController controller)? builder;

  /// 键盘面板高度（可见时）。
  final double height;

  /// 默认键盘模式（覆盖全局设置）。
  ///
  /// 如果不提供，使用 KeyboardSettings.I.defaultMode。
  /// 数学计算页面可设为 InputMode.numeric。
  final InputMode? defaultMode;

  const XiaohuaKeyboard({
    super.key,
    required this.controller,
    this.textEditingController,
    this.focusNode,
    this.builder,
    this.height = 280,
    this.defaultMode,
  });

  @override
  State<XiaohuaKeyboard> createState() => _XiaohuaKeyboardState();
}

class _XiaohuaKeyboardState extends State<XiaohuaKeyboard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _showAnim;
  late final Animation<double> _hideAnim;

  /// 当前键盘模式。
  InputMode _currentMode = InputMode.pinyin;

  /// 是否使用内置模式切换（即 builder 为 null）。
  bool get _useBuiltIn => widget.builder == null;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _showAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );
    _hideAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeIn,
    );
    widget.controller.addListener(_onStateChanged);

    // 初始化模式
    _currentMode = widget.defaultMode ?? KeyboardSettings.I.defaultMode;

    // 自动绑定：如果直接提供了 TextEditingController 和 FocusNode
    if (widget.textEditingController != null && widget.focusNode != null) {
      widget.focusNode!.addListener(_onDirectFocusChange);
    }
  }

  @override
  void didUpdateWidget(XiaohuaKeyboard old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller.removeListener(_onStateChanged);
      widget.controller.addListener(_onStateChanged);
    }
    // 页面按题目动态传入 defaultMode（如英语闯关按答案语言切英文/默认键盘），
    // 变化时同步当前模式；不变则保留用户手动切换的模式
    if (widget.defaultMode != old.defaultMode) {
      _currentMode = widget.defaultMode ?? KeyboardSettings.I.defaultMode;
    }
    // 更新自动绑定
    if (old.focusNode != widget.focusNode) {
      old.focusNode?.removeListener(_onDirectFocusChange);
      widget.focusNode?.addListener(_onDirectFocusChange);
    }
  }

  /// 自动绑定模式：监听 FocusNode 焦点变化。
  ///
  /// US-016：仅在获得焦点时显示键盘，不在失焦时自动收起。
  void _onDirectFocusChange() {
    if (!mounted) return;
    final fn = widget.focusNode;
    if (fn == null) return;

    if (fn.hasFocus) {
      // 获得焦点 → 显示键盘
      widget.controller.attach(widget.textEditingController!, fn);
    }
    // US-016：移除失焦时自动隐藏逻辑
    // 键盘只能通过收起按钮或点击空白区域关闭
  }

  /// 控制器状态变化回调。
  void _onStateChanged() {
    if (!mounted) return;

    // 检查 scope 是否禁用
    final scope = XiaohuaKeyboardScope.maybeOf(context);
    final scopeEnabled = scope?.enabled ?? true;

    if (widget.controller.isVisible && scopeEnabled) {
      _animController.forward();
      _ensureInputVisible();
    } else {
      _animController.reverse();
    }
  }

  /// 确保输入框在键盘弹出后仍然可见。
  void _ensureInputVisible() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final fn = widget.controller.focusNode;
      if (fn != null && fn.hasFocus && fn.context != null) {
        Scrollable.ensureVisible(
          fn.context!,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        );
      }
    });
  }

  /// 切换键盘模式。
  void _switchMode(InputMode mode) {
    setState(() => _currentMode = mode);
  }

  /// 收起键盘。
  void _collapse() {
    widget.controller.collapse();
  }

  @override
  void dispose() {
    widget.focusNode?.removeListener(_onDirectFocusChange);
    widget.controller.removeListener(_onStateChanged);
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animController,
      builder: (context, child) {
        // 使用不同的曲线：显示用 easeOut，隐藏用 easeIn
        final animValue = _animController.status == AnimationStatus.reverse
            ? _hideAnim.value
            : _showAnim.value;
        final h = widget.height * animValue;
        if (h < 1) return const SizedBox.shrink();
        return SizedBox(height: h, child: child);
      },
      child: _buildPanel(),
    );
  }

  Widget _buildPanel() {
    // GestureDetector 消费点击事件，防止点击键盘内部时关闭
    return GestureDetector(
      onTap: () {
        // 消费点击事件，不执行任何操作
        // 防止点击穿透到页面空白区域的 GestureDetector
      },
      behavior: HitTestBehavior.opaque,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Column(
          children: [
            // 顶部工具栏（收起按钮 + 拖拽指示条）
            _buildTopBar(),
            // 模式切换栏（仅内置模式时显示）
            if (_useBuiltIn) _buildModeSwitcher(),
            // 键盘内容区
            Expanded(
              child:
                  _useBuiltIn ? _buildKeyboardByMode() : _buildCustomContent(),
            ),
          ],
        ),
      ),
    );
  }

  // ========================================
  // 顶部工具栏（收起按钮 + 拖拽指示条）
  // ========================================

  Widget _buildTopBar() {
    return SizedBox(
      height: 28,
      child: Row(
        children: [
          // 收起按钮
          GestureDetector(
            onTap: _collapse,
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: 44,
              alignment: Alignment.center,
              child: Icon(
                Icons.keyboard_arrow_down,
                size: 22,
                color: Colors.grey.shade500,
              ),
            ),
          ),
          // 拖拽指示条
          Expanded(
            child: Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
          // 右侧占位，保持拖拽条居中
          const SizedBox(width: 44),
        ],
      ),
    );
  }

  // ========================================
  // 模式切换栏
  // ========================================

  /// 顶部模式切换栏：手写 | 9键 | 26键 | 英文 | 数字 | 数学
  Widget _buildModeSwitcher() {
    const modes =
        InputMode.values; // [pinyin, t9, handwriting, english, numeric, math]

    return Container(
      height: 30,
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade200, width: 0.5),
        ),
      ),
      child: Row(
        children: modes.map((mode) {
          final isActive = _currentMode == mode;
          return Expanded(
            child: GestureDetector(
              onTap: () => _switchMode(mode),
              behavior: HitTestBehavior.opaque,
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border(
                    bottom: isActive
                        ? const BorderSide(color: AppColors.primary, width: 2)
                        : BorderSide.none,
                  ),
                ),
                child: Text(
                  mode.label,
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
  // 内置键盘渲染（根据模式选择）
  // ========================================

  Widget _buildKeyboardByMode() {
    switch (_currentMode) {
      case InputMode.pinyin:
        return PinyinKeyboard(
          controller: widget.controller,
          showLangToggle: false,
        );
      case InputMode.t9:
        return T9Keyboard(controller: widget.controller);
      case InputMode.handwriting:
        return HandwritingKeyboard(controller: widget.controller);
      case InputMode.english:
        return PinyinKeyboard(
          controller: widget.controller,
          initialEnglish: true,
          showLangToggle: false,
        );
      case InputMode.numeric:
        return NumericKeyboard(controller: widget.controller);
      case InputMode.math:
        return MathKeyboard(controller: widget.controller);
    }
  }

  // ========================================
  // 自定义内容（builder 向后兼容）
  // ========================================

  Widget _buildCustomContent() {
    return widget.builder != null
        ? widget.builder!(context, widget.controller)
        : _buildPlaceholder();
  }

  /// 默认占位面板（无 builder 时显示）。
  Widget _buildPlaceholder() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.keyboard, size: 40, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text(
              '自定义输入法',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '拼音/手写键盘将在后续版本添加',
              style: TextStyle(fontSize: 13, color: Colors.grey.shade400),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// 便捷 Widget：XiaohuaKeyboardTextField
// ============================================================

/// 已适配自定义输入法的 TextField。
///
/// 自动处理 readOnly、showCursor 和焦点监听，
/// 点击输入框时弹出自定义键盘而非系统键盘。
///
/// US-016：失焦时不再自动分离键盘（键盘只能通过收起按钮或空白区域点击关闭）。
class XiaohuaKeyboardTextField extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final XiaohuaKeyboardController keyboardController;
  final int? maxLines;
  final int? minLines;
  final String? hintText;
  final InputDecoration? decoration;
  final TextStyle? style;
  final ValueChanged<String>? onSubmitted;
  final bool enabled;

  const XiaohuaKeyboardTextField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.keyboardController,
    this.maxLines,
    this.minLines,
    this.hintText,
    this.decoration,
    this.style,
    this.onSubmitted,
    this.enabled = true,
  });

  @override
  State<XiaohuaKeyboardTextField> createState() =>
      _XiaohuaKeyboardTextFieldState();
}

class _XiaohuaKeyboardTextFieldState extends State<XiaohuaKeyboardTextField> {
  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_onFocusChange);
  }

  @override
  void didUpdateWidget(XiaohuaKeyboardTextField old) {
    super.didUpdateWidget(old);
    if (old.focusNode != widget.focusNode) {
      old.focusNode.removeListener(_onFocusChange);
      widget.focusNode.addListener(_onFocusChange);
    }
  }

  void _onFocusChange() {
    if (!mounted) return;

    // 检查 scope 是否启用
    final scope = XiaohuaKeyboardScope.maybeOf(context);
    final customEnabled = scope?.enabled ?? false;

    if (customEnabled && widget.focusNode.hasFocus) {
      // 获得焦点 → 显示键盘
      widget.keyboardController.attach(widget.controller, widget.focusNode);
    }
    // US-016：移除失焦时自动分离逻辑
    // 键盘只能通过收起按钮或点击空白区域关闭
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_onFocusChange);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 检查 scope 是否启用自定义键盘
    final scope = XiaohuaKeyboardScope.maybeOf(context);
    final customEnabled = scope?.enabled ?? false;

    return TextField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      readOnly: customEnabled,
      showCursor: true,
      enableInteractiveSelection: true,
      maxLines: widget.maxLines,
      minLines: widget.minLines,
      style: widget.style,
      enabled: widget.enabled,
      onSubmitted: widget.onSubmitted,
      decoration: widget.decoration ??
          InputDecoration(
            hintText: widget.hintText,
            filled: true,
            fillColor: AppColors.scaffoldBg,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide:
                  const BorderSide(color: AppColors.primary, width: 1.8),
            ),
            contentPadding: const EdgeInsets.all(16),
          ),
    );
  }
}
