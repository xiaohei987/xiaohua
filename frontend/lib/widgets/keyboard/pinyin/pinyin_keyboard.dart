import 'package:flutter/material.dart';
import '../../../config/app_colors.dart';
import '../../../services/keyboard_settings.dart';
import '../keyboard_controller.dart';
import 'candidate_bar.dart';
import 'pinyin_engine.dart';

/// 拼音键盘 Widget。
///
/// QWERTY 全键盘布局，顶部显示候选词栏。
/// 支持：拼音/英文/数字标点三种模式切换、删除键（长按清空）、
/// 空格键确认候选、换行确认、手写模式切换。
///
/// 用法：
/// ```dart
/// XiaohuaKeyboard(
///   controller: keyboardController,
///   builder: (ctx, ctrl) => PinyinKeyboard(controller: ctrl),
/// )
/// ```
class PinyinKeyboard extends StatefulWidget {
  /// 键盘状态控制器。
  final XiaohuaKeyboardController controller;

  /// 切换到手写键盘的回调。
  final VoidCallback? onSwitchToHandwriting;

  /// 是否以英文模式启动。
  final bool initialEnglish;

  /// 是否显示中英文切换按钮。
  /// 在外层有模式切换栏时设为 false，避免重复切换。
  final bool showLangToggle;

  const PinyinKeyboard({
    super.key,
    required this.controller,
    this.onSwitchToHandwriting,
    this.initialEnglish = false,
    this.showLangToggle = true,
  });

  @override
  State<PinyinKeyboard> createState() => _PinyinKeyboardState();
}

class _PinyinKeyboardState extends State<PinyinKeyboard> {
  static final PinyinEngine _engine = PinyinEngine();

  /// 当前拼音输入串。
  String _pinyinInput = '';

  /// 当前候选词列表。
  List<String> _candidates = [];

  /// 联想候选词列表（用户选字后，拼音为空时显示）。
  List<String> _associationCandidates = [];

  /// 上次插入的汉字（用于联想）。
  String _lastInsertedChar = '';

  /// 是否正在加载字典。
  bool _loading = true;

  /// 当前键盘模式。
  _KeyboardMode _mode = _KeyboardMode.pinyin;

  @override
  void initState() {
    super.initState();
    if (widget.initialEnglish) {
      _mode = _KeyboardMode.english;
    }
    _loadEngine();
  }

  @override
  void didUpdateWidget(PinyinKeyboard old) {
    super.didUpdateWidget(old);
    if (widget.initialEnglish != old.initialEnglish) {
      setState(() {
        _mode =
            widget.initialEnglish ? _KeyboardMode.english : _KeyboardMode.pinyin;
        // 切换模式时清空拼音输入和联想
        if (_mode != _KeyboardMode.pinyin) {
          _pinyinInput = '';
          _candidates = [];
          _associationCandidates = [];
          _lastInsertedChar = '';
        }
      });
    }
  }

  /// 是否大写（英文模式下）。
  bool _shiftOn = false;

  Future<void> _loadEngine() async {
    if (_engine.isLoaded) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    await _engine.load();
    if (mounted) setState(() => _loading = false);
  }

  // ========================================
  // 按键处理
  // ========================================

  void _onKeyPress(String key) {
    if (_loading) return;

    if (_mode == _KeyboardMode.pinyin) {
      setState(() {
        _pinyinInput += key.toLowerCase();
        // 用户开始输入新拼音时，清除联想候选
        _associationCandidates = [];
        _updateCandidates();
      });
    } else if (_mode == _KeyboardMode.english) {
      // 英文模式直接插入字符
      final ch = _shiftOn ? key.toUpperCase() : key.toLowerCase();
      widget.controller.insertText(ch);
    } else if (_mode == _KeyboardMode.numberPunctuation) {
      // 数字标点模式直接插入
      widget.controller.insertText(key);
    }
  }

  void _onDeletePinyin() {
    if (_mode == _KeyboardMode.pinyin && _pinyinInput.isNotEmpty) {
      setState(() {
        _pinyinInput = _pinyinInput.substring(0, _pinyinInput.length - 1);
        _updateCandidates();
        if (_pinyinInput.isEmpty) {
          _updateAssociationCandidates();
        }
      });
    } else {
      // 无拼音或其他模式时，删除文本框中的字符
      widget.controller.deleteText();
      // 删除文本框内容时清除联想
      setState(() {
        _associationCandidates = [];
        _lastInsertedChar = '';
      });
    }
  }

  /// 长按删除：清空拼音串。
  void _onDeleteLongPress() {
    if (_pinyinInput.isNotEmpty) {
      setState(() {
        _pinyinInput = '';
        _updateCandidates();
      });
    }
  }

  void _onSelectCandidate(String text) {
    widget.controller.insertText(text);
    final singleChar = KeyboardSettings.I.singleCharOnly;
    setState(() {
      if (singleChar) {
        // 单字模式：选字后清空拼音串
        _pinyinInput = '';
      } else {
        // 词组模式：消耗对应音节
        _pinyinInput = _engine.consumePinyin(_pinyinInput, text);
      }
      _updateCandidates();

      // 更新联想：基于本次选中的最后一个字符
      _lastInsertedChar = text.isNotEmpty ? text[text.length - 1] : '';
      _updateAssociationCandidates();
    });
  }

  /// 选中联想候选字。
  void _onSelectAssociationCandidate(String text) {
    widget.controller.insertText(text);
    setState(() {
      _lastInsertedChar = text.isNotEmpty ? text[text.length - 1] : '';
      _updateAssociationCandidates();
    });
  }

  void _onSpace() {
    if (_mode == _KeyboardMode.pinyin) {
      if (_candidates.isNotEmpty) {
        _onSelectCandidate(_candidates.first);
      } else {
        widget.controller.insertText(' ');
      }
    } else {
      widget.controller.insertText(' ');
    }
  }

  void _onEnter() {
    widget.controller.insertText('\n');
  }

  void _toggleShift() {
    setState(() => _shiftOn = !_shiftOn);
  }

  void _switchMode(_KeyboardMode newMode) {
    setState(() {
      _mode = newMode;
      // 切换模式时清空拼音输入和联想
      if (newMode != _KeyboardMode.pinyin) {
        _pinyinInput = '';
        _candidates = [];
        _associationCandidates = [];
        _lastInsertedChar = '';
      }
    });
  }

  void _updateCandidates() {
    if (_pinyinInput.isEmpty) {
      _candidates = [];
    } else {
      _candidates = _engine.getCandidates(
        _pinyinInput,
        singleCharOnly: KeyboardSettings.I.singleCharOnly,
      );
      // 有拼音输入时清除联想（拼音候选优先）
      _associationCandidates = [];
    }
  }

  /// 更新联想候选词。
  void _updateAssociationCandidates() {
    if (_lastInsertedChar.isEmpty || _pinyinInput.isNotEmpty) {
      _associationCandidates = [];
      return;
    }
    _associationCandidates = _engine.getAssociationCandidates(
      _lastInsertedChar,
      singleCharOnly: KeyboardSettings.I.singleCharOnly,
    );
  }

  // ========================================
  // 构建 UI
  // ========================================

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }

    // 决定显示的候选词：拼音候选优先，无拼音时显示联想
    final displayCandidates =
        _candidates.isNotEmpty ? _candidates : _associationCandidates;
    final isAssociation =
        _candidates.isEmpty && _associationCandidates.isNotEmpty;

    return Column(
      children: [
        // 候选词栏
        CandidateBar(
          candidates: displayCandidates,
          pinyinDisplay: isAssociation
              ? ''
              : (_pinyinInput.isNotEmpty
                  ? (KeyboardSettings.I.singleCharOnly
                      ? _engine.getLastSyllableForDisplay(_pinyinInput)
                      : _engine.getDisplayPinyin(_pinyinInput))
                  : ''),
          onSelected: isAssociation
              ? _onSelectAssociationCandidate
              : _onSelectCandidate,
          onDeletePinyin: _onDeletePinyin,
        ),
        // 键盘区域
        Expanded(
          child: Container(
            color: const Color(0xFFE8E0D8),
            padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 5),
            child: _mode == _KeyboardMode.numberPunctuation
                ? _buildNumberPunctuationLayout()
                : _buildAlphabetLayout(),
          ),
        ),
      ],
    );
  }

  // ========================================
  // 字母键盘布局（拼音/英文共用 QWERTY）
  // ========================================

  Widget _buildAlphabetLayout() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildCharacterRow(_row1),
        _buildCharacterRow(_row2),
        _buildAlphabetRow3(),
        _buildAlphabetRow4(),
      ],
    );
  }

  Widget _buildCharacterRow(List<String> keys) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: keys.map((key) {
        final display = (_mode == _KeyboardMode.english && _shiftOn)
            ? key.toUpperCase()
            : key;
        return _buildLetterKey(display);
      }).toList(),
    );
  }

  /// 第三行：Shift + z~m + 删除
  Widget _buildAlphabetRow3() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Shift 键
        _buildFunctionKey(
          icon: _shiftOn ? Icons.arrow_upward : Icons.arrow_upward_outlined,
          width: 40,
          onTap: _toggleShift,
          isActive: _shiftOn,
        ),
        // z ~ m
        ..._row3.map((key) {
          final display = (_mode == _KeyboardMode.english && _shiftOn)
              ? key.toUpperCase()
              : key;
          return _buildLetterKey(display);
        }),
        // 删除键
        _buildFunctionKey(
          icon: Icons.backspace_outlined,
          width: 52,
          onTap: _onDeletePinyin,
          onLongPress: _onDeleteLongPress,
          labelColor: AppColors.error,
        ),
      ],
    );
  }

  /// 第四行：模式切换 + 空格 + 确认
  Widget _buildAlphabetRow4() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // 123 数字标点切换
        _buildFunctionKey(
          label: '123',
          width: 44,
          onTap: () => _switchMode(_KeyboardMode.numberPunctuation),
        ),
        // 中/英 切换（仅在外层无模式切换栏时显示）
        if (widget.showLangToggle)
          _buildFunctionKey(
            label: _mode == _KeyboardMode.pinyin ? '中' : 'EN',
            width: 36,
            onTap: () => _switchMode(
              _mode == _KeyboardMode.pinyin
                  ? _KeyboardMode.english
                  : _KeyboardMode.pinyin,
            ),
            isActive: _mode == _KeyboardMode.english,
            activeColor: AppColors.primary,
          ),
        // 手写切换（仅在外层无模式切换栏时显示）
        if (widget.onSwitchToHandwriting != null)
          _buildFunctionKey(
            icon: Icons.gesture,
            width: 36,
            onTap: widget.onSwitchToHandwriting!,
          ),
        // 空格键
        _buildFunctionKey(
          label: '空格',
          width: _spaceKeyWidth,
          onTap: _onSpace,
        ),
        // 确认键
        _buildFunctionKey(
          label: '确认',
          width: 56,
          onTap: _onEnter,
          color: AppColors.primary,
          textColor: Colors.white,
        ),
      ],
    );
  }

  double get _spaceKeyWidth {
    double base = 110;
    if (widget.onSwitchToHandwriting == null) base += 40;
    if (!widget.showLangToggle) base += 40;
    return base;
  }

  // ========================================
  // 数字标点键盘布局
  // ========================================

  Widget _buildNumberPunctuationLayout() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildCharacterRow(_numRow1),
        _buildCharacterRow(_numRow2),
        _buildCharacterRow(_numRow3),
        _buildNumberRow4(),
      ],
    );
  }

  Widget _buildNumberRow4() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // 返回字母键盘
        _buildFunctionKey(
          label: 'ABC',
          width: 44,
          onTap: () => _switchMode(_KeyboardMode.pinyin),
        ),
        // 中/英 切换
        _buildFunctionKey(
          label: '中',
          width: 36,
          onTap: () => _switchMode(_KeyboardMode.pinyin),
        ),
        // 手写切换
        if (widget.onSwitchToHandwriting != null)
          _buildFunctionKey(
            icon: Icons.gesture,
            width: 36,
            onTap: widget.onSwitchToHandwriting!,
          ),
        // 空格键
        _buildFunctionKey(
          label: '空格',
          width: _spaceKeyWidth,
          onTap: _onSpace,
        ),
        // 删除键
        _buildFunctionKey(
          icon: Icons.backspace_outlined,
          width: 44,
          onTap: _onDeletePinyin,
          onLongPress: _onDeleteLongPress,
          labelColor: AppColors.error,
        ),
        // 确认键
        _buildFunctionKey(
          label: '确认',
          width: 52,
          onTap: _onEnter,
          color: AppColors.primary,
          textColor: Colors.white,
        ),
      ],
    );
  }

  // ========================================
  // 按键构建器
  // ========================================

  /// 字母/数字/标点按键。
  Widget _buildLetterKey(String label) {
    return GestureDetector(
      onTap: () => _onKeyPress(label),
      child: Container(
        width: 32,
        height: 38,
        margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
        decoration: BoxDecoration(
          color: Colors.white,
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
          label.toUpperCase(),
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w500,
            color: AppColors.textDark,
          ),
        ),
      ),
    );
  }

  /// 功能键（图标或文字，支持长按）。
  Widget _buildFunctionKey({
    String? label,
    IconData? icon,
    required double width,
    required VoidCallback onTap,
    VoidCallback? onLongPress,
    Color? color,
    Color? textColor,
    Color? labelColor,
    bool isActive = false,
    Color? activeColor,
  }) {
    final bgColor = isActive
        ? (activeColor ?? AppColors.primary).withOpacity(0.15)
        : (color ?? const Color(0xFFD5CDC4));
    final fgColor = isActive
        ? (activeColor ?? AppColors.primary)
        : (textColor ?? labelColor ?? AppColors.textDark);

    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        width: width,
        height: 38,
        margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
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
        child: icon != null
            ? Icon(icon, size: 20, color: fgColor)
            : Text(
                label!,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: fgColor,
                ),
              ),
      ),
    );
  }
}

// ============================================================
// 键盘模式枚举
// ============================================================

enum _KeyboardMode {
  pinyin,
  english,
  numberPunctuation,
}

// ============================================================
// 键盘行定义
// ============================================================

const _row1 = ['q', 'w', 'e', 'r', 't', 'y', 'u', 'i', 'o', 'p'];
const _row2 = ['a', 's', 'd', 'f', 'g', 'h', 'j', 'k', 'l'];
const _row3 = ['z', 'x', 'c', 'v', 'b', 'n', 'm'];

const _numRow1 = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '0'];
const _numRow2 = ['-', '/', ':', ';', '(', ')', '￥', '&', '@', '"'];
const _numRow3 = ['.', ',', '?', '!', '=', '，', '。', '？', '！'];
