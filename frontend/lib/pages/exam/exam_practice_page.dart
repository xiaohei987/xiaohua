import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_colors.dart';
import '../../config/app_config.dart';
import '../../models/exam/exam_paper.dart';
import '../../models/exam/exam_question.dart';
import '../../models/exam/exam_result.dart';
import '../../services/exam/exam_repository.dart';
import '../../services/task/task_tracker.dart';
import '../../widgets/math_figure_renderer.dart';
import '../../widgets/mixed_math_text.dart';
import '../../widgets/keyboard/keyboard_controller.dart';
import '../../widgets/keyboard/keyboard_scope.dart';
import '../../widgets/keyboard/xiaohua_keyboard.dart';

/// 考试答题页面
class ExamPracticePage extends StatefulWidget {
  final String paperId;
  const ExamPracticePage({super.key, required this.paperId});

  @override
  State<ExamPracticePage> createState() => _ExamPracticePageState();
}

class _ExamPracticePageState extends State<ExamPracticePage> {
  ExamPaper? _paper;
  List<ExamQuestion> _questions = [];
  List<Map<String, dynamic>> _sections = [];
  int _currentSectionIndex = 0;
  ExamResult? _result;
  int _currentIndex = 0;
  bool _loading = true;
  String? _error;

  // 答题状态
  final Map<String, String> _answers = {};
  final Map<String, bool> _submitted = {};
  Timer? _timer;
  int _remainingSeconds = 0; // 倒计时剩余秒数
  bool _timerActive = false; // 防止重复启动定时器

  // 填空题控制器
  final List<TextEditingController> _fillControllers = [];
  // 问答题/简答题控制器（按 questionId 缓存）
  final Map<String, TextEditingController> _textAreaControllers = {};
  // 填空题 FocusNode
  final List<FocusNode> _fillFocusNodes = [];
  // 问答题 FocusNode
  final Map<String, FocusNode> _textAreaFocusNodes = {};

  // 阅读材料展开状态
  bool _readingMaterialExpanded = true;

  // 自定义键盘
  final _keyboardController = XiaohuaKeyboardController();
  final _activeFocusNode = FocusNode();

  /// 为指定 TextEditingController 创建绑定了自定义键盘的 FocusNode。
  FocusNode _createKeyboardFocus(TextEditingController controller) {
    final fn = FocusNode();
    fn.addListener(() {
      if (fn.hasFocus) {
        _keyboardController.attach(controller, fn);
      }
    });
    return fn;
  }

  @override
  void initState() {
    super.initState();
    _loadPaper();
  }

  @override
  void dispose() {
    _timerActive = false;
    _timer?.cancel();
    for (final c in _fillControllers) {
      c.dispose();
    }
    for (final c in _textAreaControllers.values) {
      c.dispose();
    }
    _keyboardController.dispose();
    _activeFocusNode.dispose();
    for (final fn in _fillFocusNodes) {
      fn.dispose();
    }
    for (final fn in _textAreaFocusNodes.values) {
      fn.dispose();
    }
    super.dispose();
  }

  Future<void> _loadPaper() async {
    try {
      final detail = await ExamRepository.I.getPaperDetail(widget.paperId);
      final paper = ExamPaper.fromJson(detail['paper'] as Map<String, dynamic>);
      final questions = (detail['questions'] as List)
          .map((q) => ExamQuestion.fromJson(q as Map<String, dynamic>))
          .toList();

      // 检查是否有未完成的考试
      ExamResult? result;
      final ongoingData = await ExamRepository.I.getOngoingExam();
      if (ongoingData != null) {
        final ongoingPaperId = ongoingData['result']['paperId'] as String?;
        if (ongoingPaperId == widget.paperId) {
          // 恢复已有考试
          result = ExamResult.fromJson(
              ongoingData['result'] as Map<String, dynamic>);
          _restoreAnswers(ongoingData['answers'] as List<dynamic>);
        }
      }

      // 没有已有考试则开始新考试
      if (result == null) {
        if (widget.paperId.startsWith('rand-')) {
          result = await ExamRepository.I.startRandomExam(widget.paperId);
        } else {
          result = await ExamRepository.I.startExam(widget.paperId);
        }
      }

      // 构建大题分类数据
      final sections = _buildSections(questions, paper);

      // 计算剩余时间（考虑已用时间）
      final timeLimitSeconds = paper.timeLimit * 60;
      final elapsedSeconds = result.timeSpent;
      final remaining = timeLimitSeconds - elapsedSeconds;

      setState(() {
        _paper = paper;
        _questions = questions;
        _sections = sections;
        _result = result;
        _remainingSeconds = remaining > 0 ? remaining : 0;
        _loading = false;
      });

      if (remaining <= 0) {
        _autoFinishExam();
      } else {
        _startTimer();
      }
      _initFillControllers();
    } catch (e) {
      // 随机试卷加载失败，可能是旧试卷已被清理
      final isRandomPaper = widget.paperId.startsWith('rand-');
      final errMsg = e.toString();
      setState(() {
        _error = isRandomPaper && errMsg.contains('不存在')
            ? '该试卷已失效，请返回重新生成新试卷'
            : errMsg;
        _loading = false;
      });
    }
  }

  /// 恢复已提交的答案
  void _restoreAnswers(List<dynamic> answers) {
    for (final item in answers) {
      final userAnswer = item['userAnswer'] as String?;
      if (userAnswer != null) {
        final questionId = item['questionId'] as String;
        _answers[questionId] = userAnswer;
        _submitted[questionId] = true;
      }
    }
  }

  void _startTimer() {
    if (_timerActive) return; // 防重复
    _timer?.cancel();
    _timerActive = true;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!_timerActive) return;
      setState(() {
        if (_remainingSeconds > 0) {
          _remainingSeconds--;
        }
      });
      if (_remainingSeconds <= 0) {
        _timer?.cancel();
        _timerActive = false;
        _autoFinishExam();
      }
    });
  }

  void _autoFinishExam() {
    if (_result == null) return;
    _finishExam(autoFinish: true);
  }

  void _initFillControllers() {
    for (final c in _fillControllers) {
      c.dispose();
    }
    _fillControllers.clear();
    for (final fn in _fillFocusNodes) {
      fn.dispose();
    }
    _fillFocusNodes.clear();

    final q = _currentQuestion;
    if (q != null && q.type == ExamQuestionType.fillBlank) {
      final count = _blankCount(q);
      for (int i = 0; i < count; i++) {
        _fillControllers.add(TextEditingController());
        _fillFocusNodes.add(_createKeyboardFocus(_fillControllers.last));
      }
    }
  }

  List<Map<String, dynamic>> _buildSections(
      List<ExamQuestion> questions, ExamPaper paper) {
    // 数学试卷：按题型分组
    if (paper.subjectId == 'math') {
      return _buildMathSections(questions);
    }

    // 历史试卷：按固定模块分组
    if (paper.subjectId == 'history') {
      return _buildHistorySections(questions);
    }

    // 政治试卷：按固定模块分组
    if (paper.subjectId == 'politics') {
      return _buildPoliticsSections(questions);
    }

    // 地理试卷：按固定模块分组
    if (paper.subjectId == 'geography') {
      return _buildGeographySections(questions);
    }

    // 语文试卷：按固定模块分组
    final sectionMap = <String, List<ExamQuestion>>{};
    final sectionOrder = [
      'jiyu',
      'recitation',
      'poem_appreciation',
      'classical_reading',
      'modern_reading',
      'classic_literature'
    ];
    final sectionNames = {
      'jiyu': '一、积累与运用',
      'recitation': '二、古诗文默写',
      'poem_appreciation': '三、古诗词鉴赏',
      'classical_reading': '四、文言文阅读',
      'modern_reading': '五、现代文阅读',
      'classic_literature': '六、名著阅读',
    };

    for (final q in questions) {
      final cat = q.category ?? 'jiyu';
      sectionMap.putIfAbsent(cat, () => []).add(q);
    }

    final sections = <Map<String, dynamic>>[];
    for (final cat in sectionOrder) {
      if (sectionMap.containsKey(cat) && sectionMap[cat]!.isNotEmpty) {
        final qs = sectionMap[cat]!;
        final score = qs.fold<int>(0, (sum, q) => sum + q.score);
        final material = _extractReadingMaterial(qs, cat);
        sections.add({
          'category': cat,
          'name': sectionNames[cat] ?? cat,
          'questions': qs,
          'count': qs.length,
          'score': score,
          'readingMaterial': material,
        });
      }
    }
    return sections;
  }

  List<Map<String, dynamic>> _buildHistorySections(
      List<ExamQuestion> questions) {
    final sectionMap = <String, List<ExamQuestion>>{};
    const sectionOrder = ['history_choice', 'history_fill', 'history_material'];
    const sectionNames = {
      'history_choice': '一、选择题',
      'history_fill': '二、填空题',
      'history_material': '三、材料分析题',
    };

    for (final q in questions) {
      final cat = q.category ?? 'history_choice';
      sectionMap.putIfAbsent(cat, () => []).add(q);
    }

    final sections = <Map<String, dynamic>>[];
    for (final cat in sectionOrder) {
      if (sectionMap.containsKey(cat) && sectionMap[cat]!.isNotEmpty) {
        final qs = sectionMap[cat]!;
        qs.sort((a, b) => a.questionOrder.compareTo(b.questionOrder));
        final score = qs.fold<int>(0, (sum, q) => sum + q.score);
        final material = _extractReadingMaterial(qs, cat);
        sections.add({
          'category': cat,
          'name': sectionNames[cat] ?? cat,
          'questions': qs,
          'count': qs.length,
          'score': score,
          'readingMaterial': material,
        });
      }
    }
    return sections;
  }

  List<Map<String, dynamic>> _buildPoliticsSections(
      List<ExamQuestion> questions) {
    final sectionMap = <String, List<ExamQuestion>>{};
    const sectionOrder = [
      'politics_choice',
      'politics_fill',
      'politics_material'
    ];
    const sectionNames = {
      'politics_choice': '一、选择题',
      'politics_fill': '二、填空题',
      'politics_material': '三、材料分析题',
    };

    for (final q in questions) {
      final cat = q.category ?? 'politics_choice';
      sectionMap.putIfAbsent(cat, () => []).add(q);
    }

    final sections = <Map<String, dynamic>>[];
    for (final cat in sectionOrder) {
      if (sectionMap.containsKey(cat) && sectionMap[cat]!.isNotEmpty) {
        final qs = sectionMap[cat]!;
        qs.sort((a, b) => a.questionOrder.compareTo(b.questionOrder));
        final score = qs.fold<int>(0, (sum, q) => sum + q.score);
        final material = _extractReadingMaterial(qs, cat);
        sections.add({
          'category': cat,
          'name': sectionNames[cat] ?? cat,
          'questions': qs,
          'count': qs.length,
          'score': score,
          'readingMaterial': material,
        });
      }
    }
    return sections;
  }

  List<Map<String, dynamic>> _buildGeographySections(
      List<ExamQuestion> questions) {
    final sectionMap = <String, List<ExamQuestion>>{};
    const sectionOrder = [
      'geography_choice',
      'geography_fill',
      'geography_map'
    ];
    const sectionNames = {
      'geography_choice': '一、选择题',
      'geography_fill': '二、填空题',
      'geography_map': '三、综合分析题',
    };

    for (final q in questions) {
      final cat = q.category ?? 'geography_choice';
      sectionMap.putIfAbsent(cat, () => []).add(q);
    }

    final sections = <Map<String, dynamic>>[];
    for (final cat in sectionOrder) {
      if (sectionMap.containsKey(cat) && sectionMap[cat]!.isNotEmpty) {
        final qs = sectionMap[cat]!;
        qs.sort((a, b) => a.questionOrder.compareTo(b.questionOrder));
        final score = qs.fold<int>(0, (sum, q) => sum + q.score);
        final material = _extractReadingMaterial(qs, cat);
        sections.add({
          'category': cat,
          'name': sectionNames[cat] ?? cat,
          'questions': qs,
          'count': qs.length,
          'score': score,
          'readingMaterial': material,
        });
      }
    }
    return sections;
  }

  List<Map<String, dynamic>> _buildMathSections(List<ExamQuestion> questions) {
    const typeOrder = [1, 4, 2, 5, 3, 6, 7, 8]; // 选择、判断、填空、计算、解答、材料、连线、综合
    const typeNames = {
      1: '选择题',
      2: '填空题',
      3: '解答题',
      4: '判断题',
      5: '计算题',
      6: '材料题',
      7: '连线题',
      8: '综合题',
    };

    final typeMap = <int, List<ExamQuestion>>{};
    for (final q in questions) {
      typeMap.putIfAbsent(q.questionType, () => []).add(q);
    }

    final sections = <Map<String, dynamic>>[];
    int sectionIndex = 1;
    for (final type in typeOrder) {
      if (typeMap.containsKey(type) && typeMap[type]!.isNotEmpty) {
        final qs = typeMap[type]!;
        qs.sort((a, b) => a.questionOrder.compareTo(b.questionOrder));
        final score = qs.fold<int>(0, (sum, q) => sum + q.score);
        sections.add({
          'category': 'math_type_$type',
          'name':
              '${_numberToChinese(sectionIndex)}、${typeNames[type] ?? '综合题'}',
          'questions': qs,
          'count': qs.length,
          'score': score,
          'readingMaterial': null,
        });
        sectionIndex++;
      }
    }
    // 兜底：处理 typeOrder 中未覆盖的题型
    for (final entry in typeMap.entries) {
      if (!typeOrder.contains(entry.key) && entry.value.isNotEmpty) {
        final qs = entry.value;
        qs.sort((a, b) => a.questionOrder.compareTo(b.questionOrder));
        final score = qs.fold<int>(0, (sum, q) => sum + q.score);
        sections.add({
          'category': 'math_type_${entry.key}',
          'name':
              '${_numberToChinese(sectionIndex)}、${typeNames[entry.key] ?? '综合题'}',
          'questions': qs,
          'count': qs.length,
          'score': score,
          'readingMaterial': null,
        });
        sectionIndex++;
      }
    }
    return sections;
  }

  String _numberToChinese(int n) {
    const chars = ['', '一', '二', '三', '四', '五', '六', '七', '八', '九', '十'];
    if (n <= 10) return chars[n];
    if (n < 20) return '十${chars[n - 10]}';
    return '十${chars[n ~/ 10]}${chars[n % 10]}';
  }

  /// 从题目列表中提取阅读材料（文章/原文）
  String? _extractReadingMaterial(
      List<ExamQuestion> questions, String category) {
    // 积累题、默写题、古诗词鉴赏、名著阅读、地理综合分析题不需要阅读材料
    if (category == 'jiyu' ||
        category == 'recitation' ||
        category == 'poem_appreciation' ||
        category == 'classic_literature' ||
        category == 'geography_map') return null;

    final articleKeywords = [
      '阅读下列文段',
      '阅读下面文章',
      '阅读下面文字',
      '阅读下面的文章',
      '阅读下面的文字',
      '阅读下面',
      '（选自',
      '有删改',
      '原文：',
      '原文:',
      '文言文阅读',
      '阅读下面的',
      '阅读选段',
      '阅读下面的文言文',
      '阅读下面的文章，完成题目',
    ];

    // 优先找包含文章特征关键词的题目
    for (final q in questions) {
      if (q.content.length < 50) continue;
      for (final kw in articleKeywords) {
        if (q.content.contains(kw)) {
          return q.content;
        }
      }
    }

    // 没找到则取 content 最长的作为阅读材料（如果够长）
    if (questions.isNotEmpty) {
      final longest = questions
          .reduce((a, b) => a.content.length > b.content.length ? a : b);
      if (longest.content.length > 80) {
        return longest.content;
      }
    }

    return null;
  }

  Map<String, dynamic>? _getCurrentSection() {
    if (_sections.isEmpty) return null;
    final q = _currentQuestion;
    if (q == null) return null;
    for (final section in _sections) {
      final qs = section['questions'] as List<ExamQuestion>;
      if (qs.any((item) => item.questionId == q.questionId)) {
        return section;
      }
    }
    return null;
  }

  ExamQuestion? get _currentQuestion {
    if (_currentIndex >= _questions.length) return null;
    return _questions[_currentIndex];
  }

  int _blankCount(ExamQuestion q) {
    final parts = q.content.split('_________');
    if (parts.length > 1) return parts.length - 1;
    return 1;
  }

  String _getCurrentAnswer() {
    final q = _currentQuestion;
    if (q == null) return '';

    if (q.type == ExamQuestionType.fillBlank) {
      final parts = _fillControllers.map((c) => c.text.trim()).toList();
      // 填空题要求每个空都必须填写
      if (parts.any((s) => s.isEmpty)) {
        return '';
      }
      return parts.join(' ');
    }

    return _answers[q.questionId] ?? '';
  }

  Future<void> _submitCurrent() async {
    final q = _currentQuestion;
    if (q == null || _result == null) return;

    final answer = _getCurrentAnswer();
    if (answer.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请填写所有空的答案')),
      );
      return;
    }

    // 先更新 UI（即时反馈），再异步提交
    setState(() {
      _answers[q.questionId] = answer;
      _submitted[q.questionId] = true;
    });

    try {
      final result = await ExamRepository.I.submitAnswer(
        _result!.resultId,
        q.questionId,
        answer,
      );

      final bool pendingAiGrading =
          result['pendingAiGrading'] as bool? ?? false;

      if (pendingAiGrading && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('答案已保存，交卷后由 AI 智能批改'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      // API 失败，回滚 UI 状态
      setState(() {
        _answers.remove(q.questionId);
        _submitted.remove(q.questionId);
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('提交失败: $e')),
        );
      }
    }
  }

  Future<void> _finishExam({bool autoFinish = false}) async {
    if (_result == null) return;

    if (!autoFinish) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('确认交卷'),
          content:
              Text('已答 ${_submitted.length} / ${_questions.length} 题，确定要交卷吗？'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('继续答题'),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: AppColors.error),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('确认交卷'),
            ),
          ],
        ),
      );

      if (confirmed != true) return;
    }

    _timerActive = false;
    _timer?.cancel();

    try {
      final result = await ExamRepository.I.finishExam(_result!.resultId);
      // 上报任务进度
      TaskTracker.I.onExamComplete(
        result.resultId,
        _paper?.subjectId ?? '',
        result.correctCount,
        result.totalQuestions,
      );
      if (mounted) {
        context.pushReplacement('/exam/result/${result.resultId}');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('交卷失败: $e')),
        );
      }
    }
  }

  void _goToQuestion(int index) {
    if (index < 0 || index >= _questions.length) return;
    final oldSectionIndex = _currentSectionIndex;
    setState(() {
      _currentIndex = index;
      // 更新当前大题索引
      final q = _questions[index];
      for (int i = 0; i < _sections.length; i++) {
        final qs = _sections[i]['questions'] as List<ExamQuestion>;
        if (qs.any((item) => item.questionId == q.questionId)) {
          _currentSectionIndex = i;
          break;
        }
      }
      // 切换大题时重置阅读材料展开状态
      if (_currentSectionIndex != oldSectionIndex) {
        _readingMaterialExpanded = true;
      }
    });
    _initFillControllers();

    // 恢复已保存的答案
    final q = _currentQuestion;
    if (q != null && q.type == ExamQuestionType.fillBlank) {
      final saved = _answers[q.questionId];
      if (saved != null) {
        final parts = saved.split(' ');
        for (int i = 0; i < parts.length && i < _fillControllers.length; i++) {
          _fillControllers[i].text = parts[i];
        }
      }
    }
  }

  String _formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('加载失败: $_error', textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.pop(),
                child: const Text('返回'),
              ),
            ],
          ),
        ),
      );
    }

    final paper = _paper!;
    final q = _currentQuestion;
    if (q == null) {
      return const Scaffold(body: Center(child: Text('无题目')));
    }

    final isSubmitted = _submitted[q.questionId] == true;
    final hasNext = _currentIndex < _questions.length - 1;
    final hasPrev = _currentIndex > 0;

    return XiaohuaKeyboardScope(
      enabled: true,
      controller: _keyboardController,
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBg,
        appBar: AppBar(
          title: Text(
            paper.title,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          backgroundColor: AppColors.scaffoldBg,
          foregroundColor: AppColors.textDark,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => _showQuitConfirm(),
          ),
          actions: [
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Text(
                  _formatTime(_remainingSeconds),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: _remainingSeconds <= 300
                        ? AppColors.error
                        : AppColors.textDark,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            // 进度条
            _buildProgressBar(),
            // 大题模块导航
            if (_sections.length > 1) _buildSectionNav(),
            // 题目导航
            _buildQuestionNav(),
            // 题目内容
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () => _keyboardController.collapse(),
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ...() {
                        final material = _buildReadingMaterial();
                        if (material == null) return <Widget>[];
                        return <Widget>[material, const SizedBox(height: 16)];
                      }(),
                      _buildQuestionHeader(q),
                      const SizedBox(height: 16),
                      _buildQuestionContent(q),
                      _buildRecitationHint(q),
                      if (q.imageUrls != null && q.imageUrls!.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        ...q.imageUrls!.map((url) => _buildImage(url)),
                      ],
                      if (q.figureJson != null && q.figureJson!.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        _buildFigure(q.figureJson!),
                      ],
                      if (q.svgContent != null && q.svgContent!.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        _buildSvg(q.svgContent!),
                      ],
                      const SizedBox(height: 24),
                      _buildAnswerArea(q, isSubmitted),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ),
            // 底部导航
            _buildBottomNav(hasPrev, hasNext, isSubmitted),
            // 自定义键盘面板
            XiaohuaKeyboard(
              controller: _keyboardController,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressBar() {
    final progress = (_currentIndex + 1) / _questions.length;
    return Container(
      height: 4,
      color: AppColors.divider,
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: progress,
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.primary, AppColors.primaryLight],
            ),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionNav() {
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: _sections.length,
        itemBuilder: (context, index) {
          final section = _sections[index];
          final isCurrent = _currentSectionIndex == index;
          final name = section['name'] as String;
          final shortName = name.contains('、') ? name.split('、')[1] : name;

          return GestureDetector(
            onTap: () {
              final qs = section['questions'] as List<ExamQuestion>;
              if (qs.isNotEmpty) {
                final firstQ = qs.first;
                final targetIndex = _questions
                    .indexWhere((q) => q.questionId == firstQ.questionId);
                if (targetIndex >= 0) {
                  _goToQuestion(targetIndex);
                  setState(() => _currentSectionIndex = index);
                }
              }
            },
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isCurrent
                    ? AppColors.secondary
                    : AppColors.secondary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                shortName,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: isCurrent ? Colors.white : AppColors.secondary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildQuestionNav() {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: _questions.length,
        itemBuilder: (context, index) {
          final q = _questions[index];
          final isCurrent = index == _currentIndex;
          final isDone = _submitted[q.questionId] == true;

          return GestureDetector(
            onTap: () => _goToQuestion(index),
            child: Container(
              width: 36,
              margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              decoration: BoxDecoration(
                color: isCurrent
                    ? AppColors.primary
                    : isDone
                        ? AppColors.primary.withOpacity(0.12)
                        : Colors.white.withOpacity(0.7),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isCurrent
                      ? AppColors.primary
                      : isDone
                          ? AppColors.primary.withOpacity(0.25)
                          : AppColors.greyBorder,
                  width: 1.5,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                '${index + 1}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: isCurrent ? Colors.white : AppColors.textGrey,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// 构建阅读材料卡片（可折叠）
  Widget? _buildReadingMaterial() {
    final section = _getCurrentSection();
    if (section == null) return null;

    final material = section['readingMaterial'] as String?;
    if (material == null || material.isEmpty) return null;

    final cat = section['category'] as String;
    if (cat == 'jiyu') return null;

    final isExpanded = _readingMaterialExpanded;
    final label = switch (cat) {
      'classical_reading' => '文言文材料',
      'modern_reading' => '阅读材料',
      'reading' => '阅读材料',
      _ => '阅读材料',
    };

    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.85),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.greyBorder.withOpacity(0.5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: () => setState(() => _readingMaterialExpanded = !isExpanded),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.secondary.withOpacity(0.08),
                borderRadius: BorderRadius.vertical(
                  top: const Radius.circular(16),
                  bottom: isExpanded ? Radius.zero : const Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.menu_book_rounded,
                      size: 18, color: AppColors.secondary),
                  const SizedBox(width: 8),
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.secondary,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    isExpanded ? '收起' : '展开',
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textGrey),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    size: 18,
                    color: AppColors.textGrey,
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded)
            Container(
              padding: const EdgeInsets.all(16),
              constraints: const BoxConstraints(maxHeight: 420),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Text(
                  material,
                  style: const TextStyle(
                    fontSize: 15,
                    color: AppColors.textDark,
                    height: 1.8,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildQuestionHeader(ExamQuestion q) {
    final section = _getCurrentSection();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (section != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.secondary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                section['name'] as String,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.secondary,
                ),
              ),
            ),
          ),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                q.category == 'recitation' ? '默写题' : q.typeLabel,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              '${q.score}分',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textGrey,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            Text(
              '${_currentIndex + 1} / ${_questions.length}',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textGrey,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuestionContent(ExamQuestion q) {
    // 将内容中的原始编号替换为当前实际题号，避免显示顺序和内容编号不一致
    final displayNumber = _currentIndex + 1;
    var content = q.content;
    // 匹配行首的数字编号（如 "1. " "5． " "12、"）
    final numberPattern = RegExp(r'^(\d+)\s*[\.．、]\s*');
    if (numberPattern.hasMatch(content)) {
      content = content.replaceFirst(numberPattern, '$displayNumber. ');
    } else {
      // 没有编号则在前加上当前题号
      content = '$displayNumber. $content';
    }
    return MixedMathText(
      text: content,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.textDark,
        height: 1.6,
      ),
    );
  }

  Widget _buildRecitationHint(ExamQuestion q) {
    if (q.category != 'recitation' ||
        q.previousLine == null ||
        q.previousLine!.isEmpty) {
      return const SizedBox.shrink();
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.secondary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.secondary.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.format_quote, size: 18, color: AppColors.secondary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '上句：${q.previousLine}',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.secondary,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _resolveImageUrl(String url) {
    if (url.startsWith('http')) return url;
    const base = AppConfig.apiBase;
    final serverBase =
        base.endsWith('/api') ? base.substring(0, base.length - 4) : base;
    if (url.startsWith('/')) {
      return '$serverBase$url';
    }
    return '$serverBase/api/file/download/$url';
  }

  Widget _buildImage(String url) {
    final resolvedUrl = _resolveImageUrl(url);
    debugPrint('加载图片: original=$url resolved=$resolvedUrl');
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 260),
          child: Image.network(
            resolvedUrl,
            width: double.infinity,
            fit: BoxFit.contain,
            errorBuilder: (ctx, err, stack) {
              debugPrint('图片加载失败: $resolvedUrl, error=$err');
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.greyLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.broken_image, color: AppColors.textGrey),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '图片加载失败\n$resolvedUrl',
                        style: const TextStyle(
                            color: AppColors.textGrey, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildFigure(String figureJson) {
    try {
      final figure = jsonDecode(figureJson) as Map<String, dynamic>;
      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE0E0E0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: Row(
                children: [
                  Icon(Icons.shape_line, size: 16, color: AppColors.primary),
                  SizedBox(width: 6),
                  Text(
                    '几何图形',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textGrey,
                    ),
                  ),
                ],
              ),
            ),
            MathFigureRenderer(figure: figure),
          ],
        ),
      );
    } catch (e) {
      debugPrint('图形渲染失败: $e, figureJson: $figureJson');
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.greyLight,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Row(
          children: [
            Icon(Icons.broken_image, color: AppColors.textGrey, size: 20),
            SizedBox(width: 8),
            Text('图形渲染失败',
                style: TextStyle(color: AppColors.textGrey, fontSize: 13)),
          ],
        ),
      );
    }
  }

  Widget _buildSvg(String svgContent) {
    try {
      // 清理SVG内容（去除可能的代码块标记）
      var cleaned = svgContent.trim();
      if (cleaned.startsWith('```svg')) {
        cleaned = cleaned.substring(6);
      } else if (cleaned.startsWith('```')) {
        cleaned = cleaned.substring(3);
      }
      if (cleaned.endsWith('```')) {
        cleaned = cleaned.substring(0, cleaned.length - 3);
      }
      cleaned = cleaned.trim();

      // 确保SVG有命名空间
      if (!cleaned.contains('xmlns="http://www.w3.org/2000/svg"') &&
          !cleaned.contains("xmlns='http://www.w3.org/2000/svg'")) {
        cleaned = cleaned.replaceFirst(
            '<svg ', '<svg xmlns="http://www.w3.org/2000/svg" ');
      }

      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE0E0E0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: Row(
                children: [
                  Icon(Icons.map_outlined, size: 16, color: AppColors.primary),
                  SizedBox(width: 6),
                  Text(
                    '图表',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textGrey,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: SvgPicture.string(
                cleaned,
                width: double.infinity,
                fit: BoxFit.contain,
              ),
            ),
          ],
        ),
      );
    } catch (e) {
      debugPrint('SVG渲染失败: $e, svgContent: $svgContent');
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.greyLight,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Row(
          children: [
            Icon(Icons.broken_image, color: AppColors.textGrey, size: 20),
            SizedBox(width: 8),
            Text('图表渲染失败',
                style: TextStyle(color: AppColors.textGrey, fontSize: 13)),
          ],
        ),
      );
    }
  }

  Widget _buildAnswerArea(ExamQuestion q, bool isSubmitted) {
    switch (q.type) {
      case ExamQuestionType.choice:
        return _buildChoiceArea(q, isSubmitted);
      case ExamQuestionType.trueFalse:
        return _buildChoiceArea(q, isSubmitted);
      case ExamQuestionType.fillBlank:
        return _buildFillBlankArea(q, isSubmitted);
      case ExamQuestionType.calculation:
      case ExamQuestionType.shortAnswer:
      case ExamQuestionType.material:
      case ExamQuestionType.comprehensive:
      case ExamQuestionType.match:
        return _buildTextArea(q, isSubmitted);
    }
  }

  Widget _buildChoiceArea(ExamQuestion q, bool isSubmitted) {
    final options = q.options ?? [];

    // 选择题无选项时降级为文本输入框
    if (options.isEmpty) {
      _textAreaControllers.putIfAbsent(q.questionId, () {
        return TextEditingController(text: _answers[q.questionId] ?? '');
      });
      return TextField(
        controller: _textAreaControllers[q.questionId]!,
        focusNode: _textAreaFocusNodes.putIfAbsent(
          q.questionId,
          () => _createKeyboardFocus(_textAreaControllers[q.questionId]!),
        ),
        readOnly: XiaohuaKeyboardScope.isEnabled(context),
        showCursor: true,
        enabled: !isSubmitted,
        onChanged: (val) => _answers[q.questionId] = val,
        decoration: InputDecoration(
          hintText: '请输入答案（如 A、B、C、D）',
          filled: true,
          fillColor: Colors.white.withOpacity(0.7),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.greyBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.greyBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.primary, width: 2),
          ),
        ),
      );
    }

    final selected = _answers[q.questionId];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: options.asMap().entries.map((entry) {
        final index = entry.key;
        final option = entry.value;
        final isSelected = selected == option;
        final letter = String.fromCharCode(65 + index); // A, B, C, D

        // 确定颜色和样式
        Color bgColor;
        Color borderColor;
        Color circleColor;
        Color textColor;
        Color letterColor;
        // 考试中答题后不显示对错，只用主题色标记已选
        if (isSelected) {
          bgColor = AppColors.primary.withOpacity(0.1);
          borderColor = AppColors.primary;
          circleColor = AppColors.primary;
          textColor = AppColors.textDark;
          letterColor = Colors.white;
        } else {
          bgColor = Colors.white.withOpacity(0.7);
          borderColor = AppColors.greyBorder;
          circleColor = AppColors.greyLight;
          textColor = AppColors.textGrey;
          letterColor = AppColors.textGrey;
        }

        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: GestureDetector(
            onTap: isSubmitted
                ? null
                : () {
                    setState(() => _answers[q.questionId] = option);
                  },
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: borderColor,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: circleColor,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      letter,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: letterColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: MixedMathText(
                      text: option,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: textColor,
                      ),
                    ),
                  ),
                  // 考试中不显示对错图标，交卷后结果页统一展示
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildFillBlankArea(ExamQuestion q, bool isSubmitted) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int i = 0; i < _fillControllers.length; i++) ...[
          TextField(
            controller: _fillControllers[i],
            focusNode: i < _fillFocusNodes.length ? _fillFocusNodes[i] : null,
            readOnly: XiaohuaKeyboardScope.isEnabled(context),
            showCursor: true,
            enabled: !isSubmitted,
            decoration: InputDecoration(
              hintText: '第${i + 1}空',
              filled: true,
              fillColor: Colors.white.withOpacity(0.7),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.greyBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.greyBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                    const BorderSide(color: AppColors.primary, width: 2),
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _buildTextArea(ExamQuestion q, bool isSubmitted) {
    _textAreaControllers.putIfAbsent(q.questionId, () {
      final text = _answers[q.questionId] ?? '';
      return TextEditingController(text: text);
    });

    return TextField(
      controller: _textAreaControllers[q.questionId]!,
      focusNode: _textAreaFocusNodes.putIfAbsent(
        q.questionId,
        () => _createKeyboardFocus(_textAreaControllers[q.questionId]!),
      ),
      readOnly: XiaohuaKeyboardScope.isEnabled(context),
      showCursor: true,
      enabled: !isSubmitted,
      maxLines: 5,
      onChanged: (val) => _answers[q.questionId] = val,
      decoration: InputDecoration(
        hintText: '请输入答案',
        filled: true,
        fillColor: Colors.white.withOpacity(0.7),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.greyBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.greyBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
      ),
    );
  }

  Widget _buildBottomNav(bool hasPrev, bool hasNext, bool isSubmitted) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            if (hasPrev)
              _buildNavButton(
                label: '上一题',
                onTap: () => _goToQuestion(_currentIndex - 1),
                isPrimary: false,
              )
            else
              const SizedBox(width: 80),
            const Spacer(),
            if (!isSubmitted)
              _buildNavButton(
                label: '提交答案',
                onTap: _submitCurrent,
                isPrimary: true,
              )
            else if (hasNext)
              _buildNavButton(
                label: '下一题',
                onTap: () => _goToQuestion(_currentIndex + 1),
                isPrimary: true,
              )
            else
              _buildNavButton(
                label: '交卷',
                onTap: _finishExam,
                isPrimary: true,
                color: AppColors.error,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavButton({
    required String label,
    required VoidCallback onTap,
    required bool isPrimary,
    Color? color,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          gradient: isPrimary
              ? LinearGradient(
                  colors: [
                    color ?? AppColors.primary,
                    (color ?? AppColors.primary).withOpacity(0.8)
                  ],
                )
              : null,
          color: isPrimary ? null : Colors.white.withOpacity(0.7),
          borderRadius: BorderRadius.circular(30),
          border: isPrimary ? null : Border.all(color: AppColors.greyBorder),
          boxShadow: isPrimary
              ? [
                  BoxShadow(
                    color: (color ?? AppColors.primary).withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: isPrimary ? Colors.white : AppColors.textDark,
          ),
        ),
      ),
    );
  }

  void _showQuitConfirm() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('退出考试'),
        content: const Text('答题进度已自动保存，确定要退出吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('继续答题'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            onPressed: () {
              Navigator.pop(ctx);
              _timerActive = false;
              _timer?.cancel();
              context.pop();
            },
            child: const Text('退出'),
          ),
        ],
      ),
    );
  }
}
