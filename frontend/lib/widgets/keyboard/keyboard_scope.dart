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

  @override
  bool updateShouldNotify(XiaohuaKeyboardScope oldWidget) {
    return _requestedEnabled != oldWidget._requestedEnabled ||
        controller != oldWidget.controller;
  }
}
