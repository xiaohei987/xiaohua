import 'package:flutter/material.dart';
import '../../../config/app_colors.dart';
import '../../../services/keyboard_settings.dart';
import '../keyboard_controller.dart';
import 'recognizer.dart';
import 'writing_canvas.dart';

/// 手写输入键盘 Widget。
///
/// 包含手写画板和候选字区域。
/// 画板占面板大部分面积，书写完成（笔画间隔 > 0.8s）后显示识别候选字。
/// 提供清除、撤销功能按钮和拼音模式切换按钮。
class HandwritingKeyboard extends StatefulWidget {
  /// 键盘状态控制器。
  final XiaohuaKeyboardController controller;

  /// 切换到拼音键盘的回调。
  final VoidCallback? onSwitchToPinyin;

  const HandwritingKeyboard({
    super.key,
    required this.controller,
    this.onSwitchToPinyin,
  });

  @override
  State<HandwritingKeyboard> createState() => _HandwritingKeyboardState();
}

class _HandwritingKeyboardState extends State<HandwritingKeyboard> {
  static final HandwritingRecognizer _recognizer = HandwritingRecognizer();
  final GlobalKey<WritingCanvasState> _canvasKey = GlobalKey();

  /// 当前识别候选字列表。
  List<String> _candidates = [];

  /// 识别引擎是否已加载。
  bool _recognizerReady = false;

  @override
  void initState() {
    super.initState();
    _loadRecognizer();
  }

  Future<void> _loadRecognizer() async {
    await _recognizer.load();
    if (mounted) {
      setState(() => _recognizerReady = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // 候选字区域
        _buildCandidateBar(),
        // 画板 + 操作按钮
        Expanded(
          child: Row(
            children: [
              // 画板（占 70%+）
              Expanded(
                flex: 7,
                child: Container(
                  margin: const EdgeInsets.fromLTRB(6, 4, 2, 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: WritingCanvas(
                    key: _canvasKey,
                    strokeTimeout: KeyboardSettings.I.strokeTimeout,
                    onStrokeComplete: _onStrokeComplete,
                  ),
                ),
              ),
              // 操作按钮列
              _buildActionButtons(),
            ],
          ),
        ),
      ],
    );
  }

  /// 候选字区域。
  Widget _buildCandidateBar() {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade200, width: 0.5),
        ),
      ),
      child: Row(
        children: [
          // 模式标签
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            alignment: Alignment.center,
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.gesture, size: 16, color: AppColors.primary),
                SizedBox(width: 4),
                Text(
                  '手写',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 1,
            height: 20,
            color: Colors.grey.shade300,
          ),
          // 候选字列表
          Expanded(
            child: _candidates.isEmpty
                ? Center(
                    child: Text(
                      _recognizerReady ? '在此书写汉字' : '正在加载识别引擎...',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade400,
                      ),
                    ),
                  )
                : ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    itemCount: _candidates.length,
                    itemBuilder: (context, index) {
                      final ch = _candidates[index];
                      return GestureDetector(
                        onTap: () => _onSelectCandidate(ch),
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          constraints: const BoxConstraints(minWidth: 44),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          alignment: Alignment.center,
                          child: Text(
                            ch,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textDark,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  /// 右侧操作按钮列。
  Widget _buildActionButtons() {
    return Container(
      width: 52,
      margin: const EdgeInsets.fromLTRB(0, 4, 6, 4),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // 撤销
          _buildActionButton(
            icon: Icons.undo,
            label: '撤销',
            onTap: () {
              _canvasKey.currentState?.undo();
            },
          ),
          // 清除
          _buildActionButton(
            icon: Icons.clear,
            label: '清除',
            onTap: () {
              _canvasKey.currentState?.clear();
              setState(() => _candidates = []);
            },
          ),
          // 切换到拼音
          if (widget.onSwitchToPinyin != null)
            _buildActionButton(
              icon: Icons.keyboard,
              label: '拼音',
              onTap: widget.onSwitchToPinyin!,
            ),
          // 删除文本
          _buildActionButton(
            icon: Icons.backspace_outlined,
            label: '删除',
            onTap: () => widget.controller.deleteText(),
            color: AppColors.error,
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color? color,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 46,
        height: 40,
        decoration: BoxDecoration(
          color: const Color(0xFFD5CDC4),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: color ?? AppColors.textDark),
            const SizedBox(height: 1),
            Text(
              label,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w600,
                color: color ?? AppColors.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 笔画完成回调。
  void _onStrokeComplete() {
    final strokeData = _canvasKey.currentState?.getStrokeData();
    if (strokeData == null || strokeData.isEmpty) return;

    final results = _recognizer.recognize(strokeData);
    setState(() {
      _candidates = results.map((r) => r.character).toList();
    });
  }

  void _onSelectCandidate(String ch) {
    widget.controller.insertText(ch);
    // 清空画板和候选字，准备下一个字
    _canvasKey.currentState?.clear();
    setState(() => _candidates = []);
  }
}
