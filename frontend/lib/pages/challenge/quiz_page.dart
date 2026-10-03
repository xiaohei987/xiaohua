import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/history/history_knowledge.dart';
import '../../data/history/history_questions.dart';
import '../../data/politics/politics_knowledge.dart';
import '../../data/politics/politics_questions.dart';
import '../../data/repositories/lesson_repository.dart';
import '../../config/app_config.dart';
import '../../models/challenge/lesson.dart';
import '../../models/challenge/question.dart';
import '../../models/challenge/quiz_preset.dart';
import '../../models/challenge/quiz_result.dart';
import '../../config/app_colors.dart';
import '../../services/api_client.dart';
import '../../services/challenge/quiz_storage.dart';
import '../../services/coin_service.dart';
import '../../services/task/task_tracker.dart';
import '../../services/wrong_question_service.dart';
import '../../services/keyboard_settings.dart';
import '../../widgets/gradient_background.dart';
import '../../widgets/mixed_math_text.dart';
import '../../widgets/keyboard/keyboard_controller.dart';
import '../../widgets/keyboard/keyboard_scope.dart';
import '../../widgets/keyboard/xiaohua_keyboard.dart';
import '../../widgets/scratch_pad/scratch_pad.dart';
import '../../utils/math_answer_matcher.dart';

/// 填空占位符：连续 4 个及以上下划线。
/// 兼容 AI 生成的 ____（数学视频闯关）与旧数据的 _________（9 个下划线）。
final _blankPattern = RegExp(r'_{4,}');

class QuizPage extends StatefulWidget {
  final String lessonId;

  /// 供各学科的稳定判分与单元测试共用：大小写、全角字符、弯引号和空白归一化。
  static String normalizeTextAnswer(String value) => _QuizPageState._normalize(value);

  /// 英语闯关的默认键盘模式：题目不一定是纯英文（题干以中文为主，填空答案
  /// 也可能是语法术语或中文释义），答案含中文时返回 null 沿用全局默认输入法，
  /// 纯英文/数字答案才默认英文键盘。
  static InputMode? englishKeyboardDefaultMode(String? correctAnswer) {
    if (correctAnswer == null) return InputMode.english;
    return RegExp(r'[\u4e00-\u9fff]').hasMatch(correctAnswer)
        ? null
        : InputMode.english;
  }

  /// 将 LaTeX 形式的答案归一化为纯文本比较形式：
  /// - \frac{a}{b} → a/b（AI 生成的答案常为 \frac{7}{10} 形式，用户填 7/10）
  /// - 去掉 \( \) $ 分隔符
  /// - 常见命令转符号：\times → ×、\cdot → ·、\geq → ≥、\leq → ≤、\sqrt → √、\pi → π 等
  /// - 其余 LaTeX 命令去掉反斜杠（如 \text{...} → text{...}）
  static String normalizeLatex(String s) {
    var r = s;
    r = r.replaceAllMapped(
      RegExp(r'\\frac\{([^{}]*)\}\{([^{}]*)\}'),
      (m) => '${m.group(1)}/${m.group(2)}',
    );
    r = r.replaceAll(r'\(', '').replaceAll(r'\)', '');
    r = r.replaceAll(r'$', '');
    r = r.replaceAll(r'\times', '×');
    r = r.replaceAll(r'\cdot', '·');
    r = r.replaceAll(r'\geq', '≥');
    r = r.replaceAll(r'\leq', '≤');
    r = r.replaceAll(r'\neq', '≠');
    r = r.replaceAll(r'\approx', '≈');
    r = r.replaceAll(r'\pm', '±');
    r = r.replaceAll(r'\sqrt', '√');
    r = r.replaceAll(r'\pi', 'π');
    r = r.replaceAll(r'\alpha', 'α');
    r = r.replaceAll(r'\beta', 'β');
    // 其余命令（\ 后跟字母）去掉反斜杠
    r = r.replaceAll(RegExp(r'\\(?=[a-zA-Z])'), '');
    return r;
  }

  /// 填空题的空数（答题页与题目卡片共用的唯一依据）：
  /// - 题干含 ____ 占位符时按占位符个数计；
  /// - 否则按正确答案的分隔符（空格/逗号/顿号/分号）拆分计数，至少 1 个。
  /// 分隔符须与判分 `_checkAnswer` 的拆分一致，否则输入框数量会与判分空数脱节。
  static int blankCountOf(Question q) {
    if (q.type != QuestionType.fillBlank) return 1;
    final parts = q.content.split(_blankPattern);
    if (parts.length > 1) return parts.length - 1;
    final answers = q.correctAnswer
        .split(RegExp(r'[\s,，、；;]+'))
        .where((s) => s.trim().isNotEmpty)
        .length;
    return answers > 1 ? answers : 1;
  }

  final QuizPreset? preset;

  /// 复习模式（语文专项复习）：结算走练习奖励与练习上报，不触发闯关首通奖励/错题上报
  final bool isReview;

  const QuizPage({super.key, required this.lessonId, this.preset, this.isReview = false});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  Lesson? _lesson;

  /// 真实是否数学卷：preset 模式下 Lesson.type 是兜底值（恒为 math），
  /// 须以 preset.subject 为准；草稿纸显示与数学错题上报都依赖此判断
  bool get _isMathLesson => widget.preset != null
      ? widget.preset!.subject == 'math'
      : _lesson?.type == LessonType.math;

  int _currentIndex = 0;
  String? _selectedAnswer;
  bool _hasSubmitted = false;
  bool? _isCorrect;
  final Map<String, String> _allAnswers = {};
  final Map<String, bool> _allCorrect = {};
  final Map<String, int> _aiAccuracy = {};
  final Map<String, String> _aiComment = {};
  List<TextEditingController> _textControllers = [];
  List<FocusNode> _focusNodes = [];
  final _keyboardController = XiaohuaKeyboardController();
  final _scratchPad = ScratchPadController();
  bool _isFinished = false;
  bool _isLoading = true;
  bool _isAiGrading = false;
  String? _error;
  int? _selectedTone;

  @override
  void initState() {
    super.initState();
    _loadLesson();
  }

  Future<void> _loadLesson() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    Lesson? lesson;
    List<Question> questions = [];

    try {
      lesson = widget.preset != null
          ? Lesson(
              id: widget.lessonId,
              title: widget.preset!.title,
              author: '',
              type: LessonType.math,
              unitId: '',
              bookId: '',
              description: null,
              questions: const [],
            )
          : await LessonRepository.I.getLesson(widget.lessonId);
      questions = widget.preset != null
          ? widget.preset!.questions
          : await LessonRepository.I.getQuestions(widget.lessonId);
    } catch (_) {
      // API failed, fall back to local data below
    }

    // Fallback to local data
    questions = _tryLoadLocalQuestions(questions);
    if (lesson == null && questions.isNotEmpty) {
      final meta = _getLocalLessonMeta(widget.lessonId);
      if (meta != null) {
        lesson = Lesson(
          id: widget.lessonId,
          title: meta.title,
          author: '',
          type: meta.type,
          unitId: '',
          bookId: widget.lessonId.split('-').first,
          description: meta.description,
          questions: const [],
        );
      }
    }

    if (lesson == null || questions.isEmpty) {
      if (mounted) {
        setState(() {
          _error = '加载失败，请稍后重试';
          _isLoading = false;
        });
      }
      return;
    }
    if (mounted) {
      _initTextControllers(QuizPage.blankCountOf(questions.first));
      setState(() {
        _lesson = Lesson(
          id: lesson!.id,
          title: lesson.title,
          author: lesson.author,
          type: lesson.type,
          unitId: lesson.unitId,
          bookId: lesson.bookId,
          description: lesson.description,
          questions: questions,
        );
        _isLoading = false;
      });
    }
  }

  /// Try all local question maps; returns API questions if no local data found.
  List<Question> _tryLoadLocalQuestions(List<Question> apiQuestions) {
    if (apiQuestions.isNotEmpty) return apiQuestions;
    for (final map in [historyQuestions, politicsQuestions]) {
      final local = map[widget.lessonId];
      if (local != null && local.isNotEmpty) return local;
    }
    return apiQuestions;
  }

  /// Look up lesson metadata across all local knowledge maps.
  ({String title, String description, LessonType type})? _getLocalLessonMeta(
      String id) {
    final h = historyLessons[id];
    if (h != null) {
      return (
        title: h.title,
        description: h.description,
        type: LessonType.history
      );
    }
    final p = politicsLessons[id];
    if (p != null) {
      return (
        title: p.title,
        description: p.description,
        type: LessonType.politics
      );
    }
    return null;
  }

  Question? get _currentQuestion {
    final lesson = _lesson;
    if (lesson == null || _currentIndex >= lesson.questions.length) return null;
    return lesson.questions[_currentIndex];
  }

  void _initTextControllers(int count) {
    // 切换题目时收起键盘，避免旧 FocusNode dispose 后键盘残留
    _keyboardController.collapse();
    _selectedTone = null;
    for (final c in _textControllers) {
      c.dispose();
    }
    for (final fn in _focusNodes) {
      fn.dispose();
    }
    _textControllers = List.generate(count, (_) => TextEditingController());
    _focusNodes = List.generate(count, (i) {
      final fn = FocusNode();
      final ctrl = _textControllers[i];
      // 焦点变化时通知键盘控制器：获得焦点→弹出键盘
      fn.addListener(() {
        if (fn.hasFocus) {
          _keyboardController.attach(ctrl, fn);
        }
      });
      return fn;
    });
  }

  void _submitAnswer() {
    final question = _currentQuestion;
    if (question == null) return;

    String answer;
    if (question.type == QuestionType.choice ||
        question.type == QuestionType.trueFalse) {
      answer = _selectedAnswer ?? '';
      if (answer.isEmpty && _textControllers.isNotEmpty) {
        answer = _textControllers.first.text.trim();
      }
    } else if (_textControllers.length > 1) {
      final parts = _textControllers.map((c) => c.text.trim()).toList();
      if (parts.any((s) => s.isEmpty)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('请填写所有空的答案')),
        );
        return;
      }
      answer = parts.join(' ');
    } else {
      answer =
          _textControllers.isNotEmpty ? _textControllers.first.text.trim() : '';
      // 拼音声调题：字母输入后还需选择声调，提交时合成带调音节（如 pu + 二声 → pú）
      if (answer.isNotEmpty &&
          question.type == QuestionType.fillBlank &&
          _isTonePinyinAnswer(question.correctAnswer)) {
        if (_selectedTone == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('请选择声调')),
          );
          return;
        }
        answer = _applyToneToPinyin(answer, _selectedTone!);
      }
    }

    if (answer.isEmpty || answer.split(' ').every((s) => s.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(question.type == QuestionType.choice ||
                    question.type == QuestionType.trueFalse
                ? '请选择答案'
                : '请输入答案')),
      );
      return;
    }

    _allAnswers[question.id] = answer;

    if (question.aiGrading || question.type == QuestionType.shortAnswer) {
      _submitAiGrade(question, answer);
    } else {
      final isCorrect = _checkAnswer(question, answer);
      setState(() {
        _hasSubmitted = true;
        _isCorrect = isCorrect;
        _allCorrect[question.id] = isCorrect;
      });
    }
  }

  Future<void> _submitAiGrade(Question question, String answer) async {
    setState(() => _isAiGrading = true);
    try {
      final resp = await ApiClient.I.dio.post('/challenge/ai-grade', data: {
        'questionContent': question.content,
        'correctAnswer': question.correctAnswer,
        'userAnswer': answer,
        'questionType': question.typeLabel,
      });
      final data = resp.data['data'] as Map<String, dynamic>;
      final accuracy = data['accuracy'] as int? ?? 0;
      final isCorrect = data['isCorrect'] as bool? ?? false;
      final comment = data['comment'] as String? ?? '';
      if (mounted) {
        setState(() {
          _hasSubmitted = true;
          _isCorrect = isCorrect;
          _isAiGrading = false;
          _allCorrect[question.id] = isCorrect;
          _aiAccuracy[question.id] = accuracy;
          _aiComment[question.id] = comment;
        });
      }
    } catch (e) {
      // AI 批改失败，降级为本地匹配
      final isCorrect = _checkAnswer(question, answer);
      if (mounted) {
        setState(() {
          _hasSubmitted = true;
          _isCorrect = isCorrect;
          _isAiGrading = false;
          _allCorrect[question.id] = isCorrect;
          _aiComment[question.id] = 'AI 批改暂时不可用，已使用系统匹配';
        });
      }
    }
  }

  bool _checkAnswer(Question question, String answer) {
    // 拼音声调题：键盘无法输入声调符号，按「字母 + 声调」合成音节后比对，
    // 忽略正确答案中的声调注释（如 "pú（二声）"）
    if (question.type == QuestionType.fillBlank &&
        _isTonePinyinAnswer(question.correctAnswer)) {
      final expected = _leadingTonePinyin(
          _stripTrailingPunctuation(_normalize(question.correctAnswer)));
      final actual = _leadingTonePinyin(
          _stripTrailingPunctuation(_normalize(answer)));
      return expected != null && actual == expected;
    }

    final normalizedUser = _normalize(answer);
    final normalizedCorrect = _normalize(question.correctAnswer);

    if (question.type == QuestionType.fillBlank ||
        question.type == QuestionType.recitation) {
      // 去掉末尾标点后再比较，避免因漏打句号/逗号等被判错
      final strippedUser = _stripTrailingPunctuation(normalizedUser);
      final strippedCorrect = _stripTrailingPunctuation(normalizedCorrect);

      // 填空题：正确答案可能是 LaTeX 形式（如 \frac{7}{10}），归一化为纯文本后比较
      final compareUser = question.type == QuestionType.fillBlank
          ? QuizPage.normalizeLatex(strippedUser)
          : strippedUser;
      final compareCorrect = question.type == QuestionType.fillBlank
          ? QuizPage.normalizeLatex(strippedCorrect)
          : strippedCorrect;

      // 多空题：用空格或逗号分词后逐空比较
      final correctParts = compareCorrect
          .split(RegExp(r'[\s,，；;]+'))
          .where((s) => s.isNotEmpty)
          .toList();
      final userParts = compareUser
          .split(RegExp(r'[\s,，；;]+'))
          .where((s) => s.isNotEmpty)
          .toList();

      if (correctParts.length > 1) {
        if (userParts.length != correctParts.length) return false;
        return List.generate(
                correctParts.length, (i) => userParts[i] == correctParts[i])
            .every((v) => v);
      }

      // 单空题：去掉末尾标点后匹配
      return compareUser == compareCorrect;
    }

    // Numeric comparison for calculation questions
    if (question.type == QuestionType.calculation) {
      return MathAnswerMatcher.isCorrect(answer, question.correctAnswer);
    }

    return normalizedUser == normalizedCorrect;
  }

  /// 去掉字符串末尾的常见标点（中英文句号、逗号、感叹号、问号、分号、冒号）
  static String _stripTrailingPunctuation(String s) {
    var result = s;
    while (result.isNotEmpty) {
      final last = result.runes.last;
      if (last == 0x2E ||
          last == 0x2C ||
          last == 0x21 ||
          last == 0x3F ||
          last == 0x3B ||
          last == 0x3A ||
          last == 0x3002 ||
          last == 0x3001 ||
          last == 0xFF01 ||
          last == 0xFF1F ||
          last == 0xFF0C ||
          last == 0xFF1B ||
          last == 0xFF1A) {
        result = String.fromCharCodes(result.runes.toList()..removeLast());
      } else {
        break;
      }
    }
    return result.trim();
  }

  static String _normalize(String s) {
    final sb = StringBuffer();
    for (final c in s.runes) {
      var ch = c;
      if (c >= 0xFF10 && c <= 0xFF19) {
        ch = c - 0xFEE0;
      } else if ((c >= 0xFF21 && c <= 0xFF3A) || (c >= 0xFF41 && c <= 0xFF5A)) {
        ch = c - 0xFEE0;
      } else {
        switch (c) {
          case 0xFF0C:
            ch = 0x2C;
            break;
          case 0x3002:
            ch = 0x2E;
            break;
          case 0x3001:
            ch = 0x2C;
            break;
          case 0xFF1B:
            ch = 0x3B;
            break;
          case 0xFF1A:
            ch = 0x3A;
            break;
          case 0xFF01:
            ch = 0x21;
            break;
          case 0xFF1F:
            ch = 0x3F;
            break;
          case 0xFF08:
            ch = 0x28;
            break;
          case 0xFF09:
            ch = 0x29;
            break;
          case 0x201C:
            ch = 0x22;
            break;
          case 0x201D:
            ch = 0x22;
            break;
          case 0x2018:
            ch = 0x27;
            break;
          case 0x2019:
            ch = 0x27;
            break;
          case 0x2014:
            ch = 0x2D;
            break;
          case 0x3000:
            ch = 0x20;
            break;
          case 0x2026:
            sb.writeCharCode(0x2E);
            sb.writeCharCode(0x2E);
            sb.writeCharCode(0x2E);
            continue;
        }
      }
      sb.writeCharCode(ch);
    }
    return sb.toString().trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  }

  // 带声调拼音字母 → 去调基础字母
  static const Map<String, String> _pinyinToneBases = {
    'ā': 'a', 'á': 'a', 'ǎ': 'a', 'à': 'a',
    'ē': 'e', 'é': 'e', 'ě': 'e', 'è': 'e',
    'ī': 'i', 'í': 'i', 'ǐ': 'i', 'ì': 'i',
    'ō': 'o', 'ó': 'o', 'ǒ': 'o', 'ò': 'o',
    'ū': 'u', 'ú': 'u', 'ǔ': 'u', 'ù': 'u',
    'ǖ': 'ü', 'ǘ': 'ü', 'ǚ': 'ü', 'ǜ': 'ü',
  };

  // 基础字母 + 声调数字 → 带调字母
  static const Map<String, String> _pinyinToneChars = {
    'a1': 'ā', 'a2': 'á', 'a3': 'ǎ', 'a4': 'à',
    'e1': 'ē', 'e2': 'é', 'e3': 'ě', 'e4': 'è',
    'i1': 'ī', 'i2': 'í', 'i3': 'ǐ', 'i4': 'ì',
    'o1': 'ō', 'o2': 'ó', 'o3': 'ǒ', 'o4': 'ò',
    'u1': 'ū', 'u2': 'ú', 'u3': 'ǔ', 'u4': 'ù',
    'ü1': 'ǖ', 'ü2': 'ǘ', 'ü3': 'ǚ', 'ü4': 'ǜ',
  };

  /// 提取字符串开头的带声调拼音音节，要求至少含一个声调符号。
  /// 如 "pú（二声）" → "pú"；"pu"（无符号）或汉字开头均返回 null。
  static String? _leadingTonePinyin(String s) {
    final sb = StringBuffer();
    var hasToneMark = false;
    for (final r in s.runes) {
      final c = String.fromCharCode(r);
      if (_pinyinToneBases.containsKey(c)) {
        hasToneMark = true;
        sb.write(c);
      } else if ((r >= 0x61 && r <= 0x7A) || r == 0xFC) {
        sb.write(c);
      } else {
        break;
      }
    }
    if (!hasToneMark || sb.isEmpty) return null;
    return sb.toString();
  }

  /// 判断填空题答案是否为带声调的拼音音节（如 "pú"、"lǜ（四声）"）。
  /// 自定义键盘无法输入声调符号，此类题目改用「输入字母 + 选择声调」作答。
  static bool _isTonePinyinAnswer(String correctAnswer) {
    final s = _stripTrailingPunctuation(_normalize(correctAnswer));
    final syllable = _leadingTonePinyin(s);
    if (syllable == null) return false;
    // 音节后只允许为空或声调注释（如 "（二声）"），其余视为非纯拼音答案
    final rest = s.substring(syllable.length);
    return rest.isEmpty ||
        RegExp(r'^[（(]?\s*[一二三四1234]\s*声\s*[）)]?$').hasMatch(rest);
  }

  /// 把声调符号标到拼音字母的正确位置（a/o/e 优先，i/u 并存标后者，v 视为 ü）。
  /// 如 ("pu", 2) → "pú"、("liu", 2) → "liú"、("lv", 4) → "lǜ"。
  static String _applyToneToPinyin(String letters, int tone) {
    final s = _normalize(letters).replaceAll('v', 'ü');
    if (s.isEmpty) return letters;
    final a = s.indexOf('a');
    final o = s.indexOf('o');
    final e = s.indexOf('e');
    final i = s.indexOf('i');
    final u = s.indexOf('u');
    final umlaut = s.indexOf('ü');
    int? idx;
    if (a >= 0) {
      idx = a;
    } else if (o >= 0) {
      idx = o;
    } else if (e >= 0) {
      idx = e;
    } else if (i >= 0 && u >= 0) {
      idx = i > u ? i : u;
    } else if (umlaut >= 0) {
      idx = umlaut;
    } else if (i >= 0) {
      idx = i;
    } else if (u >= 0) {
      idx = u;
    }
    if (idx == null) return s;
    final marked = _pinyinToneChars['${s[idx]}$tone'];
    return marked == null ? s : s.replaceRange(idx, idx + 1, marked);
  }

  void _nextQuestion() {
    final lesson = _lesson;
    if (lesson == null) return;

    if (_currentIndex < lesson.questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedAnswer = null;
        _hasSubmitted = false;
        _isCorrect = null;
        _isAiGrading = false;
        final nextQ = lesson.questions[_currentIndex];
        _initTextControllers(QuizPage.blankCountOf(nextQ));
      });
    } else {
      _finishQuiz();
    }
  }

  int _earnedCoins = 0;
  bool _finishing = false;

  Future<void> _finishQuiz() async {
    final lesson = _lesson;
    if (lesson == null) return;
    // 结算含多个网络请求（阈值/发奖），双击会重复上报进度并重复领奖
    if (_finishing) return;
    _finishing = true;
    try {
      await _doFinishQuiz(lesson);
    } finally {
      _finishing = false;
    }
  }

  Future<void> _doFinishQuiz(Lesson lesson) async {
    final totalQuestions = lesson.questions.length;
    final correctCount = _allCorrect.values.where((v) => v).length;
    final totalScore = totalQuestions * 10;
    final earnedScore = correctCount * 10;
    final accuracy = totalQuestions > 0 ? correctCount / totalQuestions : 0.0;

    // 达标判定：读后端配置阈值（默认 70%），失败时兜底 70%
    var passed = false;
    try {
      final thresholds = await CoinService.I.fetchThresholds();
      final threshold =
          (thresholds['challenge_accuracy_threshold'] ?? 70) / 100.0;
      passed = accuracy >= threshold;
    } catch (_) {
      passed = accuracy >= 0.7;
    }

    final result = QuizResult(
      lessonId: widget.lessonId,
      totalQuestions: totalQuestions,
      correctCount: correctCount,
      totalScore: totalScore,
      earnedScore: earnedScore,
      completedAt: DateTime.now(),
      answers: Map.from(_allAnswers),
      questionCorrect:
          lesson.questions.map((q) => _allCorrect[q.id] ?? false).toList(),
      passed: passed,
    );

    await QuizStorage.I.saveResult(result);

    if (widget.isReview) {
      // 复习模式：按练习上报与发奖，不走闯关首通奖励，也不上报数学错题本
      TaskTracker.I.onPracticeComplete(
        'chinese_review',
        correctCount,
        totalQuestions,
        accuracy,
      );
      try {
        final earned =
            await CoinService.I.rewardPractice('chinese_review', accuracy);
        if (mounted) setState(() => _earnedCoins = earned);
      } catch (e) {
        // 静默失败，不影响主流程
      }
    } else {
      // 上报任务进度
      TaskTracker.I.onChallengeComplete(
        widget.lessonId,
        correctCount,
        totalQuestions,
        accuracy,
        subjectId: widget.preset?.subject,
      );

      // 领取闯关金币奖励
      try {
        final earned =
            await CoinService.I.rewardChallenge(widget.lessonId, accuracy);
        if (mounted) setState(() => _earnedCoins = earned);
      } catch (e) {
        // 静默失败，不影响主流程
      }

      _reportWrongQuestions(lesson);
    }

    if (mounted) {
      setState(() => _isFinished = true);
    }
  }

  /// 数学和正式英语关卡结算时收集错题到对应错题本。
  ///
  /// 分类：带图片的题标记为图形题（sourceType=math_quiz_image，
  /// knowledgePoint=图形题），普通题为 math_quiz；错题训练按
  /// subjectId='math' 查询，两类都会进入训练。
  void _reportWrongQuestions(Lesson lesson) {
    // preset（语文闯关/复习）的 Lesson.type 是兜底 math，按真实学科过滤，
    // 避免语文错题以 subjectId='math' 混入数学错题本与错题训练
    final subject = widget.preset?.subject ?? (_isMathLesson ? 'math' : null);
    if (subject != 'math' && subject != 'english') return;
    for (final q in lesson.questions) {
      if (_allCorrect[q.id] == true) continue;
      final isImageQuestion = subject == 'math' &&
          q.imageUrl != null && q.imageUrl!.trim().isNotEmpty;
      WrongQuestionService.I.addWrongQuestion({
        'subjectId': subject,
        'sourceType': subject == 'english'
            ? 'english_quiz'
            : isImageQuestion ? 'math_quiz_image' : 'math_quiz',
        'sourceId': q.id,
        'questionContent': q.content,
        'correctAnswer': q.correctAnswer,
        'userAnswer': _allAnswers[q.id] ?? '',
        if (isImageQuestion) 'knowledgePoint': '图形题',
      }).catchError((e) {
        debugPrint('关卡数学错题上报失败: $e');
      });
    }
  }

  @override
  void dispose() {
    for (final c in _textControllers) {
      c.dispose();
    }
    for (final fn in _focusNodes) {
      fn.dispose();
    }
    _keyboardController.dispose();
    _scratchPad.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lesson = _lesson;

    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null) {
      return Scaffold(
        backgroundColor: AppColors.scaffoldBg,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          title: const Text(
            '答题',
            style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1.5),
          ),
          backgroundColor: Colors.transparent,
          foregroundColor: AppColors.secondary,
          elevation: 0,
        ),
        body: GradientBackground(
          child: SafeArea(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(Icons.error_outline,
                        size: 40, color: Colors.red.shade300),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _error!,
                    style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _loadLesson,
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text('重试'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.secondary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    if (lesson == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_isFinished) {
      return _ResultView(
        lesson: lesson,
        allCorrect: _allCorrect,
        allAnswers: _allAnswers,
        aiAccuracy: _aiAccuracy,
        aiComment: _aiComment,
        earnedCoins: _earnedCoins,
        isReview: widget.isReview,
        onBack: () => context.pop(),
      );
    }

    final question = _currentQuestion;
    if (question == null) return const SizedBox.shrink();

    final progress = (_currentIndex + 1) / lesson.questions.length;

    return XiaohuaKeyboardScope(
      enabled: true,
      controller: _keyboardController,
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBg,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          title: Text(
            lesson.title,
            style: const TextStyle(
                fontWeight: FontWeight.w700, letterSpacing: 1.5),
          ),
          backgroundColor: Colors.transparent,
          foregroundColor: AppColors.secondary,
          elevation: 0,
          actions: [
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Text(
                  '${_currentIndex + 1}/${lesson.questions.length}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.secondary,
                  ),
                ),
              ),
            ),
          ],
        ),
        body: GradientBackground(
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                children: [
                  LinearProgressIndicator(
                    value: progress,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                    borderRadius: BorderRadius.circular(4),
                    minHeight: 6,
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onTap: () => _keyboardController.collapse(),
                      child: SingleChildScrollView(
                        child: _QuestionCard(
                          question: question,
                          selectedAnswer: _selectedAnswer,
                          hasSubmitted: _hasSubmitted,
                          isCorrect: _isCorrect,
                          aiAccuracy: _aiAccuracy[question.id],
                          aiComment: _aiComment[question.id],
                          textControllers: _textControllers,
                          focusNodes: _focusNodes,
                          keyboardController: _keyboardController,
                          selectedTone: _selectedTone,
                          onSelectTone: _hasSubmitted
                              ? null
                              : (tone) =>
                                  setState(() => _selectedTone = tone),
                          onSelectChoice: _hasSubmitted
                              ? null
                              : (value) =>
                                  setState(() => _selectedAnswer = value),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // preset 模式的 Lesson.type 是兜底值（恒为 math），
                  // 语文闯关/复习（subject='chinese'）不能显示数学草稿纸
                  if (_isMathLesson)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: ScratchPadButton(
                          controller: _scratchPad,
                          questionKey: () => 'q$_currentIndex',
                          onOpen: () => _keyboardController.collapse(),
                        ),
                      ),
                    ),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _isAiGrading || _finishing
                          ? null
                          : (_hasSubmitted ? _nextQuestion : _submitAnswer),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor:
                            AppColors.primary.withOpacity(0.6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                        shadowColor: AppColors.primary.withOpacity(0.30),
                      ).copyWith(
                        shadowColor: WidgetStateProperty.all(
                          AppColors.primary.withOpacity(0.30),
                        ),
                      ),
                      child: _isAiGrading
                          ? const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    valueColor:
                                        AlwaysStoppedAnimation(Colors.white),
                                  ),
                                ),
                                SizedBox(width: 10),
                                Text('AI 批改中...',
                                    style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700)),
                              ],
                            )
                          : Text(
                              _hasSubmitted
                                  ? (_currentIndex < lesson.questions.length - 1
                                      ? '下一题'
                                      : '查看结果')
                                  : '提交答案',
                              style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1),
                            ),
                    ),
                  ),
                  // 自定义键盘面板。英语科目按当前题答案语言自适应默认模式：
                  // 纯英文答案用英文键盘，含中文答案（术语、释义）沿用全局默认
                  XiaohuaKeyboard(
                    controller: _keyboardController,
                    defaultMode: widget.preset?.subject == 'english'
                        ? QuizPage.englishKeyboardDefaultMode(
                            question.correctAnswer)
                        : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  final Question question;
  final String? selectedAnswer;
  final bool hasSubmitted;
  final bool? isCorrect;
  final int? aiAccuracy;
  final String? aiComment;
  final List<TextEditingController> textControllers;
  final List<FocusNode> focusNodes;
  final XiaohuaKeyboardController keyboardController;

  /// 拼音声调题当前选中的声调（1-4），null 表示未选择。
  final int? selectedTone;
  final ValueChanged<int>? onSelectTone;
  final ValueChanged<String>? onSelectChoice;

  const _QuestionCard({
    required this.question,
    this.selectedAnswer,
    required this.hasSubmitted,
    this.isCorrect,
    this.aiAccuracy,
    this.aiComment,
    required this.textControllers,
    this.focusNodes = const [],
    required this.keyboardController,
    this.selectedTone,
    this.onSelectTone,
    this.onSelectChoice,
  });

  /// 是否为「输入字母 + 选择声调」作答的拼音声调题。
  bool get _isTonePinyin =>
      question.type == QuestionType.fillBlank &&
      _QuizPageState._isTonePinyinAnswer(question.correctAnswer);

  int get _blankCount => QuizPage.blankCountOf(question);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.65), width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowOuter,
            blurRadius: 26,
            offset: Offset(0, 12),
          ),
          BoxShadow(
            color: AppColors.innerHighlight,
            blurRadius: 2,
            offset: Offset(0, -1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: _getTypeColor().withOpacity(0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              question.typeLabel,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: _getTypeColor(),
              ),
            ),
          ),
          const SizedBox(height: 16),
          MixedMathText(
            text: question.content,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
              height: 1.6,
            ),
          ),
          if (question.imageUrl != null && question.imageUrl!.isNotEmpty) ...[
            const SizedBox(height: 16),
            _buildQuestionImage(imageUrl: question.imageUrl!),
          ],
          if (question.previousLine != null) ...[
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                question.previousLine!,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade600,
                  fontStyle: FontStyle.italic,
                  height: 1.6,
                ),
              ),
            ),
          ],
          const SizedBox(height: 20),
          _buildAnswerArea(context),
          if (hasSubmitted) ...[
            const SizedBox(height: 20),
            _buildResultFeedback(),
          ],
        ],
      ),
    );
  }

  Widget _buildQuestionImage({required String imageUrl}) {
    final resolvedUrl = imageUrl.startsWith('http://') || imageUrl.startsWith('https://')
        ? imageUrl
        : AppConfig.apiBase.replaceFirst(RegExp(r'/api$'), '') + imageUrl;
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxHeight: 320),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          resolvedUrl,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.medium,
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;
            return const SizedBox(
              height: 180,
              child: Center(child: CircularProgressIndicator()),
            );
          },
          errorBuilder: (context, error, stackTrace) => const SizedBox(
            height: 120,
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.image_not_supported_outlined, size: 20),
                  SizedBox(width: 8),
                  Text('图片加载失败，可根据题干答题'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Color _getTypeColor() {
    switch (question.type) {
      case QuestionType.choice:
        return AppColors.subjectEnglish;
      case QuestionType.fillBlank:
        return AppColors.primary;
      case QuestionType.shortAnswer:
        return AppColors.secondary;
      case QuestionType.recitation:
        return AppColors.typeRecitation;
      case QuestionType.calculation:
        return AppColors.typeCalculation;
      case QuestionType.trueFalse:
        return AppColors.subjectHistory;
    }
  }

  Widget _buildAnswerArea(BuildContext context) {
    // 判断题始终显示正确/错误选项
    if (question.type == QuestionType.trueFalse) {
      const tfOptions = ['正确', '错误'];
      return Column(
        children: tfOptions.map((option) {
          final isSelected = selectedAnswer == option;
          final isCorrectAnswer =
              hasSubmitted && option == question.correctAnswer;
          final isWrongAnswer =
              hasSubmitted && isSelected && option != question.correctAnswer;

          Color bgColor = Colors.white;
          Color borderColor = Colors.grey.shade300;
          if (isCorrectAnswer) {
            bgColor = AppColors.successBg;
            borderColor = AppColors.secondary;
          } else if (isWrongAnswer) {
            bgColor = AppColors.errorLight;
            borderColor = AppColors.error;
          } else if (isSelected && !hasSubmitted) {
            bgColor = AppColors.primarySoftBg;
            borderColor = AppColors.primary;
          }

          return GestureDetector(
            onTap:
                onSelectChoice != null ? () => onSelectChoice!(option) : null,
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: borderColor, width: 1.5),
              ),
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected || isCorrectAnswer || isWrongAnswer
                            ? borderColor
                            : Colors.grey.shade400,
                        width: 2,
                      ),
                      color: isSelected || isCorrectAnswer || isWrongAnswer
                          ? borderColor
                          : Colors.transparent,
                    ),
                    alignment: Alignment.center,
                    child: isCorrectAnswer
                        ? const Icon(Icons.check, size: 14, color: Colors.white)
                        : isWrongAnswer
                            ? const Icon(Icons.close,
                                size: 14, color: Colors.white)
                            : isSelected
                                ? Container(
                                    width: 10,
                                    height: 10,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white,
                                    ),
                                  )
                                : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      option,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: isSelected || isCorrectAnswer
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      );
    }

    // 选择题：有 options 则显示选项，无 options 则退化为文本框
    if (question.type == QuestionType.choice) {
      if (question.options != null) {
        final validOptions =
            question.options!.where((o) => o.trim().isNotEmpty).toList();
        if (validOptions.isNotEmpty) {
          return Column(
            children: validOptions.map((option) {
              final isSelected = selectedAnswer == option;
              final isCorrectAnswer =
                  hasSubmitted && option == question.correctAnswer;
              final isWrongAnswer = hasSubmitted &&
                  isSelected &&
                  option != question.correctAnswer;

              Color bgColor = Colors.white;
              Color borderColor = Colors.grey.shade300;
              if (isCorrectAnswer) {
                bgColor = AppColors.successBg;
                borderColor = AppColors.secondary;
              } else if (isWrongAnswer) {
                bgColor = AppColors.errorLight;
                borderColor = AppColors.error;
              } else if (isSelected && !hasSubmitted) {
                bgColor = AppColors.primarySoftBg;
                borderColor = AppColors.primary;
              }

              return GestureDetector(
                onTap: onSelectChoice != null
                    ? () => onSelectChoice!(option)
                    : null,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: borderColor, width: 1.5),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color:
                                isSelected || isCorrectAnswer || isWrongAnswer
                                    ? borderColor
                                    : Colors.grey.shade400,
                            width: 2,
                          ),
                          color: isSelected || isCorrectAnswer || isWrongAnswer
                              ? borderColor
                              : Colors.transparent,
                        ),
                        alignment: Alignment.center,
                        child: isCorrectAnswer
                            ? const Icon(Icons.check,
                                size: 14, color: Colors.white)
                            : isWrongAnswer
                                ? const Icon(Icons.close,
                                    size: 14, color: Colors.white)
                                : isSelected
                                    ? Container(
                                        width: 10,
                                        height: 10,
                                        decoration: const BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Colors.white,
                                        ),
                                      )
                                    : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: MixedMathText(
                          text: option,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: isSelected || isCorrectAnswer
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: AppColors.textDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          );
        }
      }
      // 无 options 的选择题，用文本框输入
      if (textControllers.isNotEmpty) {
        return _buildTextField(context, textControllers.first,
            focusNode: focusNodes.isNotEmpty ? focusNodes.first : null);
      }
      return const SizedBox.shrink();
    }

    if (_blankCount > 1) {
      // 题干含 ____ 占位符：题干文字与输入框交替渲染
      if (question.content.contains(_blankPattern)) {
        final parts = question.content.split(_blankPattern);
        final widgets = <Widget>[];
        for (int i = 0; i < parts.length; i++) {
          final part = parts[i].trim();
          if (part.isNotEmpty) {
            widgets.add(Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 4),
              child: MixedMathText(
                text: part,
                style: const TextStyle(
                    fontSize: 16, color: Color(0xFF6B6B6B), height: 1.6),
              ),
            ));
          }
          if (i < parts.length - 1) {
            final ctrl = i < textControllers.length ? textControllers[i] : null;
            if (ctrl != null) {
              widgets.add(Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    _buildBlankLabel(i + 1),
                    const SizedBox(width: 8),
                    Expanded(
                        child: _buildTextField(context, ctrl,
                            focusNode:
                                i < focusNodes.length ? focusNodes[i] : null)),
                  ],
                ),
              ));
            }
          }
        }
        return Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: widgets);
      }

      // 题干未用下划线留空（AI 未按约定生成 ____）：按空数纵向渲染「空N + 输入框」，
      // 保证每个空都有对应输入框，且数量与判分逻辑一致
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (int i = 0; i < _blankCount && i < textControllers.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  _buildBlankLabel(i + 1),
                  const SizedBox(width: 8),
                  Expanded(
                      child: _buildTextField(context, textControllers[i],
                          focusNode:
                              i < focusNodes.length ? focusNodes[i] : null)),
                ],
              ),
            ),
        ],
      );
    }

    if (textControllers.isNotEmpty) {
      final field = _buildTextField(context, textControllers.first,
          focusNode: focusNodes.isNotEmpty ? focusNodes.first : null,
          hint: _isTonePinyin ? '请输入拼音字母（不用带声调）' : null);
      if (_isTonePinyin) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            field,
            const SizedBox(height: 12),
            _buildToneSelector(),
          ],
        );
      }
      return field;
    }
    return const SizedBox.shrink();
  }

  Widget _buildBlankLabel(int index) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        '空$index',
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: AppColors.primary,
        ),
      ),
    );
  }

  Widget _buildToneSelector() {
    const tones = [
      (1, '一声', 'ā'),
      (2, '二声', 'á'),
      (3, '三声', 'ǎ'),
      (4, '四声', 'à'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '请选择声调：',
          style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (var i = 0; i < tones.length; i++)
              Expanded(
                child: GestureDetector(
                  onTap: (onSelectTone != null && !hasSubmitted)
                      ? () => onSelectTone!(tones[i].$1)
                      : null,
                  child: Container(
                    margin: EdgeInsets.only(
                        right: i == tones.length - 1 ? 0 : 8),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selectedTone == tones[i].$1
                          ? AppColors.primary
                          : Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: selectedTone == tones[i].$1
                            ? AppColors.primary
                            : Colors.grey.shade300,
                        width: 1.5,
                      ),
                    ),
                    child: Text(
                      '${tones[i].$2} ${tones[i].$3}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: selectedTone == tones[i].$1
                            ? Colors.white
                            : AppColors.textDark,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildTextField(BuildContext context, TextEditingController controller,
      {FocusNode? focusNode, String? hint}) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      readOnly: XiaohuaKeyboardScope.isEnabled(context),
      showCursor: true,
      enabled: !hasSubmitted,
      maxLines: question.type == QuestionType.shortAnswer ? 4 : 1,
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 16, color: AppColors.textDark),
      decoration: InputDecoration(
        hintText: hint ??
            (question.type == QuestionType.recitation
                ? '请默写下句...'
                : question.type == QuestionType.calculation
                    ? '请输入计算结果...'
                    : '请输入答案...'),
        hintStyle: TextStyle(color: Colors.grey.shade400),
        filled: true,
        fillColor: hasSubmitted
            ? (isCorrect == true ? AppColors.successBg : AppColors.errorLight)
            : Colors.grey.shade50,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: isCorrect == true ? AppColors.secondary : AppColors.error,
            width: 1.5,
          ),
        ),
        contentPadding: const EdgeInsets.all(16),
      ),
    );
  }

  Widget _buildResultFeedback() {
    final bool isAiGraded = question.aiGrading && aiAccuracy != null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isCorrect == true
            ? AppColors.successBg.withOpacity(0.5)
            : AppColors.errorLight.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isCorrect == true
              ? AppColors.secondary.withOpacity(0.3)
              : AppColors.error.withOpacity(0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 第一行：对错标记 + AI 正确率
          Row(
            children: [
              Icon(
                isCorrect == true ? Icons.check_circle : Icons.cancel,
                color:
                    isCorrect == true ? AppColors.secondary : AppColors.error,
                size: 20,
              ),
              const SizedBox(width: 6),
              Text(
                isCorrect == true ? '回答正确！' : '回答错误',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color:
                      isCorrect == true ? AppColors.secondary : AppColors.error,
                ),
              ),
              if (isAiGraded) ...[
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _accuracyColor(aiAccuracy!).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.psychology,
                          size: 14, color: _accuracyColor(aiAccuracy!)),
                      const SizedBox(width: 4),
                      Text(
                        'AI 评判：$aiAccuracy%',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: _accuracyColor(aiAccuracy!),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          // AI 评语
          if (isAiGraded && aiComment != null && aiComment!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.7),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.auto_awesome,
                      size: 16, color: Colors.amber.shade700),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      aiComment!,
                      style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade800,
                          height: 1.5),
                    ),
                  ),
                ],
              ),
            ),
          ],
          // 参考答案（非 AI 题目显示，AI 题目也显示）
          if (isCorrect != true || isAiGraded) ...[
            const SizedBox(height: 8),
            MixedMathText(
              text: '参考答案：${question.correctAnswer}',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
            ),
          ],
          if (question.explanation != null && !isAiGraded) ...[
            const SizedBox(height: 8),
            MixedMathText(
              text: '解析：${question.explanation}',
              style: TextStyle(
                  fontSize: 13, color: Colors.grey.shade700, height: 1.5),
            ),
          ],
        ],
      ),
    );
  }

  Color _accuracyColor(int accuracy) {
    if (accuracy >= 80) return AppColors.secondary;
    if (accuracy >= 60) return Colors.orange;
    return AppColors.error;
  }
}

class _ResultView extends StatelessWidget {
  final Lesson lesson;
  final Map<String, bool> allCorrect;
  final Map<String, String> allAnswers;
  final Map<String, int> aiAccuracy;
  final Map<String, String> aiComment;
  final int earnedCoins;
  final VoidCallback onBack;
  final bool isReview;

  const _ResultView({
    required this.lesson,
    required this.allCorrect,
    required this.allAnswers,
    required this.aiAccuracy,
    required this.aiComment,
    required this.onBack,
    this.earnedCoins = 0,
    this.isReview = false,
  });

  @override
  Widget build(BuildContext context) {
    final total = lesson.questions.length;
    final correct = allCorrect.values.where((v) => v).length;
    final accuracy = total > 0 ? correct / total : 0.0;

    int stars;
    if (accuracy >= 1.0) {
      stars = 3;
    } else if (accuracy >= 0.6) {
      stars = 2;
    } else if (accuracy >= 0.3) {
      stars = 1;
    } else {
      stars = 0;
    }

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          isReview ? '复习结果' : '闯关结果',
          style: const TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1.5),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.secondary,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: GradientBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        const SizedBox(height: 20),
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                AppColors.primaryLight,
                                AppColors.primary
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withOpacity(0.30),
                                blurRadius: 24,
                                offset: const Offset(0, 10),
                              ),
                              BoxShadow(
                                color: AppColors.primaryDark.withOpacity(0.10),
                                blurRadius: 4,
                                offset: const Offset(0, 18),
                              ),
                              const BoxShadow(
                                color: AppColors.innerHighlight,
                                blurRadius: 2,
                                offset: Offset(0, -1.5),
                              ),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '${(accuracy * 100).toInt()}%',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const Text(
                                '正确率',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(3, (index) {
                            return Icon(
                              index < stars ? Icons.star : Icons.star_border,
                              color: index < stars
                                  ? AppColors.primary
                                  : Colors.grey.shade300,
                              size: 36,
                            );
                          }),
                        ),
                        if (earnedCoins > 0) ...[
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.monetization_on_rounded,
                                  size: 20, color: AppColors.warning),
                              const SizedBox(width: 4),
                              Text(
                                '+$earnedCoins 金币',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.warning,
                                ),
                              ),
                            ],
                          ),
                        ],
                        const SizedBox(height: 12),
                        Text(
                          lesson.title,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '答对 $correct / $total 题',
                          style: const TextStyle(
                            fontSize: 15,
                            color: AppColors.textGrey,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.92),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.65),
                              width: 1.5,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: AppColors.shadowOuter,
                                blurRadius: 22,
                                offset: Offset(0, 10),
                              ),
                              BoxShadow(
                                color: AppColors.innerHighlight,
                                blurRadius: 2,
                                offset: Offset(0, -1),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                '答题详情',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textDark,
                                ),
                              ),
                              const SizedBox(height: 16),
                              ...lesson.questions.map((q) {
                                final isCorrect = allCorrect[q.id] ?? false;
                                final acc = aiAccuracy[q.id];
                                final comment = aiComment[q.id];
                                final hasAi = acc != null;
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Icon(
                                        isCorrect
                                            ? Icons.check_circle
                                            : Icons.cancel,
                                        color: isCorrect
                                            ? AppColors.secondary
                                            : AppColors.error,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            MixedMathText(
                                              text:
                                                  '${q.id.split('-').last}. ${q.content}',
                                              style: const TextStyle(
                                                fontSize: 13,
                                                color: AppColors.textDark,
                                              ),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            if (hasAi) ...[
                                              const SizedBox(height: 2),
                                              Row(
                                                children: [
                                                  Icon(Icons.psychology,
                                                      size: 12,
                                                      color: Colors
                                                          .amber.shade700),
                                                  const SizedBox(width: 3),
                                                  Text(
                                                    'AI: $acc%',
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: acc >= 80
                                                          ? AppColors.secondary
                                                          : acc >= 60
                                                              ? Colors.orange
                                                              : AppColors.error,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                            if (!isCorrect || hasAi) ...[
                                              const SizedBox(height: 2),
                                              Text(
                                                '你的答案：${allAnswers[q.id] ?? '未作答'}',
                                                style: TextStyle(
                                                    fontSize: 12,
                                                    color:
                                                        Colors.grey.shade600),
                                              ),
                                              MixedMathText(
                                                text: '参考答案：${q.correctAnswer}',
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  color: AppColors.secondary,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ],
                                            if (hasAi &&
                                                comment != null &&
                                                comment.isNotEmpty) ...[
                                              const SizedBox(height: 2),
                                              Text(
                                                comment,
                                                style: TextStyle(
                                                    fontSize: 11,
                                                    color: Colors.grey.shade500,
                                                    height: 1.4),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: onBack,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.secondary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      '返回课文列表',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
