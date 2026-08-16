import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../models/challenge/math_calc_problem.dart';
import '../../services/api_client.dart';
import '../../services/challenge/math_calc_repository.dart';
import '../../services/token_storage.dart';
import '../../config/app_colors.dart';
import '../../services/coin_service.dart';
import '../../services/task/task_tracker.dart';
import '../../services/wrong_question_service.dart';
import '../../widgets/math_figure_renderer.dart';
import '../../widgets/mixed_math_text.dart';
import '../../widgets/keyboard/keyboard_controller.dart';
import '../../widgets/keyboard/keyboard_scope.dart';
import '../../widgets/keyboard/xiaohua_keyboard.dart';
import '../../widgets/scratch_pad/scratch_pad.dart';
import '../../services/keyboard_settings.dart';
import '../../utils/math_answer_matcher.dart';
import '../game/close_game.dart';

class MathCalcPracticePage extends StatefulWidget {
  final String grade;

  const MathCalcPracticePage({super.key, required this.grade});

  @override
  State<MathCalcPracticePage> createState() => _MathCalcPracticePageState();
}

class _MathCalcPracticePageState extends State<MathCalcPracticePage> {
  List<MathCalcProblem> _problems = [];
  int _currentIndex = 0;
  bool _loading = true;
  String? _error;

  // 答题状态
  final _answerController = TextEditingController();
  final _focusNode = FocusNode();
  final _keyboardController = XiaohuaKeyboardController();
  final _scratchPad = ScratchPadController();
  final Map<String, bool> _submitted = {};
  final Map<String, bool?> _isCorrectMap = {};
  final Map<String, String> _answers = {};

  // 结果统计
  int _correctCount = 0;
  final List<_AnswerRecord> _records = [];

  bool _finished = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadProblems());
  }

  @override
  void dispose() {
    _answerController.dispose();
    _focusNode.dispose();
    _keyboardController.dispose();
    _scratchPad.dispose();
    super.dispose();
  }

  Future<void> _loadProblems() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    await TokenStorage.I.bootstrap();
    for (int i = 0; i < 30; i++) {
      if (TokenStorage.I.token != null && TokenStorage.I.token!.isNotEmpty) {
        break;
      }
      await Future.delayed(const Duration(milliseconds: 200));
    }
    if (TokenStorage.I.token == null || TokenStorage.I.token!.isEmpty) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = '请先登录再使用数学计算功能';
        });
      }
      return;
    }
    try {
      final problems = await MathCalcRepository.I.generateProblems(widget.grade);

      if (mounted) {
        setState(() {
          _problems = problems;
          _loading = false;
        });
        _returnFromGame();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = describeError(e);
          _loading = false;
        });
        _returnFromGame();
      }
    }
  }

  bool _playingGame = false;

  /// 出题期间用户去玩小游戏时，出题结束后关闭小游戏（含横屏恢复）回到本页
  void _returnFromGame() {
    if (!_playingGame) return;
    _playingGame = false;
    closeGameRoutes();
  }

  MathCalcProblem? get _currentProblem =>
      _problems.isNotEmpty && _currentIndex < _problems.length
          ? _problems[_currentIndex]
          : null;

  void _submitAnswer() {
    final problem = _currentProblem;
    if (problem == null) return;

    final userAnswer = _answerController.text.trim();
    if (userAnswer.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('请输入答案'),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 1),
        ),
      );
      return;
    }

    final correct = _checkAnswer(userAnswer, problem.correctAnswer);

    setState(() {
      _submitted[problem.problemId] = true;
      _isCorrectMap[problem.problemId] = correct;
      _answers[problem.problemId] = userAnswer;
      if (correct) _correctCount++;
      _records.add(_AnswerRecord(
        problem: problem,
        userAnswer: userAnswer,
        correct: correct,
      ));
    });
  }

  /// 结算本次练习：上报任务进度、发放达标金币、收集错题。
  ///
  /// 必须在切到结果页（_finished = true）之前调用，否则数学计算的
  /// 每日任务进度、达标金币、错题收集都不会生效。
  void _reportResult() {
    if (_records.isEmpty) return;
    final accuracy = _correctCount / _records.length;
    TaskTracker.I.onPracticeComplete(
      'math_calc',
      _correctCount,
      _records.length,
      accuracy,
    );
    // 始终调用后端，由后端根据 math_calc_accuracy_threshold 判定是否发金币
    CoinService.I.rewardPractice('math_calc', accuracy).then((earned) {
      if (earned > 0 && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('恭喜获得 $earned 金币！'),
            backgroundColor: AppColors.secondary,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    });

    for (final record in _records) {
      if (!record.correct) {
        WrongQuestionService.I.addWrongQuestion({
          'subjectId': 'math',
          'sourceType': 'math_calc',
          'sourceId': record.problem.problemId,
          'questionContent': record.problem.content,
          'correctAnswer': record.problem.correctAnswer,
          'userAnswer': record.userAnswer,
        }).catchError((e) {
          debugPrint('数学错题上报失败: $e');
        });
      }
    }
  }

  void _goToQuestion(int index) {
    if (index < 0 || index >= _problems.length) return;
    setState(() {
      _currentIndex = index;
    });
    _restoreCurrentAnswer();
  }

  void _restoreCurrentAnswer() {
    final problem = _currentProblem;
    if (problem != null) {
      final saved = _answers[problem.problemId];
      _answerController.text = saved ?? '';
    } else {
      _answerController.clear();
    }
  }

  bool _checkAnswer(String user, String correct) {
    return MathAnswerMatcher.isCorrect(user, correct);
  }

  String get _gradeDisplayName {
    switch (widget.grade) {
      case '7':
        return '七年级';
      case '8':
        return '八年级';
      case '9':
        return '九年级';
      default:
        return widget.grade;
    }
  }

  @override
  Widget build(BuildContext context) {
    return XiaohuaKeyboardScope(
      enabled: true,
      controller: _keyboardController,
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBg,
        appBar: AppBar(
          title: Text(
            '数学计算 · $_gradeDisplayName',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          backgroundColor: AppColors.scaffoldBg,
          foregroundColor: AppColors.textDark,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => context.pop(),
          ),
        ),
        body: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(color: AppColors.secondary),
            const SizedBox(height: 20),
            const Text(
              'AI 正在出题，请稍候…',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              '每次生成全新的 10 道计算题，通常需要十几秒',
              style: TextStyle(fontSize: 12.5, color: AppColors.textGrey),
            ),
            const SizedBox(height: 20),
            TextButton.icon(
              onPressed: () {
                _playingGame = true;
                context.push('/game');
              },
              icon: const Icon(Icons.sports_esports, size: 18),
              label: const Text('等得无聊？去玩小游戏 🎮'),
            ),
          ],
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off, size: 48, color: AppColors.warning),
            const SizedBox(height: 12),
            Text(_error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textGrey)),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadProblems,
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('重试'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.secondary,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      );
    }

    if (_problems.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.inbox_outlined,
                size: 48, color: AppColors.textGrey),
            const SizedBox(height: 12),
            const Text('本次未生成题目',
                style: TextStyle(color: AppColors.textGrey, fontSize: 15)),
            const SizedBox(height: 4),
            const Text('请返回重试',
                style: TextStyle(color: AppColors.warning, fontSize: 13)),
            const SizedBox(height: 20),
            OutlinedButton(
              onPressed: () => context.pop(),
              child: const Text('返回'),
            ),
          ],
        ),
      );
    }

    if (_finished) {
      return _buildResult();
    }

    return _buildPracticePage();
  }

  Widget _buildPracticePage() {
    final problem = _currentProblem!;
    final isSubmitted = _submitted[problem.problemId] == true;
    final hasNext = _currentIndex < _problems.length - 1;
    final hasPrev = _currentIndex > 0;

    return Column(
      children: [
        // 进度条
        _buildProgressBar(),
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
                  _buildQuestionHeader(problem),
                  const SizedBox(height: 16),
                  _buildQuestionContent(problem),
                  if (problem.figure != null &&
                      (problem.figure as Map).isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _buildFigure(problem.figure!),
                  ],
                  const SizedBox(height: 24),
                  _buildAnswerArea(problem, isSubmitted),
                  if (isSubmitted) ...[
                    const SizedBox(height: 16),
                    _buildFeedback(problem),
                  ],
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ),
        // 底部导航
        _buildBottomNav(hasPrev, hasNext, isSubmitted),
        // 自定义数字键盘（默认数字模式）
        XiaohuaKeyboard(
          controller: _keyboardController,
          textEditingController: _answerController,
          focusNode: _focusNode,
          defaultMode: InputMode.numeric,
        ),
      ],
    );
  }

  Widget _buildProgressBar() {
    final progress = (_currentIndex + 1) / _problems.length;
    return Container(
      height: 4,
      color: AppColors.divider,
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: progress,
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.secondary, AppColors.secondaryLight],
            ),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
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
        itemCount: _problems.length,
        itemBuilder: (context, index) {
          final problem = _problems[index];
          final isCurrent = index == _currentIndex;
          final isDone = _submitted[problem.problemId] == true;
          final isCorrect = _isCorrectMap[problem.problemId];
          final statusColor = isDone
              ? (isCorrect == true ? AppColors.success : AppColors.error)
              : AppColors.textGrey;

          return GestureDetector(
            onTap: () => _goToQuestion(index),
            child: Container(
              width: 36,
              margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              decoration: BoxDecoration(
                color: isCurrent
                    ? AppColors.secondary
                    : isDone
                        ? (isCorrect == true
                            ? AppColors.success.withOpacity(0.12)
                            : AppColors.error.withOpacity(0.12))
                        : Colors.white.withOpacity(0.7),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isCurrent
                      ? AppColors.secondary
                      : isDone
                          ? (isCorrect == true
                              ? AppColors.success.withOpacity(0.25)
                              : AppColors.error.withOpacity(0.25))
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
                  color: isCurrent ? Colors.white : statusColor,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildQuestionHeader(MathCalcProblem problem) {
    final typeName = switch (problem.problemType) {
      'calculation' => '计算题',
      'fill_blank' => '填空题',
      'application' => '应用题',
      _ => '计算题',
    };
    final typeColor = switch (problem.problemType) {
      'application' => AppColors.typeShortAnswer,
      _ => AppColors.typeCalculation,
    };

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: typeColor.withOpacity(0.12),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            typeName,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: typeColor,
            ),
          ),
        ),
        const Spacer(),
        Text(
          '${_currentIndex + 1} / ${_problems.length}',
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textGrey,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildQuestionContent(MathCalcProblem problem) {
    return MixedMathText(
      text: problem.content,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.textDark,
        height: 1.6,
      ),
    );
  }

  Widget _buildFigure(Map<String, dynamic> figure) {
    try {
      return Container(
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
                  Icon(Icons.shape_line, size: 16, color: AppColors.secondary),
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
      debugPrint('图形渲染失败: $e');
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

  Widget _buildAnswerArea(MathCalcProblem problem, bool isSubmitted) {
    final isCorrect = _isCorrectMap[problem.problemId];
    final statusColor = isSubmitted
        ? (isCorrect == true ? AppColors.success : AppColors.error)
        : AppColors.greyBorder;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _answerController,
          focusNode: _focusNode,
          readOnly: XiaohuaKeyboardScope.isEnabled(context),
          showCursor: true,
          enabled: !isSubmitted,
          autofocus: !isSubmitted,
          decoration: InputDecoration(
            hintText: '请输入计算结果...',
            filled: true,
            fillColor: Colors.white.withOpacity(0.7),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: statusColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: statusColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: AppColors.secondary, width: 2),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
          style: const TextStyle(fontSize: 18),
          onSubmitted: isSubmitted ? null : (_) => _submitAnswer(),
        ),
      ],
    );
  }

  Widget _buildFeedback(MathCalcProblem problem) {
    final isCorrect = _isCorrectMap[problem.problemId];
    final userAnswer = _answers[problem.problemId] ?? '';
    final correct = isCorrect == true;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: correct ? AppColors.successBg : AppColors.errorLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: correct
              ? AppColors.success.withOpacity(0.2)
              : AppColors.error.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                correct ? Icons.check_circle : Icons.cancel,
                color: correct ? AppColors.success : AppColors.error,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                correct ? '回答正确！' : '回答错误',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: correct ? AppColors.success : AppColors.error,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          RichText(
            text: TextSpan(
              style: const TextStyle(fontSize: 14, color: AppColors.textDark),
              children: [
                const TextSpan(text: '你的答案：'),
                TextSpan(
                  text: userAnswer,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: correct ? AppColors.success : AppColors.error,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          RichText(
            text: TextSpan(
              style: const TextStyle(fontSize: 14, color: AppColors.textDark),
              children: [
                const TextSpan(text: '正确答案：'),
                TextSpan(
                  text: problem.correctAnswer,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.secondary,
                  ),
                ),
              ],
            ),
          ),
          if (problem.explanation != null &&
              problem.explanation!.isNotEmpty) ...[
            const SizedBox(height: 8),
            const Divider(height: 1),
            const SizedBox(height: 8),
            Text(
              '解析：${problem.explanation!}',
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textDark,
                height: 1.5,
              ),
            ),
          ],
        ],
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
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: ScratchPadButton(
                controller: _scratchPad,
                questionKey: () => 'q$_currentIndex',
                onOpen: () => _keyboardController.collapse(),
              ),
            ),
            const Spacer(),
            if (!isSubmitted)
              _buildNavButton(
                label: '提交答案',
                onTap: _submitAnswer,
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
                label: '查看结果',
                onTap: () {
                  _reportResult();
                  setState(() => _finished = true);
                },
                isPrimary: true,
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
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          gradient: isPrimary
              ? const LinearGradient(
                  colors: [AppColors.secondary, AppColors.secondaryLight],
                )
              : null,
          color: isPrimary ? null : Colors.white.withOpacity(0.7),
          borderRadius: BorderRadius.circular(30),
          border: isPrimary ? null : Border.all(color: AppColors.greyBorder),
          boxShadow: isPrimary
              ? [
                  BoxShadow(
                    color: AppColors.secondary.withOpacity(0.3),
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

  Widget _buildResult() {
    final total = _problems.length;
    final accuracy =
        total > 0 ? (_correctCount / total * 100).toStringAsFixed(0) : '0';
    final stars = _getStars(_correctCount / total);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Column(
          children: [
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.92),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withOpacity(0.7)),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.secondary.withOpacity(0.08),
                    blurRadius: 30,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Icon(Icons.emoji_events,
                      size: 56, color: AppColors.primary),
                  const SizedBox(height: 12),
                  const Text(
                    '练习完成！',
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    stars,
                    style: const TextStyle(fontSize: 36),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '正确率 $accuracy%',
                    style: const TextStyle(
                        fontSize: 16,
                        color: AppColors.secondary,
                        fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 16),
                  _buildStatRow('总题数', '$total'),
                  _buildStatRow('正确', '$_correctCount'),
                  _buildStatRow('错误', '${total - _correctCount}'),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      setState(() {
                        _currentIndex = 0;
                        _correctCount = 0;
                        _submitted.clear();
                        _isCorrectMap.clear();
                        _answers.clear();
                        _finished = false;
                        _records.clear();
                      });
                      _answerController.clear();
                    },
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text('重新练习'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.secondary,
                      side: const BorderSide(color: AppColors.secondary),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.arrow_back, size: 18),
                    label: const Text('返回选择'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.secondary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(fontSize: 14, color: AppColors.textGrey)),
          Text(value,
              style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark)),
        ],
      ),
    );
  }

  String _getStars(double accuracy) {
    if (accuracy >= 0.9) return '⭐⭐⭐⭐⭐';
    if (accuracy >= 0.8) return '⭐⭐⭐⭐';
    if (accuracy >= 0.6) return '⭐⭐⭐';
    if (accuracy >= 0.4) return '⭐⭐';
    return '⭐';
  }
}

class _AnswerRecord {
  final MathCalcProblem problem;
  final String userAnswer;
  final bool correct;
  const _AnswerRecord({
    required this.problem,
    required this.userAnswer,
    required this.correct,
  });
}
