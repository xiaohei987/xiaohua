import 'package:flutter/material.dart';
import '../../config/app_colors.dart';
import '../../models/geography_recite/geography_recite_point.dart';
import '../../services/geography_recite_service.dart';
import '../../services/anti_cheat_service.dart';
import '../../services/speech_service.dart';
import '../../utils/text_matcher.dart';
import '../../widgets/recite_question_images.dart';
import '../../widgets/recite_error_review.dart';
import '../../widgets/anti_cheat_widgets.dart';

/// 地理背诵单题三步流程页：学习 → 填空 → 背诵 → 默写 → 结果
class GeographyReciteTaskPage extends StatefulWidget {
  final int pointId;
  const GeographyReciteTaskPage({super.key, required this.pointId});

  @override
  State<GeographyReciteTaskPage> createState() =>
      _GeographyReciteTaskPageState();
}

class _GeographyReciteTaskPageState extends State<GeographyReciteTaskPage> {
  // 步骤: learn / fill / recite / dictation / result
  String _step = 'learn';
  GeographyRecitePoint? _point;
  bool _loading = true;

  int _fillThreshold = 100; // 填空达标阈值（设置可调）
  int _reciteThreshold = 70; // 背诵达标阈值（设置可调）
  int _dictationThreshold = 100; // 默写达标阈值（设置可调）

  // 填空
  final List<TextEditingController> _fillControllers = [];
  final List<bool> _fillCorrect = [];
  bool _fillSubmitted = false;
  double _fillAccuracy = 0;

  // 背诵
  final SpeechService _speechService = SpeechService.I;
  final AntiCheatController _antiCheat = AntiCheatController();
  bool _antiCheatDialogShowing = false;
  String _recognizedText = '';
  bool _listening = false;
  bool _confirming = false; // 识别文本待用户确认（只读展示，不可编辑）

  // 默写
  final List<TextEditingController> _dictControllers = [];
  bool _dictSubmitted = false;
  bool _dictStarted = false; // 是否已点「开始默写」（之前先看原文）
  double _dictAccuracy = 0;
  TextMatchResult? _dictationResult;

  // 结果
  double _reciteAccuracy = 0;
  TextMatchResult? _reciteResult; // 背诵评分结果（含逐句核对与句子通过率）
  Map<String, dynamic>? _result;
  bool _submitting = false;

  // ── 讲义纸面样式常量 ──
  // 答案淡黄荧光（像在讲义上划重点），纸面细边线，挖空 {答案} 正则
  static const Color _answerHighlight = Color(0xFFFFF1B8);
  static const Color _paperLine = Color(0xFFE4DCCB);
  static final RegExp _blankRe = RegExp(r'\{([^{}]*)\}');

  @override
  void initState() {
    super.initState();
    _antiCheat.onAttentionNeeded = _showAntiCheatAttention;
    _load();
  }

  @override
  void dispose() {
    // 无条件请求停止：录音可能正处于启动过程中（页面 _listening 还是 false），
    // SpeechService 会在启动完成后立即停止，避免麦克风无人认领地常开
    _speechService.stopListening();
    for (final c in _fillControllers) {
      c.dispose();
    }
    for (final c in _dictControllers) {
      c.dispose();
    }
    _antiCheat.dispose();
    super.dispose();
  }

  Future<void> _startProtectedAssessment() async {
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.shield_outlined,
            color: AppColors.subjectGeography, size: 34),
        title: const Text('开始防作弊监考'),
        content:
            const Text('进入测试后将禁止截屏和录屏。切换应用或进入分屏会被记录，并立即通知监考人；达到违规上限后本次闯关终止。'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('暂不开始')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('我已了解')),
        ],
      ),
    );
    if (accepted != true || !mounted) return;
    if (!_point!.isTable && !await _speechService.init()) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('请先允许麦克风权限再开始测试')));
      }
      return;
    }
    try {
      await _antiCheat.start(subject: 'geography', pointId: widget.pointId);
      if (!mounted || _antiCheat.terminated) return;
      if (_point!.blanks.isEmpty && !_point!.isTable) {
        _enterRecite();
      } else {
        setState(() => _step = 'fill');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('无法开始监考，请检查网络后重试：$e')));
      }
    }
  }

  void _showAntiCheatAttention() {
    if (!mounted || _antiCheatDialogShowing || !_antiCheat.consumeAttention()) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || _antiCheatDialogShowing) return;
      _antiCheatDialogShowing = true;
      final terminated = _antiCheat.terminated;
      await showDialog<void>(
        context: context,
        barrierDismissible: !terminated,
        builder: (context) => AlertDialog(
          icon: Icon(
              terminated ? Icons.gpp_bad_outlined : Icons.warning_amber_rounded,
              color: AppColors.error,
              size: 36),
          title: Text(terminated ? '本次闯关已终止' : '检测到违规操作'),
          content: Text(terminated
              ? '已达到 ${_antiCheat.maxViolations} 次违规上限，本次不计成绩。你可以立即重新挑战。'
              : '本次违规已记录并通知监考人。当前 ${_antiCheat.violationCount}/${_antiCheat.maxViolations} 次，剩余 ${_antiCheat.remainingViolations} 次。'),
          actions: [
            FilledButton(
                onPressed: () => Navigator.pop(context),
                child: Text(terminated ? '重新学习' : '继续答题'))
          ],
        ),
      );
      _antiCheatDialogShowing = false;
      if (terminated && mounted) {
        _resetForRetry();
        _antiCheat.resetForRetry();
      }
    });
  }

  Future<void> _load() async {
    try {
      final today = await GeographyReciteService.I.getToday();
      GeographyRecitePoint? found;
      for (final item in [...today.newPoints, ...today.reviewPoints]) {
        if (item.point.id == widget.pointId) {
          found = item.point;
          break;
        }
      }
      if (found == null) {
        // 任选题（如重做历史题）：从全部列表取
        final page =
            await GeographyReciteService.I.getPoints(page: 1, size: 500);
        for (final item in (page['list'] as List)) {
          final p = GeographyRecitePoint.fromJson(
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
          _fillThreshold = settings.fillThreshold;
          _reciteThreshold = settings.reciteThreshold;
          _dictationThreshold = settings.dictationThreshold;
          _loading = false;
          _initFill(found);
          _initDict(found);
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('加载失败: $e')));
      }
    }
  }

  void _initFill(GeographyRecitePoint? point) {
    _fillControllers.clear();
    _fillCorrect.clear();
    if (point == null) return;
    for (final _ in point.blanks) {
      _fillControllers.add(TextEditingController());
      _fillCorrect.add(false);
    }
  }

  void _initDict(GeographyRecitePoint? point) {
    _dictControllers.clear();
    if (point == null) return;
    for (final _ in point.fullLines) {
      _dictControllers.add(TextEditingController());
    }
  }

  /// 未达标重试：重置所有步骤状态，从学习步重新走一遍
  void _resetForRetry() {
    for (final c in _fillControllers) {
      c.clear();
    }
    for (final c in _dictControllers) {
      c.clear();
    }
    setState(() {
      _step = 'learn';
      _fillSubmitted = false;
      _fillAccuracy = 0;
      _fillCorrect.fillRange(0, _fillCorrect.length, false);
      _recognizedText = '';
      _listening = false;
      _confirming = false;
      _reciteAccuracy = 0;
      _reciteResult = null;
      _dictSubmitted = false;
      _dictStarted = false;
      _dictAccuracy = 0;
      _dictationResult = null;
      _result = null;
      _submitting = false;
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
      // 0 个可判分的空（如无填空标记的表格题）视为填空不适用，记满分，
      // 否则表格题走 _finishTableFill 时 fill=0 永远无法达标
      _fillAccuracy = validCount == 0 ? 100 : correct * 100.0 / validCount;
    });
  }

  /// 进入背诵步骤：先展示原文，用户点「开始背诵」后再开始录音
  void _enterRecite() {
    setState(() {
      // Some source points are explanatory text without red fill markers.
      // Treat the fill stage as not applicable instead of making the point impossible to pass.
      if (_point?.blanks.isEmpty ?? false) _fillAccuracy = 100;
      _step = 'recite';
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
            _step = (_point?.blanks.isEmpty ?? false) ? 'learn' : 'fill';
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
          _step = (_point?.blanks.isEmpty ?? false) ? 'learn' : 'fill';
        });
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('语音识别不可用: $e')));
      }
    }
  }

  /// 停止录音 → 展示识别文本，等待用户确认后再评分
  Future<void> _submitRecite() async {
    final text = await _speechService.stopListening(
        antiCheatSessionId: _antiCheat.sessionId);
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
    // stopListening 内含最长 30s 的语音上传，期间用户可能已退出页面
    if (!mounted) return;
    setState(() {
      _listening = false;
      _confirming = true;
    });
  }

  /// 用户确认识别内容（只读）后，再核对正确率（整段逐字核对，不按句拆）
  void _confirmRecite() {
    // 语音识别通常没有换行，使用连续匹配按正确答案的句子边界拆分结果。
    final result = TextMatcher.continuousCompare(
        _recognizedText, _point!.fullLines,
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
    setState(() {
      _confirming = false;
      _recognizedText = '';
    });
    _startRecite();
  }

  void _submitDictation() {
    final lines = _point!.fullLines;
    final result = TextMatcher.lineByLineCompare(
      _dictControllers.map((controller) => controller.text).toList(),
      lines,
    );
    final matchedLines = result.lineResults
        .take(lines.length)
        .where((line) =>
            !line.isMissing && !line.isExtra && line.charAccuracy >= 0.8)
        .length;
    setState(() {
      _dictAccuracy = lines.isEmpty ? 0 : matchedLines * 100.0 / lines.length;
      _dictationResult = result;
      _dictSubmitted = true;
    });
  }

  void _finishDictation() {
    setState(() => _step = 'result');
    _submitResult();
  }

  List<ReciteErrorItem> _fillErrorItems() {
    if (_point == null || !_fillSubmitted) return const [];
    final items = <ReciteErrorItem>[];
    for (int i = 0; i < _point!.blanks.length; i++) {
      if (!_fillCorrect[i] &&
          TextMatcher.normalize(_point!.blanks[i]).isNotEmpty) {
        items.add(ReciteErrorItem.fromBlank(
          index: i + 1,
          correctText: _point!.blanks[i],
          userText: _fillControllers[i].text,
        ));
      }
    }
    return items;
  }

  /// 表格题：只考填空，提交后直接出结果。背/默写记满分（不参与达标，结果页也不显示），
  /// 最终达标只取决于填空分（后端 isPassed(fill,100,100) ⇒ fill≥阈值）。
  void _finishTableFill() {
    setState(() {
      _reciteAccuracy = 100;
      _dictAccuracy = 100;
      _step = 'result';
    });
    _submitResult();
  }

  Future<void> _submitResult() async {
    // 提交含网络请求（违规同步+完成上报），双击会重复结算
    if (_submitting) return;
    setState(() => _submitting = true);
    try {
      await _antiCheat.flushPending(requireSuccess: true);
      if (_antiCheat.terminated || _antiCheat.sessionId == null) {
        throw StateError('本次闯关已终止，请重新挑战');
      }
      final result = await GeographyReciteService.I.complete(
        pointId: widget.pointId,
        sessionId: _antiCheat.sessionId!,
        fillAnswers: _fillControllers.map((c) => c.text).toList(),
        speechResultId: _speechService.lastSpeechResultId,
        dictationAnswers: _dictControllers.map((c) => c.text).toList(),
      );
      await _antiCheat.finish();
      if (mounted) {
        setState(() {
          _fillAccuracy =
              (result['fillAccuracy'] as num?)?.toDouble() ?? _fillAccuracy;
          _reciteAccuracy =
              (result['reciteAccuracy'] as num?)?.toDouble() ?? _reciteAccuracy;
          _dictAccuracy = (result['dictationAccuracy'] as num?)?.toDouble() ??
              _dictAccuracy;
          _result = result;
        });
      }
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
            title: const Text('地理背诵'),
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
              padding: const EdgeInsets.only(right: 8),
              child:
                  Center(child: AntiCheatStatusBadge(controller: _antiCheat))),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: _stepIndicator(),
            ),
          ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: Container(
              color: AppColors.readPageBg,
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
          ),
          AntiCheatMultiWindowBlocker(controller: _antiCheat),
        ],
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
    // 表格题只考 学习→填空 两步（不背/默写）
    final isTable = _point?.isTable ?? false;
    final keys =
        isTable ? ['learn', 'fill'] : ['learn', 'fill', 'recite', 'dictation'];
    // result 步时全亮（已完成全部流程）
    final currentIndex = _step == 'result' ? keys.length : keys.indexOf(_step);
    return Row(
      children: List.generate(keys.length, (i) {
        final active = i <= currentIndex;
        return Container(
          width: 8,
          height: 8,
          margin: const EdgeInsets.only(left: 4),
          decoration: BoxDecoration(
            color: active
                ? AppColors.subjectGeography
                : AppColors.textGrey.withOpacity(0.3),
            shape: BoxShape.circle,
          ),
        );
      }),
    );
  }

  // ── 学习步骤：讲义纸面——章节色标 + 编号/★ + 正文(答案淡黄高亮) + 表格网格 ──
  Widget _buildLearnStep() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        _buildPaperCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildChapterBand(),
              const SizedBox(height: 12),
              ..._buildWorksheetBlocks(),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 50,
          child: ElevatedButton(
            onPressed: _antiCheat.starting ? null : _startProtectedAssessment,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.subjectGeography,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(
                _point!.blanks.isEmpty && !_point!.isTable ? '开始背诵' : '开始填空',
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ),
        ),
      ],
    );
  }

  /// 讲义正文 blocks（章节标题/正文/表格，答案高亮）。学习/背诵预览/默写预览复用。
  List<Widget> _buildWorksheetBlocks() {
    final blocks = _point!.worksheetBlocks;
    final bodyChildren = <Widget>[];
    for (int i = 0; i < blocks.length; i++) {
      final b = blocks[i];
      if (b.isTable) {
        bodyChildren.add(const SizedBox(height: 6));
        bodyChildren.add(_buildTableLearn(b.rows!));
      } else {
        final isHeading = i == 0;
        bodyChildren.add(Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: _buildAnnotatedLine(
            b.textLine!,
            reveal: true,
            fontSize: isHeading ? 16 : 14.5,
            bold: isHeading,
          ),
        ));
      }
    }
    return bodyChildren;
  }

  /// 讲义行渲染：{答案} 在 reveal 时为淡黄荧光高亮，否则为下划线空格（挖空版样式）。
  /// 纯标点/空占位去花括号当普通文本。
  Widget _buildAnnotatedLine(String line,
      {required bool reveal, double fontSize = 14.5, bool bold = false}) {
    final base = TextStyle(
        fontSize: fontSize,
        height: 1.75,
        fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
        color: AppColors.textDark);
    final spans = <InlineSpan>[];
    int last = 0;
    for (final m in _blankRe.allMatches(line)) {
      if (m.start > last) {
        spans.add(TextSpan(text: line.substring(last, m.start)));
      }
      final ans = m.group(1)!;
      if (TextMatcher.normalize(ans).isEmpty) {
        spans.add(TextSpan(text: ans));
      } else if (reveal) {
        spans.add(TextSpan(
            text: ans,
            style: const TextStyle(
                fontWeight: FontWeight.w800,
                backgroundColor: _answerHighlight,
                color: AppColors.textDark)));
      } else {
        spans.add(TextSpan(
            text: '＿' * ans.length.clamp(2, 8),
            style: const TextStyle(
                color: AppColors.textGrey,
                decoration: TextDecoration.underline,
                decorationColor: AppColors.textGrey)));
      }
      last = m.end;
    }
    if (last < line.length) spans.add(TextSpan(text: line.substring(last)));
    if (spans.isEmpty) spans.add(TextSpan(text: line));
    return RichText(text: TextSpan(style: base, children: spans));
  }

  /// 学习步表格：带边框网格，表头行浅底加粗，单元格内答案按 reveal 高亮/挖空。
  Widget _buildTableLearn(List<List<String>> rows) {
    return _buildTable(
      rows,
      cellBuilder: (raw, isHeader) => _buildAnnotatedLine(raw,
          reveal: true, fontSize: 12.5, bold: isHeader),
    );
  }

  // ── 填空步骤：讲义纸——正文行内联下划线填空；表格「看表填空」（只读网格 + 编号填空列表）──
  Widget _buildFillStep() {
    final point = _point!;
    final blocks = point.worksheetBlocks;
    final bodyChildren = <Widget>[];
    int blankIndex = 0;
    for (int i = 0; i < blocks.length; i++) {
      final b = blocks[i];
      if (b.isTable) {
        final (grid, consumed) = _buildTableFill(b.rows!, blankIndex);
        bodyChildren.add(const SizedBox(height: 6));
        bodyChildren.add(grid);
        blankIndex += consumed;
      } else {
        final isHeading = i == 0;
        final (rowWidget, consumed) =
            _buildFillRow(b.textLine!, blankIndex, isHeading: isHeading);
        blankIndex += consumed;
        bodyChildren.add(Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: rowWidget,
        ));
      }
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        _buildHintCard(
            '根据记忆填写空缺（共 ${point.blanks.length} 空，$_fillThreshold% 达标）'),
        const SizedBox(height: 12),
        _buildPaperCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildChapterBand(),
              const SizedBox(height: 12),
              ...bodyChildren,
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 50,
          child: ElevatedButton(
            onPressed: _fillSubmitted ? null : _submitFill,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.subjectGeography,
              foregroundColor: Colors.white,
              disabledBackgroundColor: Colors.grey.shade300,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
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
              // 表格题只考填空，直接出结果；普通题进入背诵（先看原文，再开始背诵）
              onPressed: _point!.isTable ? _finishTableFill : _enterRecite,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.subjectGeography,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(_point!.isTable ? '提交并查看结果' : '进入背诵',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ],
    );
  }

  /// 一行（含 {答案}）渲染为 文本 + 内联下划线输入框；返回（行Widget, 消耗的空数）。
  /// 用 allMatches 遍历空位（不能用 split：Dart 的 split 不返回捕获组，会漏掉一半空）。
  (Widget, int) _buildFillRow(String rawLine, int blankIndex,
      {bool isHeading = false}) {
    final widgets = <Widget>[];
    int consumed = 0;
    int last = 0;
    final baseStyle = TextStyle(
        fontSize: isHeading ? 16 : 14.5,
        height: 1.7,
        fontWeight: isHeading ? FontWeight.w800 : FontWeight.w500,
        color: AppColors.textDark);
    for (final m in _blankRe.allMatches(rawLine)) {
      if (m.start > last) {
        widgets.add(Text(rawLine.substring(last, m.start), style: baseStyle));
      }
      final idx = blankIndex + consumed;
      final answer = m.group(1)!;
      consumed++;
      widgets.add(Container(
        margin: const EdgeInsets.symmetric(horizontal: 3),
        child: _fillTextField(idx, answer),
      ));
      last = m.end;
    }
    if (last < rawLine.length) {
      widgets.add(Text(rawLine.substring(last), style: baseStyle));
    }
    if (widgets.isEmpty) widgets.add(Text(rawLine, style: baseStyle));
    return (
      Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: widgets),
      consumed
    );
  }

  /// 填空输入框本体（提交后展示对错与正确答案）。
  /// showFeedback=false 时不显示 errorText/suffixIcon，供表格单元格内联使用（窄列不挤）。
  TextField _fillTextFieldCore(int idx, String answer,
      {bool showFeedback = true}) {
    return TextField(
      controller: _fillControllers[idx],
      enabled: !_fillSubmitted,
      textAlign: TextAlign.center,
      style: const TextStyle(
          fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textDark),
      decoration: InputDecoration(
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        hintText: '？',
        hintStyle: const TextStyle(fontSize: 13, color: AppColors.textGrey),
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(
              color: AppColors.subjectGeography.withOpacity(0.55), width: 2),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.subjectGeography, width: 2.5),
        ),
        disabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(
              color: AppColors.subjectGeography.withOpacity(0.35), width: 2),
        ),
        errorBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.warning, width: 2),
        ),
        focusedErrorBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.warning, width: 2.5),
        ),
        errorText: showFeedback && _fillSubmitted && !_fillCorrect[idx]
            ? '答案：$answer'
            : null,
        errorStyle: const TextStyle(fontSize: 10, height: 1.2),
        suffixIcon: showFeedback && _fillSubmitted && _fillCorrect[idx]
            ? const Icon(Icons.check_circle, color: Colors.green, size: 16)
            : null,
      ),
    );
  }

  /// 试卷式下划线填空输入框（正文行内联用）：SizedBox 限定宽度，
  /// 避免在 Wrap 中无宽度约束导致布局异常。
  Widget _fillTextField(int idx, String answer, {double? width}) {
    final w = width ?? (answer.length * 19.0 + 44.0).clamp(72.0, 150.0);
    return SizedBox(width: w, child: _fillTextFieldCore(idx, answer));
  }

  /// 表格内联填空：每个单元格里的 {答案} 直接渲染成下划线输入框，位置与「学习」
  /// 步高亮完全一致（不再用只读网格+下方编号列表的双份表示）。返回（网格, 消耗空数）。
  /// 列用 FlexColumnWidth（与学习步一致）；单元格用 Text.rich + WidgetSpan，文字可换行、
  /// 输入框内联在答案处，输入框宽度按列数自适应上限，避免窄列溢出。
  (Widget, int) _buildTableFill(List<List<String>> rows, int blankIndex) {
    int idx = blankIndex;
    int consumed = 0;
    final maxCols = rows.fold<int>(0, (a, r) => r.length > a ? r.length : a);
    final table = Table(
      border: TableBorder.all(color: _paperLine, width: 1),
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      columnWidths: {
        for (int i = 0; i < maxCols; i++) i: const FlexColumnWidth(1),
      },
      children: List.generate(rows.length, (ri) {
        final row = rows[ri];
        final isHeader = ri == 0;
        return TableRow(
          children: List.generate(maxCols, (ci) {
            final raw = ci < row.length ? row[ci] : '';
            final (cellWidget, c) =
                _buildFillCell(raw, idx, isHeader: isHeader, maxCols: maxCols);
            idx += c;
            consumed += c;
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
              color: isHeader
                  ? AppColors.subjectGeography.withOpacity(0.10)
                  : null,
              child: cellWidget,
            );
          }),
        );
      }),
    );
    return (table, consumed);
  }

  /// 表格单元格内联渲染：Text.rich 文本段 + WidgetSpan 输入框（提交后为对错文本）。
  /// 文字可在单元格里换行；输入框宽度按 maxCols 自适应上限（列越多越窄），杜绝溢出。
  /// 用 allMatches 遍历空位（不能用 split：Dart 的 split 不返回捕获组，会漏掉一半空）。
  (Widget, int) _buildFillCell(String raw, int blankIndex,
      {bool isHeader = false, required int maxCols}) {
    final cap = maxCols >= 6 ? 40.0 : (maxCols >= 4 ? 56.0 : 90.0);
    final spans = <InlineSpan>[];
    int consumed = 0;
    int last = 0;
    final baseStyle = TextStyle(
        fontSize: 12.5,
        fontWeight: isHeader ? FontWeight.w800 : FontWeight.w500,
        color: AppColors.textDark);
    for (final m in _blankRe.allMatches(raw)) {
      if (m.start > last) {
        spans.add(TextSpan(text: raw.substring(last, m.start)));
      }
      final idx = blankIndex + consumed;
      final answer = m.group(1)!;
      consumed++;
      if (_fillSubmitted) {
        final ok = _fillCorrect[idx];
        spans.add(TextSpan(
            text: answer,
            style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: ok ? Colors.green : AppColors.warning)));
      } else {
        final w = (answer.length * 13.0 + 14.0).clamp(28.0, cap);
        spans.add(WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: SizedBox(
              width: w,
              child: _fillTextFieldCore(idx, answer, showFeedback: false)),
        ));
      }
      last = m.end;
    }
    if (last < raw.length) spans.add(TextSpan(text: raw.substring(last)));
    final widget = spans.isEmpty
        ? const Text('')
        : Text.rich(TextSpan(style: baseStyle, children: spans));
    return (widget, consumed);
  }

  // ── 背诵步骤：录音 → 用户确认识别文本 → 逐句核对（不显示原文） ──
  Widget _buildReciteStep() {
    final reviewed = _reciteResult != null;
    final passed = reviewed && _reciteAccuracy >= _reciteThreshold;
    final previewing = !_listening && !_confirming && !reviewed;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        _buildHintCard(previewing
            ? '先看一遍原文，准备好后点「开始背诵」（共 ${_point!.fullLines.length} 句，$_reciteThreshold% 达标）'
            : '凭记忆完整背诵整条内容（共 ${_point!.fullLines.length} 句，不是只背答案），$_reciteThreshold% 达标'),
        const SizedBox(height: 16),
        if (!previewing) ...[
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
        ],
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
                const Text('这是您刚才背诵的内容（识别结果，不可修改）',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark)),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  constraints: const BoxConstraints(minHeight: 88),
                  alignment: Alignment.topLeft,
                  decoration: BoxDecoration(
                    color: AppColors.textDark.withOpacity(0.03),
                    border:
                        Border.all(color: AppColors.textGrey.withOpacity(0.3)),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: SelectableText(
                    _recognizedText.trim().isEmpty
                        ? '（未识别到内容）'
                        : _recognizedText,
                    style: const TextStyle(
                        fontSize: 14, height: 1.6, color: AppColors.textDark),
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
                    child: const Text('开始核对',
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
                      side: BorderSide(
                          color: AppColors.textGrey.withOpacity(0.4)),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    child:
                        const Text('识别错了，重新背诵', style: TextStyle(fontSize: 15)),
                  ),
                ),
              ],
            ),
          )
        else if (previewing) ...[
          _buildPaperCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildChapterBand(),
                const SizedBox(height: 12),
                ..._buildWorksheetBlocks(),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: _startRecite,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.subjectGeography,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('开始背诵',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            ),
          ),
        ] else if (_listening)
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
                      passed
                          ? '达标（≥ $_reciteThreshold%）'
                          : '未达标（需 ≥ $_reciteThreshold%）',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: passed ? Colors.green : AppColors.warning),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ReciteErrorReviewCard.fromTextMatch(
                  title: '背诵错误核对',
                  result: _reciteResult!,
                ),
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
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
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
        _buildHintCard(_dictStarted
            ? '逐句默写（共 ${lines.length} 句，$_dictationThreshold% 达标），完成后提交评分'
            : '先看一遍原文，准备好后点「开始默写」（共 ${lines.length} 句，$_dictationThreshold% 达标）'),
        const SizedBox(height: 16),
        if (!_dictStarted) ...[
          _buildPaperCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildChapterBand(),
                const SizedBox(height: 12),
                ..._buildWorksheetBlocks(),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: () => setState(() => _dictStarted = true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.subjectEnglish,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('开始默写',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            ),
          ),
        ] else ...[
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
                    readOnly: _dictSubmitted,
                    maxLines: 2,
                    style: const TextStyle(
                        fontSize: 14, color: AppColors.textDark),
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
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700)),
            ),
          ),
          if (_dictSubmitted && _dictationResult != null) ...[
            const SizedBox(height: 16),
            ReciteErrorReviewCard.fromTextMatch(
              title: '默写错误核对',
              result: _dictationResult!,
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _submitting ? null : _finishDictation,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.subjectGeography,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('进入结算',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ],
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
                      onPressed: _submitting ? null : _submitResult,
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
              _buildScoreRow('填空', _fillAccuracy,
                  threshold: _fillThreshold.toDouble()),
              if (_point!.isTable) ...[
                const SizedBox(height: 8),
                const Text('表格题只考填空',
                    style: TextStyle(fontSize: 12, color: AppColors.textGrey)),
              ] else ...[
                const SizedBox(height: 10),
                _buildScoreRow('背诵', _reciteAccuracy,
                    threshold: _reciteThreshold.toDouble()),
                const SizedBox(height: 10),
                _buildScoreRow('默写', _dictAccuracy,
                    threshold: _dictationThreshold.toDouble()),
              ],
              if (_point!.isTable) ...[
                const SizedBox(height: 16),
                ReciteErrorReviewCard(
                  title: '填空错误核对',
                  items: _fillErrorItems(),
                ),
              ] else ...[
                const SizedBox(height: 16),
                ReciteErrorReviewCard(
                  title: '填空错误核对',
                  items: _fillErrorItems(),
                ),
                const SizedBox(height: 12),
                ReciteErrorReviewCard.fromTextMatch(
                  title: '背诵错误核对',
                  result: _reciteResult ??
                      const TextMatchResult(
                        lineResults: [],
                        charMatchCount: 0,
                        charTotalCount: 0,
                        charAccuracy: 0,
                        correctLineCount: 0,
                        totalLineCount: 0,
                      ),
                ),
                const SizedBox(height: 12),
                ReciteErrorReviewCard.fromTextMatch(
                  title: '默写错误核对',
                  result: _dictationResult ??
                      const TextMatchResult(
                        lineResults: [],
                        charMatchCount: 0,
                        charTotalCount: 0,
                        charAccuracy: 0,
                        correctLineCount: 0,
                        totalLineCount: 0,
                      ),
                ),
              ],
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

  /// 讲义纸卡片：白底 + 细边框 + 轻投影（像一张讲义纸）。
  Widget _buildPaperCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _paperLine, width: 1),
        boxShadow: const [
          BoxShadow(
              color: Color(0x14000000), blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: child,
    );
  }

  /// 章节色标条（历史学科棕红），讲义纸顶部标记所属单元。
  Widget _buildChapterBand() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.subjectGeography,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            _point!.chapter,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: Colors.white),
          ),
        ),
        ReciteQuestionImages(
          subject: 'geography',
          sequence: _point!.seq,
          accentColor: AppColors.subjectGeography,
        ),
      ],
    );
  }

  /// 通用表格网格：行数不齐时补空单元格到最大列数；表头行浅底。
  /// cellBuilder 由调用方提供（学习步=高亮/挖空，填空步=下划线空格只读）。
  Widget _buildTable(
    List<List<String>> rows, {
    required Widget Function(String raw, bool isHeader) cellBuilder,
  }) {
    final maxCols = rows.fold<int>(0, (a, r) => r.length > a ? r.length : a);
    return Table(
      border: TableBorder.all(color: _paperLine, width: 1),
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      columnWidths: {
        for (int i = 0; i < maxCols; i++) i: const FlexColumnWidth(1),
      },
      children: List.generate(rows.length, (ri) {
        final row = rows[ri];
        final isHeader = ri == 0;
        return TableRow(
          children: List.generate(maxCols, (ci) {
            final raw = ci < row.length ? row[ci] : '';
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
              color: isHeader
                  ? AppColors.subjectGeography.withOpacity(0.10)
                  : null,
              child: cellBuilder(raw, isHeader),
            );
          }),
        );
      }),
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
