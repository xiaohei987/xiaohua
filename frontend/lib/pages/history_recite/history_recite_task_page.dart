import 'dart:async';
import 'package:flutter/material.dart';
import '../../config/app_colors.dart';
import '../../models/history_recite/history_recite_point.dart';
import '../../services/history_recite_service.dart';
import '../../services/speech_service.dart';
import '../../utils/text_matcher.dart';
import '../../widgets/gradient_background.dart';

/// 历史背诵单题三步流程页：学习(倒计时) → 填空 → 背诵 → 默写 → 结果
class HistoryReciteTaskPage extends StatefulWidget {
  final int pointId;
  const HistoryReciteTaskPage({super.key, required this.pointId});

  @override
  State<HistoryReciteTaskPage> createState() => _HistoryReciteTaskPageState();
}

class _HistoryReciteTaskPageState extends State<HistoryReciteTaskPage> {
  // 步骤: learn / fill / recite / dictation / result
  String _step = 'learn';
  HistoryRecitePoint? _point;
  bool _loading = true;

  // 学习倒计时
  int _displaySeconds = 60;
  int _fillThreshold = 100; // 填空达标阈值（设置可调）
  int _reciteThreshold = 70; // 背诵达标阈值（设置可调）
  int _dictationThreshold = 100; // 默写达标阈值（设置可调）
  int _remaining = 0;
  Timer? _timer;
  bool _answerVisible = true;

  // 填空
  final List<TextEditingController> _fillControllers = [];
  final List<bool> _fillCorrect = [];
  bool _fillSubmitted = false;
  double _fillAccuracy = 0;

  // 背诵
  final SpeechService _speechService = SpeechService.I;
  String _recognizedText = '';
  bool _listening = false;
  bool _confirming = false; // 识别文本待用户确认
  TextEditingController? _reciteCtrl; // 确认阶段的识别文本编辑框

  // 默写
  final List<TextEditingController> _dictControllers = [];
  bool _dictSubmitted = false;
  double _dictAccuracy = 0;

  // 结果
  double _reciteAccuracy = 0;
  TextMatchResult? _reciteResult; // 背诵评分结果（含逐句核对与句子通过率）
  Map<String, dynamic>? _result;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _timer?.cancel();
    if (_listening) {
      _speechService.stopListening();
    }
    for (final c in _fillControllers) {
      c.dispose();
    }
    for (final c in _dictControllers) {
      c.dispose();
    }
    _reciteCtrl?.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final today = await HistoryReciteService.I.getToday();
      HistoryRecitePoint? found;
      for (final item in [...today.newPoints, ...today.reviewPoints]) {
        if (item.point.id == widget.pointId) {
          found = item.point;
          break;
        }
      }
      if (found == null) {
        // 任选题（如重做历史题）：从全部列表取
        final page = await HistoryReciteService.I.getPoints(page: 1, size: 500);
        for (final item in (page['list'] as List)) {
          final p = HistoryRecitePoint.fromJson(
              (item as Map<String, dynamic>)['point'] as Map<String, dynamic>);
          if (p.id == widget.pointId) {
            found = p;
            break;
          }
        }
      }
      final settings = today.settings;
      if (mounted) {
        setState(() {
          _point = found;
          _displaySeconds = settings.displaySeconds;
          _remaining = settings.displaySeconds;
          _fillThreshold = settings.fillThreshold;
          _reciteThreshold = settings.reciteThreshold;
          _dictationThreshold = settings.dictationThreshold;
          _loading = false;
          _initFill(found);
          _initDict(found);
        });
        _startCountdown();
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('加载失败: $e')));
      }
    }
  }

  void _initFill(HistoryRecitePoint? point) {
    _fillControllers.clear();
    _fillCorrect.clear();
    if (point == null) return;
    for (final _ in point.blanks) {
      _fillControllers.add(TextEditingController());
      _fillCorrect.add(false);
    }
  }

  void _initDict(HistoryRecitePoint? point) {
    _dictControllers.clear();
    if (point == null) return;
    for (final _ in point.fullLines) {
      _dictControllers.add(TextEditingController());
    }
  }

  void _startCountdown() {
    _timer?.cancel();
    if (_displaySeconds <= 0) {
      setState(() => _answerVisible = false);
      return;
    }
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_remaining <= 1) {
        _timer?.cancel();
        setState(() => _answerVisible = false);
      } else {
        setState(() => _remaining--);
      }
    });
  }

  /// 未达标重试：重置所有步骤状态，从学习步重新走一遍
  void _resetForRetry() {
    _timer?.cancel();
    for (final c in _fillControllers) {
      c.clear();
    }
    for (final c in _dictControllers) {
      c.clear();
    }
    setState(() {
      _step = 'learn';
      _answerVisible = true;
      _remaining = _displaySeconds;
      _fillSubmitted = false;
      _fillAccuracy = 0;
      _fillCorrect.fillRange(0, _fillCorrect.length, false);
      _recognizedText = '';
      _listening = false;
      _confirming = false;
      _reciteCtrl?.dispose();
      _reciteCtrl = null;
      _reciteAccuracy = 0;
      _reciteResult = null;
      _dictSubmitted = false;
      _dictAccuracy = 0;
      _result = null;
      _submitting = false;
    });
    _startCountdown();
  }

  /// 填空判定：单空答案用 LCS 覆盖率 >= 0.8 判对
  bool _checkBlank(String user, String answer) {
    final userNorm = TextMatcher.normalize(user.trim());
    final ansNorm = TextMatcher.normalize(answer);
    if (userNorm.isEmpty) return false;
    if (userNorm == ansNorm) return true;
    final (_, _, ratio) = TextMatcher.lcsCompare(userNorm, ansNorm);
    return ratio >= 0.8;
  }

  void _submitFill() {
    final blanks = _point!.blanks;
    int correct = 0;
    int validCount = 0;
    for (int i = 0; i < blanks.length; i++) {
      if (TextMatcher.normalize(blanks[i]).isEmpty) {
        // 纯标点/空占位答案无法判分，跳过该空（不占分母、不判错）
        _fillCorrect[i] = true;
        continue;
      }
      validCount++;
      final ok = _checkBlank(_fillControllers[i].text, blanks[i]);
      _fillCorrect[i] = ok;
      if (ok) correct++;
    }
    setState(() {
      _fillSubmitted = true;
      _fillAccuracy = validCount == 0 ? 0 : correct * 100.0 / validCount;
    });
  }

  Future<void> _startRecite() async {
    setState(() {
      _step = 'recite';
      _listening = true;
      _recognizedText = '';
    });
    try {
      final available = await _speechService.init();
      if (!available) {
        if (mounted) {
          setState(() {
            _listening = false;
            _step = 'fill';
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('语音功能不可用，请检查麦克风权限')),
          );
        }
        return;
      }
      await _speechService.startListening((text) {
        if (mounted) setState(() => _recognizedText = text);
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _listening = false;
          _step = 'fill';
        });
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('语音识别不可用: $e')));
      }
    }
  }

  /// 停止录音 → 展示识别文本，等待用户确认后再评分
  Future<void> _submitRecite() async {
    final text = await _speechService.stopListening();
    if (mounted && text != null && text.isNotEmpty) {
      setState(() => _recognizedText = text);
    }
    if (_recognizedText.trim().isEmpty) {
      if (mounted) {
        setState(() => _listening = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('未识别到内容，请重试')),
        );
      }
      return;
    }
    setState(() {
      _listening = false;
      _confirming = true;
      _reciteCtrl?.dispose();
      _reciteCtrl = TextEditingController(text: _recognizedText);
    });
  }

  /// 用户确认识别内容（可编辑）后，再核对正确率（整段逐字核对，不按句拆）
  void _confirmRecite() {
    _reciteCtrl?.dispose();
    _reciteCtrl = null;
    // 整条内容合并为一整段，逐字对比
    final fullText = _point!.fullLines.join(' ');
    final result = TextMatcher.continuousCompare(
        _recognizedText, [fullText],
        usePinyin: true);
    setState(() {
      _reciteAccuracy = result.charAccuracy * 100;
      _reciteResult = result;
      _confirming = false;
      // 留在背诵步骤展示核对结果，由「进入默写」按钮进入下一步
    });
  }

  /// 识别内容不对，重新背诵
  void _restartRecite() {
    _reciteCtrl?.dispose();
    _reciteCtrl = null;
    setState(() {
      _confirming = false;
      _recognizedText = '';
    });
    _startRecite();
  }

  void _submitDictation() {
    final lines = _point!.fullLines;
    int matched = 0;
    for (int i = 0; i < lines.length; i++) {
      final (_, _, ratio) =
          TextMatcher.lcsCompare(_dictControllers[i].text, lines[i]);
      if (ratio >= 0.8) matched++;
    }
    setState(() {
      _dictAccuracy = lines.isEmpty ? 0 : matched * 100.0 / lines.length;
      _dictSubmitted = true;
      _step = 'result';
    });
    _submitResult();
  }

  Future<void> _submitResult() async {
    setState(() => _submitting = true);
    try {
      final result = await HistoryReciteService.I.complete(
        pointId: widget.pointId,
        fillAccuracy: _fillAccuracy,
        reciteAccuracy: _reciteAccuracy,
        dictationAccuracy: _dictAccuracy,
      );
      if (mounted) setState(() => _result = result);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('提交失败: $e')));
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        backgroundColor: AppColors.scaffoldBg,
        appBar: AppBar(
            backgroundColor: Colors.transparent,
            foregroundColor: AppColors.secondary,
            elevation: 0),
        body: const Center(
            child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }
    if (_point == null) {
      return Scaffold(
        backgroundColor: AppColors.scaffoldBg,
        appBar: AppBar(
            title: const Text('历史背诵'),
            backgroundColor: Colors.transparent,
            foregroundColor: AppColors.secondary),
        body: const Center(
            child: Text('知识点不存在', style: TextStyle(color: AppColors.textGrey))),
      );
    }
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text('第 ${_point!.seq} 条 · ${_stepLabel()}',
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.secondary,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: _stepIndicator(),
            ),
          ),
        ],
      ),
      body: GradientBackground(
        child: SafeArea(
          child: switch (_step) {
            'learn' => _buildLearnStep(),
            'fill' => _buildFillStep(),
            'recite' => _buildReciteStep(),
            'dictation' => _buildDictationStep(),
            'result' => _buildResultStep(),
            _ => const SizedBox.shrink(),
          },
        ),
      ),
    );
  }

  String _stepLabel() {
    return switch (_step) {
      'learn' => '学习',
      'fill' => '填空',
      'recite' => '背诵',
      'dictation' => '默写',
      'result' => '结果',
      _ => '',
    };
  }

  Widget _stepIndicator() {
    const steps = ['学习', '填空', '背诵', '默写'];
    const keys = ['learn', 'fill', 'recite', 'dictation'];
    // result 步时四灯全亮（已完成全部流程）
    final currentIndex = _step == 'result' ? steps.length : keys.indexOf(_step);
    return Row(
      children: List.generate(steps.length, (i) {
        final active = i <= currentIndex;
        return Container(
          width: 8,
          height: 8,
          margin: const EdgeInsets.only(left: 4),
          decoration: BoxDecoration(
            color: active
                ? AppColors.primary
                : AppColors.textGrey.withOpacity(0.3),
            shape: BoxShape.circle,
          ),
        );
      }),
    );
  }

  // ── 学习步骤：显示完整句（答案可见）+ 倒计时 ──
  Widget _buildLearnStep() {
    final rows = _point!.blankRows;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        _buildHintCard('先看一遍，记住高亮的内容（${_displaySeconds}s 后自动隐藏答案）'),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.92),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_answerVisible ? _point!.fullTitle : _point!.displayTitle,
                  style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textDark)),
              const SizedBox(height: 12),
              if (_answerVisible)
                ...rows.map((r) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _highlightBlankText(r.rawLine),
                    ))
              else
                ...rows.map((r) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(r.displayLine,
                          style: const TextStyle(
                              fontSize: 14,
                              height: 1.7,
                              color: AppColors.textDark)),
                    )),
            ],
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 50,
          child: ElevatedButton(
            onPressed: () {
              _timer?.cancel();
              setState(() => _step = 'fill');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
            ),
            child: const Text('开始填空',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ),
        ),
      ],
    );
  }

  /// 把句子中的 {答案} 高亮显示（学习步骤）
  /// 学习阶段：答案直接显示在橙色胶囊标签里，醒目突出
  Widget _highlightBlankText(String line) {
    final regex = RegExp(r'\{([^{}]*)\}');
    final parts = line.split(regex);
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(parts.first,
            style: const TextStyle(
                fontSize: 14, height: 1.7, color: AppColors.textDark)),
        for (int i = 1; i < parts.length; i += 2) ...[
          // 答案胶囊：实心主色底 + 白色粗体答案
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.35),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Text(parts[i],
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Colors.white)),
          ),
          if (i + 1 < parts.length)
            Text(parts[i + 1],
                style: const TextStyle(
                    fontSize: 14, height: 1.7, color: AppColors.textDark)),
        ],
      ],
    );
  }

  // ── 填空步骤 ──
  Widget _buildFillStep() {
    final point = _point!;
    final rows = point.blankRows;
    // 逐行渲染，跨行累积全局空序号（多行题每行空数不同）
    final fillRows = <Widget>[];
    int blankIndex = 0;
    for (final row in rows) {
      final (rowWidget, consumed) =
          _buildFillRow(row.rawLine, row.answers, blankIndex);
      blankIndex += consumed;
      fillRows.add(rowWidget);
      fillRows.add(const SizedBox(height: 12));
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        _buildHintCard('根据记忆填写空缺内容（共 ${point.blanks.length} 空，$_fillThreshold% 达标）'),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.92),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(point.displayTitle,
                  style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textDark)),
              const SizedBox(height: 12),
              ...fillRows,
            ],
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 50,
          child: ElevatedButton(
            onPressed: _fillSubmitted ? null : _submitFill,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              disabledBackgroundColor: Colors.grey.shade300,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
            ),
            child: Text(
                _fillSubmitted
                    ? '填空得分 ${_fillAccuracy.toStringAsFixed(0)} 分，下一步'
                    : '提交填空',
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ),
        ),
        if (_fillSubmitted) ...[
          const SizedBox(height: 12),
          SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: _startRecite,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.subjectEnglish,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('进入背诵',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ],
    );
  }

  /// 把一行（含 {答案}）渲染为 文本 + 输入框 混合行
  /// 返回 (行Widget, 该行渲染的空数)，调用方据此累加全局空序号
  (Widget, int) _buildFillRow(
      String rawLine, List<String> answers, int blankIndex) {
    final regex = RegExp(r'\{([^{}]*)\}');
    final parts = rawLine.split(regex);
    final widgets = <Widget>[];
    int consumed = 0;
    widgets.add(Text(parts.first,
        style: const TextStyle(
            fontSize: 14, height: 1.7, color: AppColors.textDark)));
    for (int i = 1; i < parts.length; i += 2) {
      final idx = blankIndex + consumed;
      consumed++;
      final answer = answers[(i - 1) ~/ 2];
      final blankWidth =
          (answer.length * 19.0 + 44.0).clamp(72.0, 150.0); // 宽度随答案长度自适应
      widgets.add(Container(
        width: blankWidth,
        margin: const EdgeInsets.symmetric(horizontal: 3),
        child: TextField(
          controller: _fillControllers[idx],
          enabled: !_fillSubmitted,
          textAlign: TextAlign.center,
          style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark),
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
                horizontal: 6, vertical: 6),
            hintText: '？',
            hintStyle: const TextStyle(fontSize: 13, color: AppColors.textGrey),
            // 试卷式下划线填空：底部加粗主线，明显醒目
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(
                  color: AppColors.primary.withOpacity(0.55), width: 2),
            ),
            focusedBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: AppColors.primary, width: 2.5),
            ),
            disabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(
                  color: AppColors.primary.withOpacity(0.35), width: 2),
            ),
            errorBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: AppColors.warning, width: 2),
            ),
            focusedErrorBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: AppColors.warning, width: 2.5),
            ),
            errorText: _fillSubmitted && !_fillCorrect[idx]
                ? '正确答案：$answer'
                : null,
            errorStyle: const TextStyle(fontSize: 10, height: 1.2),
            suffixIcon: _fillSubmitted && _fillCorrect[idx]
                ? const Icon(Icons.check_circle,
                    color: Colors.green, size: 16)
                : null,
          ),
        ),
      ));
      if (i + 1 < parts.length) {
        widgets.add(Text(parts[i + 1],
            style: const TextStyle(
                fontSize: 14, height: 1.7, color: AppColors.textDark)));
      }
    }
    return (
      Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: widgets),
      consumed
    );
  }

  // ── 背诵步骤：录音 → 用户确认识别文本 → 逐句核对（不显示原文） ──
  Widget _buildReciteStep() {
    final reviewed = _reciteResult != null;
    final passed = reviewed && _reciteAccuracy >= _reciteThreshold;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        _buildHintCard('凭记忆完整背诵整条内容（共 ${_point!.fullLines.length} 句，不是只背答案），$_reciteThreshold% 达标'),
        const SizedBox(height: 16),
        // 不显示任何内容/标题，只提示是哪一条
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.92),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            children: [
              const Icon(Icons.hearing_rounded,
                  size: 36, color: AppColors.textGrey),
              const SizedBox(height: 10),
              Text('第 ${_point!.seq} 条知识点',
                  style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textDark)),
              const SizedBox(height: 4),
              const Text('内容已隐藏，凭记忆背诵',
                  style: TextStyle(fontSize: 12, color: AppColors.textGrey)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (_confirming)
          // ── 确认阶段：展示识别文本，用户确认或重录 ──
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.92),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('这是您背诵的内容吗？（识别有误可直接修改）',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark)),
                const SizedBox(height: 10),
                TextField(
                  controller: _reciteCtrl,
                  maxLines: 8,
                  minLines: 3,
                  style: const TextStyle(
                      fontSize: 14, height: 1.6, color: AppColors.textDark),
                  onChanged: (v) => _recognizedText = v,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10)),
                    hintText: '识别内容…',
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 46,
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _confirmRecite,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    child: const Text('内容正确，开始核对',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700)),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 46,
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: _restartRecite,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textGrey,
                      side: BorderSide(color: AppColors.textGrey.withOpacity(0.4)),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    child: const Text('识别错了，重新背诵',
                        style: TextStyle(fontSize: 15)),
                  ),
                ),
              ],
            ),
          )
        else if (!_listening && !reviewed)
          GestureDetector(
            onTap: _startRecite,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.92),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                children: [
                  Icon(Icons.mic_none, size: 40, color: AppColors.textGrey),
                  SizedBox(height: 8),
                  Text('点击开始背诵',
                      style: TextStyle(fontSize: 13, color: AppColors.textGrey)),
                ],
              ),
            ),
          )
        else if (_listening)
          GestureDetector(
            onTap: _submitRecite,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                children: [
                  Icon(Icons.graphic_eq, size: 40, color: AppColors.primary),
                  SizedBox(height: 8),
                  Text('正在聆听…点击停止',
                      style: TextStyle(fontSize: 13, color: AppColors.primary)),
                ],
              ),
            ),
          ),
        const SizedBox(height: 20),
        if (reviewed) ...[
          // 整段逐字核对结果（满分 100，达标线 = 设置阈值）
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.92),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text('背诵核对',
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textDark)),
                    const Spacer(),
                    Text(
                        '匹配 ${_reciteResult!.charMatchCount}/${_reciteResult!.charTotalCount} 字 · ${_reciteAccuracy.toStringAsFixed(0)} 分',
                        style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      passed ? Icons.check_circle : Icons.error,
                      size: 18,
                      color: passed ? Colors.green : AppColors.warning,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      passed ? '达标（≥ $_reciteThreshold%）' : '未达标（需 ≥ $_reciteThreshold%）',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: passed ? Colors.green : AppColors.warning),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ..._reciteResult!.lineResults.map((r) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text('您背诵：${r.userLine ?? '（未识别）'}',
                          style: const TextStyle(
                              fontSize: 13,
                              height: 1.5,
                              color: AppColors.textGrey)),
                    )),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: () => setState(() => _step = 'dictation'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.subjectEnglish,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('进入默写',
                  style:
                      TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ],
    );
  }

  // ── 默写步骤（逐句打字对比） ──
  Widget _buildDictationStep() {
    final lines = _point!.fullLines;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        _buildHintCard('逐句默写（共 ${lines.length} 句，$_dictationThreshold% 达标），完成后提交评分'),
        const SizedBox(height: 16),
        for (int i = 0; i < lines.length; i++)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.92),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('第 ${i + 1} 句',
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textGrey)),
                const SizedBox(height: 8),
                TextField(
                  controller: _dictControllers[i],
                  maxLines: 2,
                  style:
                      const TextStyle(fontSize: 14, color: AppColors.textDark),
                  decoration: InputDecoration(
                    hintText: '默写这句话…',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 12),
        SizedBox(
          height: 50,
          child: ElevatedButton(
            onPressed: _dictSubmitted ? null : _submitDictation,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.subjectEnglish,
              foregroundColor: Colors.white,
              disabledBackgroundColor: Colors.grey.shade300,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
            ),
            child: Text(
                _dictSubmitted
                    ? '默写得分 ${_dictAccuracy.toStringAsFixed(0)} 分'
                    : '提交默写',
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ),
        ),
      ],
    );
  }

  // ── 结果步骤 ──
  Widget _buildResultStep() {
    final result = _result;
    if (result == null) {
      // complete 尚未返回（提交中）或提交失败：pending 态，不显示分数结论
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.92),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                const SizedBox(height: 12),
                if (_submitting) ...[
                  const CircularProgressIndicator(color: AppColors.primary),
                  const SizedBox(height: 12),
                  const Text('评分提交中…',
                      style:
                          TextStyle(fontSize: 14, color: AppColors.textGrey)),
                ] else ...[
                  Icon(Icons.cloud_off,
                      size: 48, color: AppColors.textGrey.withOpacity(0.6)),
                  const SizedBox(height: 12),
                  const Text('提交失败，请重试',
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark)),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _submitResult,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      child: const Text('重试提交',
                          style: TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      );
    }
    final passed = result['passed'] == true;
    final earned = ((result['earnedCoins'] as num?) ?? 0).toInt();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.92),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              Icon(passed ? Icons.emoji_events : Icons.replay_circle_filled,
                  size: 64,
                  color: passed ? AppColors.primary : AppColors.warning),
              const SizedBox(height: 12),
              Text(passed ? '通过！' : '未达标，继续加油',
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: passed ? AppColors.primary : AppColors.warning)),
              const SizedBox(height: 16),
              _buildScoreRow('填空', _fillAccuracy, threshold: _fillThreshold.toDouble()),
              const SizedBox(height: 10),
              _buildScoreRow('背诵', _reciteAccuracy, threshold: _reciteThreshold.toDouble()),
              const SizedBox(height: 10),
              _buildScoreRow('默写', _dictAccuracy, threshold: _dictationThreshold.toDouble()),
              if (passed && earned > 0) ...[
                const SizedBox(height: 14),
                // earnedCoins 为余额而非增量，只用于判断是否发过奖，不显示数字
                const Text('金币奖励已到账 🪙',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary)),
              ],
              if (passed && result['graduated'] == true) ...[
                const SizedBox(height: 8),
                const Text('🎓 该知识点已毕业！',
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.warning)),
              ],
              const SizedBox(height: 24),
              if (!passed) ...[
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _resetForRetry,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Text('重新挑战',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700)),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Text(_submitting ? '提交中…' : '返回任务列表',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// 达标色阈值：填空/默写必须 100%，背诵按设置阈值
  Widget _buildScoreRow(String label, double score, {double? threshold}) {
    final passLine = threshold ?? 100;
    final passed = score >= passLine;
    return Row(
      children: [
        Text(label,
            style: const TextStyle(fontSize: 14, color: AppColors.textGrey)),
        const SizedBox(width: 12),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: score / 100,
              minHeight: 8,
              backgroundColor: AppColors.scaffoldBg,
              valueColor: AlwaysStoppedAnimation(
                  passed ? Colors.green : AppColors.warning),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text('${score.toStringAsFixed(0)} 分',
            style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: passed ? Colors.green : AppColors.warning)),
      ],
    );
  }

  Widget _buildHintCard(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(text,
          style: const TextStyle(fontSize: 12, color: AppColors.secondary)),
    );
  }
}
