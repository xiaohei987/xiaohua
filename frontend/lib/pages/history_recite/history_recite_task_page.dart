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

  // 默写
  final List<TextEditingController> _dictControllers = [];
  bool _dictSubmitted = false;
  double _dictAccuracy = 0;

  // 结果
  double _reciteAccuracy = 0;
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
          final p = HistoryRecitePoint.fromJson((item as Map<String, dynamic>)['point'] as Map<String, dynamic>);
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
          _loading = false;
          _initFill(found);
          _initDict(found);
        });
        _startCountdown();
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('加载失败: $e')));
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
    for (int i = 0; i < blanks.length; i++) {
      final ok = _checkBlank(_fillControllers[i].text, blanks[i]);
      _fillCorrect[i] = ok;
      if (ok) correct++;
    }
    setState(() {
      _fillSubmitted = true;
      _fillAccuracy = blanks.isEmpty ? 0 : correct * 100.0 / blanks.length;
    });
  }

  Future<void> _startRecite() async {
    setState(() {
      _listening = true;
      _recognizedText = '';
    });
    try {
      await _speechService.init();
      await _speechService.startListening((text) {
        if (mounted) setState(() => _recognizedText = text);
      });
    } catch (e) {
      if (mounted) {
        setState(() => _listening = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('语音识别不可用: $e')));
      }
    }
  }

  Future<void> _submitRecite() async {
    final text = await _speechService.stopListening();
    if (mounted && text != null && text.isNotEmpty) {
      setState(() => _recognizedText = text);
    }
    final result = TextMatcher.continuousCompare(_recognizedText, _point!.fullLines, usePinyin: true);
    setState(() {
      _reciteAccuracy = result.charAccuracy * 100;
      _listening = false;
      _step = 'dictation';
    });
  }

  void _submitDictation() {
    final lines = _point!.fullLines;
    int matched = 0;
    for (int i = 0; i < lines.length; i++) {
      final (_, _, ratio) = TextMatcher.lcsCompare(_dictControllers[i].text, lines[i]);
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
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('提交失败: $e')));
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
        appBar: AppBar(backgroundColor: Colors.transparent, foregroundColor: AppColors.secondary, elevation: 0),
        body: const Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }
    if (_point == null) {
      return Scaffold(
        backgroundColor: AppColors.scaffoldBg,
        appBar: AppBar(title: const Text('历史背诵'), backgroundColor: Colors.transparent, foregroundColor: AppColors.secondary),
        body: const Center(child: Text('知识点不存在', style: TextStyle(color: AppColors.textGrey))),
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
    final currentIndex = keys.indexOf(_step);
    return Row(
      children: List.generate(steps.length, (i) {
        final active = i <= currentIndex;
        return Container(
          width: 8,
          height: 8,
          margin: const EdgeInsets.only(left: 4),
          decoration: BoxDecoration(
            color: active ? AppColors.primary : AppColors.textGrey.withOpacity(0.3),
            shape: BoxShape.circle,
          ),
        );
      }),
    );
  }

  // ── 学习步骤：显示完整句（答案可见）+ 倒计时 ──
  Widget _buildLearnStep() {
    final lines = _point!.fullLines;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        _buildHintCard('先看一遍，记住加粗的空缺内容（${_displaySeconds}s 后自动隐藏）'),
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
              Text(_point!.title,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textDark)),
              const SizedBox(height: 12),
              if (_answerVisible)
                ...lines.map((l) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _highlightBlankText(l),
                    ))
              else
                ...lines.map((l) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text('· $l',
                          style: const TextStyle(fontSize: 14, height: 1.7, color: AppColors.textDark)),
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
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: const Text('开始填空', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ),
        ),
      ],
    );
  }

  /// 把句子中的 {答案} 高亮显示（学习步骤）
  Widget _highlightBlankText(String line) {
    final regex = RegExp(r'\{([^{}]*)\}');
    final parts = line.split(regex);
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(parts.first, style: const TextStyle(fontSize: 14, height: 1.7, color: AppColors.textDark)),
        for (int i = 1; i < parts.length; i += 2) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.15),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(parts[i],
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.primary)),
          ),
          if (i + 1 < parts.length)
            Text(parts[i + 1], style: const TextStyle(fontSize: 14, height: 1.7, color: AppColors.textDark)),
        ],
      ],
    );
  }

  // ── 填空步骤 ──
  Widget _buildFillStep() {
    final point = _point!;
    final rows = point.blankRows;
    int blankIndex = 0;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        _buildHintCard('根据记忆填写空缺内容（共 ${point.blanks.length} 空）'),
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
              Text(point.title,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textDark)),
              const SizedBox(height: 12),
              for (final row in rows) ...[
                _buildFillRow(row.rawLine, row.answers, blankIndex),
                const SizedBox(height: 12),
              ],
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
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: Text(_fillSubmitted ? '填空得分 ${_fillAccuracy.toStringAsFixed(0)} 分，下一步' : '提交填空',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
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
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('进入背诵', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ],
    );
  }

  /// 把一行（含 {答案}）渲染为 文本 + 输入框 混合行
  Widget _buildFillRow(String rawLine, List<String> answers, int blankIndex) {
    final regex = RegExp(r'\{([^{}]*)\}');
    final parts = rawLine.split(regex);
    final widgets = <Widget>[];
    widgets.add(Text(parts.first, style: const TextStyle(fontSize: 14, height: 1.7, color: AppColors.textDark)));
    for (int i = 1; i < parts.length; i += 2) {
      final idx = blankIndex++;
      widgets.add(Container(
        width: 90,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        child: TextField(
          controller: _fillControllers[idx],
          enabled: !_fillSubmitted,
          style: const TextStyle(fontSize: 14, color: AppColors.textDark),
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            errorText: _fillSubmitted && !_fillCorrect[idx] ? '正确答案：${answers[(i - 1) ~/ 2]}' : null,
            errorStyle: const TextStyle(fontSize: 10),
            suffixIcon: _fillSubmitted && _fillCorrect[idx]
                ? const Icon(Icons.check_circle, color: Colors.green, size: 16)
                : null,
          ),
        ),
      ));
      if (i + 1 < parts.length) {
        widgets.add(Text(parts[i + 1],
            style: const TextStyle(fontSize: 14, height: 1.7, color: AppColors.textDark)));
      }
    }
    return Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: widgets);
  }

  // ── 背诵步骤（复用语音识别 + LCS 对比） ──
  Widget _buildReciteStep() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        _buildHintCard('对着麦克风完整背诵一遍，系统会逐句对比评分'),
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
              Text(_point!.title,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textDark)),
              const SizedBox(height: 12),
              ..._point!.fullLines.map((l) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text('· $l',
                        style: const TextStyle(fontSize: 14, height: 1.7, color: AppColors.textGrey)),
                  )),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _listening ? AppColors.primary.withOpacity(0.08) : Colors.white.withOpacity(0.92),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Icon(
                _listening ? Icons.graphic_eq : Icons.mic_none,
                size: 40,
                color: _listening ? AppColors.primary : AppColors.textGrey,
              ),
              const SizedBox(height: 8),
              Text(_listening ? '正在聆听…' : '点击开始背诵',
                  style: const TextStyle(fontSize: 13, color: AppColors.textGrey)),
              if (_recognizedText.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(_recognizedText,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 13, height: 1.5, color: AppColors.textDark)),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 50,
          child: ElevatedButton(
            onPressed: _listening ? _submitRecite : (_recognizedText.isNotEmpty ? _submitRecite : null),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              disabledBackgroundColor: Colors.grey.shade300,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: Text(_listening ? '停止并评分' : '提交背诵',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ),
        ),
      ],
    );
  }

  // ── 默写步骤（逐句打字对比） ──
  Widget _buildDictationStep() {
    final lines = _point!.fullLines;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        _buildHintCard('逐句默写（共 ${lines.length} 句），完成后提交评分'),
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
                Text('第 ${i + 1} 句', style: const TextStyle(fontSize: 12, color: AppColors.textGrey)),
                const SizedBox(height: 8),
                TextField(
                  controller: _dictControllers[i],
                  maxLines: 2,
                  style: const TextStyle(fontSize: 14, color: AppColors.textDark),
                  decoration: InputDecoration(
                    hintText: '默写这句话…',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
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
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: Text(_dictSubmitted ? '默写得分 ${_dictAccuracy.toStringAsFixed(0)} 分' : '提交默写',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ),
        ),
      ],
    );
  }

  // ── 结果步骤 ──
  Widget _buildResultStep() {
    final result = _result;
    final passed = result?['passed'] == true;
    final earned = ((result?['earnedCoins'] as num?) ?? 0).toInt();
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
                  size: 64, color: passed ? AppColors.primary : AppColors.warning),
              const SizedBox(height: 12),
              Text(passed ? '通过！' : '未达标，继续加油',
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: passed ? AppColors.primary : AppColors.warning)),
              const SizedBox(height: 16),
              _buildScoreRow('填空', _fillAccuracy),
              const SizedBox(height: 10),
              _buildScoreRow('背诵', _reciteAccuracy),
              const SizedBox(height: 10),
              _buildScoreRow('默写', _dictAccuracy),
              if (passed && earned > 0) ...[
                const SizedBox(height: 14),
                Text('+$earned 金币', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.primary)),
              ],
              if (passed && result != null && result['graduated'] == true) ...[
                const SizedBox(height: 8),
                const Text('🎓 该知识点已毕业！',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.warning)),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Text(_submitting ? '提交中…' : '返回任务列表',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildScoreRow(String label, double score) {
    return Row(
      children: [
        Text(label, style: const TextStyle(fontSize: 14, color: AppColors.textGrey)),
        const SizedBox(width: 12),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: score / 100,
              minHeight: 8,
              backgroundColor: AppColors.scaffoldBg,
              valueColor: AlwaysStoppedAnimation(score >= 60 ? Colors.green : AppColors.warning),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text('${score.toStringAsFixed(0)} 分',
            style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: score >= 60 ? Colors.green : AppColors.warning)),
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
      child: Text(text, style: const TextStyle(fontSize: 12, color: AppColors.secondary)),
    );
  }
}
