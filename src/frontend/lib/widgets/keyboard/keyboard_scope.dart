import 'package:flutter/material.dart';
import '../../services/keyboard_settings.dart';
import 'keyboard_controller.dart';

/// 页面级别的自定义键盘控制作用域。
///
/// 包裹页面内容，控制自定义输入法是否启用。
/// 当 [enabled] 为 false 时，TextFields 使用系统键盘。
///
/// 用法：
/// ```dart
/// XiaohuaKeyboardScope(
///   enabled: true,
///   controller: keyboardController,
///   child: Scaffold(
///     body: Column(
///       children: [
///         Expanded(child: content),
///         XiaohuaKeyboard(controller: keyboardController),
///       ],
///     ),
///   ),
/// )
/// ```
class XiaohuaKeyboardScope extends InheritedNotifier<ValueNotifier<bool>> {
  /// 页面是否允许使用自定义输入法。
  final bool _requestedEnabled;

  /// 键盘控制器。
  final XiaohuaKeyboardController controller;

  XiaohuaKeyboardScope({
    super.key,
    required bool enabled,
    required this.controller,
    required super.child,
  })  : _requestedEnabled = enabled,
        super(notifier: KeyboardSettings.customKeyboardNotifier);

  /// 只有页面允许且全局设置开启时才拦截系统键盘。
  bool get enabled => _requestedEnabled && notifier!.value;

  /// 获取最近的 [XiaohuaKeyboardScope] 祖先节点。
  /// 如果未找到会抛出异常。
  static XiaohuaKeyboardScope of(BuildContext context) {
    final scope = maybeOf(context);
    assert(scope != null, 'No XiaohuaKeyboardScope found in widget tree');
    return scope!;
  }

  /// 获取最近的 [XiaohuaKeyboardScope] 祖先节点。
  /// 未找到时返回 null。
  static XiaohuaKeyboardScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<XiaohuaKeyboardScope>();
  }

  /// 判断当前页面是否应使用自定义键盘。
  ///
  /// 某些输入框由页面 State 的辅助方法构建，传入的 [BuildContext] 可能位于
  /// Scope 上方。此时仍按页面允许使用自定义键盘的约定读取全局设置，避免
  /// 因查找不到 Scope 而让整个页面构建失败。
  static bool isEnabled(BuildContext context, {bool pageEnabled = true}) {
    final scope = maybeOf(context);
    return scope?.enabled ??
        (pageEnabled && KeyboardSettings.customKeyboardNotifier.value);
  }

  @override
  bool updateShouldNotify(XiaohuaKeyboardScope oldWidget) {
    return _requestedEnabled != oldWidget._requestedEnabled ||
        controller != oldWidget.controller;
  }
}
