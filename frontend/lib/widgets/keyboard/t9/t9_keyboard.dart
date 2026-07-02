import 'package:flutter/material.dart';
import '../../../config/app_colors.dart';
import '../../../services/keyboard_settings.dart';
import '../keyboard_controller.dart';
import '../pinyin/candidate_bar.dart';
import '../pinyin/pinyin_engine.dart';

/// 9键（T9风格）拼音键盘 Widget。
///
/// 按键布局为经典 2-9 数字键对应字母分组
/// （2=abc, 3=def, 4=ghi, 5=jkl, 6=mno, 7=pqrs, 8=tuv, 9=wxyz）。
/// 顶部显示候选词栏，用户按键后显示匹配的候选字词。
class T9Keyboard extends StatefulWidget {
  /// 键盘状态控制器。
  final XiaohuaKeyboardController controller;

  const T9Keyboard({super.key, required this.controller});

  @override
  State<T9Keyboard> createState() => _T9KeyboardState();
}

class _T9KeyboardState extends State<T9Keyboard> {
  static final PinyinEngine _engine = PinyinEngine();

  /// 当前数字键输入序列。
  String _digitSequence = '';

  /// 当前候选词列表。
  List<String> _candidates = [];

  /// 联想候选词列表（用户选字后，数字序列为空时显示）。
  List<String> _associationCandidates = [];

  /// 上次插入的汉字（用于联想）。
  String _lastInsertedChar = '';

  /// 是否正在加载字典。
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadEngine();
  }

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

  void _onDigitPress(String digit) {
    if (_loading) return;

    if (digit == '1') {
      // 1 键暂无功能，预留符号输入
      return;
    }

    if (digit == '*') {
      // 清除当前数字序列
      setState(() {
        _digitSequence = '';
        _candidates = [];
      });
      return;
    }

    if (digit == '0') {
      // 空格：确认第一个候选，无候选则插入空格
      if (_candidates.isNotEmpty) {
        _onSelectCandidate(_candidates.first);
      } else {
        widget.controller.insertText(' ');
      }
      return;
    }

    if (digit == '⌫') {
      _onDelete();
      return;
    }

    // 数字键 2-9：追加到序列
    setState(() {
      _digitSequence += digit;
      // 用户开始输入新数字时，清除联想候选
      _associationCandidates = [];
      _candidates = _engine.getCandidatesFromDigits(
        _digitSequence,
        singleCharOnly: KeyboardSettings.I.singleCharOnly,
      );
    });
  }

  void _onDelete() {
    if (_digitSequence.isNotEmpty) {
      setState(() {
        _digitSequence =
            _digitSequence.substring(0, _digitSequence.length - 1);
        _candidates = _digitSequence.isEmpty
            ? []
            : _engine.getCandidatesFromDigits(
                _digitSequence,
                singleCharOnly: KeyboardSettings.I.singleCharOnly,
              );
        if (_digitSequence.isEmpty) {
          _updateAssociationCandidates();
        }
      });
    } else {
      widget.controller.deleteText();
      // 删除文本框内容时清除联想
      setState(() {
        _associationCandidates = [];
        _lastInsertedChar = '';
      });
    }
  }

  void _onSelectCandidate(String text) {
    widget.controller.insertText(text);
    setState(() {
      _digitSequence = '';
      _candidates = [];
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

  /// 更新联想候选词。
  void _updateAssociationCandidates() {
    if (_lastInsertedChar.isEmpty || _digitSequence.isNotEmpty) {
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

    // 决定显示的候选词：拼音候选优先，无数字序列时显示联想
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
              : (_digitSequence.isNotEmpty
                  ? (KeyboardSettings.I.singleCharOnly
                      ? _engine.getLastSyllableForDigitsDisplay(_digitSequence)
                      : _engine.getDisplayForDigits(_digitSequence))
                  : ''),
          onSelected: isAssociation
              ? _onSelectAssociationCandidate
              : _onSelectCandidate,
          onDeletePinyin: _onDelete,
        ),
        // T9 键盘布局：4 行均分高度，自适应可用空间，
        // 避免固定键高导致最后一行被裁剪（显示不全）。
        Expanded(
          child: Container(
            color: const Color(0xFFE8E0D8),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Column(
              children: [
                Expanded(child: _buildKeyRow(['1', '2', '3'])),
                Expanded(child: _buildKeyRow(['4', '5', '6'])),
                Expanded(child: _buildKeyRow(['7', '8', '9'])),
                Expanded(child: _buildKeyRow(['*', '0', '⌫'])),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildKeyRow(List<String> keys) {
    // crossAxisAlignment.stretch 让键纵向填满行高（行高由外层 Expanded 均分）
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: keys.map((key) => _buildT9Key(key)).toList(),
    );
  }

  Widget _buildT9Key(String key) {
    // 数字键 2-9 对应的字母标注
    const digitLetters = {
      '2': 'ABC', '3': 'DEF', '4': 'GHI', '5': 'JKL',
      '6': 'MNO', '7': 'PQRS', '8': 'TUV', '9': 'WXYZ',
    };

    final isSpecial = key == '*' || key == '⌫' || key == '1';
    final isDelete = key == '⌫';
    final subLabel = digitLetters[key] ?? '';

    return Expanded(
      child: GestureDetector(
        onTap: () => _onDigitPress(key),
        child: Container(
          // 不设固定高度：由外层 Expanded 均分行高 + Row stretch 撑满，
          // 自适应可用空间，杜绝固定高度导致的溢出裁剪。
          margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
          decoration: BoxDecoration(
            color: isSpecial ? const Color(0xFFD5CDC4) : Colors.white,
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
          child: isDelete
              ? const Icon(Icons.backspace_outlined,
                  size: 22, color: AppColors.error)
              : key == '*'
                  ? Text('清除',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey.shade600))
                  : key == '1'
                      ? Text('符号',
                          style: TextStyle(
                              fontSize: 12, color: Colors.grey.shade500))
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              key,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textDark,
                              ),
                            ),
                            if (subLabel.isNotEmpty)
                              Text(
                                subLabel,
                                style: TextStyle(
                                  fontSize: 9,
                                  color: Colors.grey.shade600,
                                  letterSpacing: 1,
                                ),
                              ),
                          ],
                        ),
        ),
      ),
    );
  }
}
