import 'package:flutter/material.dart';

/// 自定义输入法状态控制器。
///
/// 管理自定义键盘的显示/隐藏状态、当前活跃的输入框、以及文本操作。
///
/// 典型用法：
/// ```dart
/// final keyboardCtrl = XiaohuaKeyboardController();
///
/// // TextField 获得焦点时附加
/// focusNode.addListener(() {
///   if (focusNode.hasFocus) {
///     keyboardCtrl.attach(textController, focusNode);
///   }
/// });
///
/// // TextField 失去焦点时分离
/// keyboardCtrl.detach();
///
/// // 插入文本
/// keyboardCtrl.insertText('你好');
///
/// // 删除光标前字符
/// keyboardCtrl.deleteText();
/// ```
class XiaohuaKeyboardController extends ChangeNotifier {
  bool _isVisible = false;
  TextEditingController? _textController;
  FocusNode? _focusNode;

  /// 当前键盘面板是否可见。
  bool get isVisible => _isVisible;

  /// 当前活跃的 TextEditingController。
  TextEditingController? get textController => _textController;

  /// 当前活跃的 FocusNode。
  FocusNode? get focusNode => _focusNode;

  /// 将键盘附加到指定的 TextField。
  ///
  /// 调用后键盘面板会显示。
  void attach(TextEditingController controller, FocusNode focusNode) {
    if (_textController == controller &&
        _focusNode == focusNode &&
        _isVisible) {
      return; // 已附加，无需重复
    }
    _textController = controller;
    _focusNode = focusNode;
    _isVisible = true;
    notifyListeners();
  }

  /// 分离键盘，隐藏面板。
  void detach() {
    if (!_isVisible) return;
    _isVisible = false;
    notifyListeners();
  }

  /// 在光标位置插入文本。
  void insertText(String text) {
    final ctrl = _textController;
    if (ctrl == null || text.isEmpty) return;

    final sel = ctrl.selection;
    final current = ctrl.text;

    if (sel.isValid) {
      final newText = current.replaceRange(sel.start, sel.end, text);
      ctrl.text = newText;
      final newPos = sel.start + text.length;
      ctrl.selection = TextSelection.collapsed(offset: newPos);
    } else {
      ctrl.text = current + text;
      ctrl.selection = TextSelection.collapsed(offset: ctrl.text.length);
    }
  }

  /// 删除光标前的 [count] 个字符。
  /// 如果有选中文本，则删除选中内容。
  void deleteText({int count = 1}) {
    final ctrl = _textController;
    if (ctrl == null) return;

    final sel = ctrl.selection;
    final current = ctrl.text;

    if (sel.isValid && !sel.isCollapsed) {
      // 有选中文本 → 删除选中内容
      final newText = current.replaceRange(sel.start, sel.end, '');
      ctrl.text = newText;
      ctrl.selection = TextSelection.collapsed(offset: sel.start);
    } else if (sel.isValid && sel.isCollapsed && sel.start > 0) {
      // 光标折叠 → 删除光标前字符
      final deleteCount = count.clamp(0, sel.start);
      final start = sel.start - deleteCount;
      final newText = current.replaceRange(start, sel.start, '');
      ctrl.text = newText;
      ctrl.selection = TextSelection.collapsed(offset: start);
    } else if (current.isNotEmpty) {
      // 无有效选区 → 删除末尾字符
      final deleteCount = count.clamp(0, current.length);
      ctrl.text = current.substring(0, current.length - deleteCount);
      ctrl.selection = TextSelection.collapsed(offset: ctrl.text.length);
    }
  }

  /// 清空输入框全部文本。
  void clearInput() {
    final ctrl = _textController;
    if (ctrl == null) return;
    ctrl.clear();
  }

  /// 将光标移到末尾。
  void moveCursorToEnd() {
    final ctrl = _textController;
    if (ctrl == null) return;
    ctrl.selection = TextSelection.collapsed(offset: ctrl.text.length);
  }

  /// 请求当前输入框获取焦点。
  void requestFocus() {
    _focusNode?.requestFocus();
  }

  /// 取消当前输入框焦点。
  void unfocus() {
    _focusNode?.unfocus();
  }

  /// 收起键盘面板并清除焦点。
  ///
  /// 与 [detach] 不同，此方法保留 TextEditingController 绑定，
  /// 方便下次 focus 时快速重新显示键盘。
  void collapse() {
    if (!_isVisible) return;
    _isVisible = false;
    _focusNode?.unfocus();
    notifyListeners();
  }

  @override
  void dispose() {
    _textController = null;
    _focusNode = null;
    super.dispose();
  }
}
