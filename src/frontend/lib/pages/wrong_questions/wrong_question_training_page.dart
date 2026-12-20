import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_colors.dart';
import '../../config/app_config.dart';
import '../../services/task/task_tracker.dart';
import '../../services/wrong_question_service.dart';
import '../../widgets/gradient_background.dart';
import '../../widgets/mixed_math_text.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/keyboard/keyboard_controller.dart';
import '../../widgets/keyboard/keyboard_scope.dart';
import '../../widgets/keyboard/xiaohua_keyboard.dart';
import '../../widgets/scratch_pad/scratch_pad.dart';

/// 错题训练答题页
class WrongQuestionTrainingPage extends StatefulWidget {
  final String sessionId;

  /// 科目 ID（用于数学卷展示草稿纸入口）
  final String? subjectId;
  const WrongQuestionTrainingPage({
    super.key,
    required this.sessionId,
    this.subjectId,
  });

  @override
  State<WrongQuestionTrainingPage> createState() =>
      _WrongQuestionTrainingPageState();
}

class _WrongQuestionTrainingPageState extends State<WrongQuestionTrainingPage>
    with TickerProviderStateMixin {
  List<Map<String, dynamic>> _questions = [];
  bool _loading = true;
  int _currentIndex = 0;
  final Map<int, String> _answers = {};
  final _answerController = TextEditingController();
  final _focusNode = FocusNode();
  final _keyboardController = XiaohuaKeyboardController();
  final _scratchPad = ScratchPadController();
  bool _submitting = false;
  bool _finished = false;
  bool _showingFeedback = false;
  Map<String, dynamic>? _feedbackResult;
  Map<String, dynamic>? _result;

  late AnimationController _feedbackController;
  late AnimationController _resultController;

  @override
  void initState() {
    super.initState();
    _feedbackController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _resultController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    // 焦点变化时通知键盘控制器：获得焦点→弹出键盘
    // 与 quiz_page.dart US-018 修复模式一致，手动监听确保键盘能弹出
    _focusNode.addListener(_onFocusChange);
    _loadQuestions();
  }

  void _onFocusChange() {
    if (_focusNode.hasFocus) {
      _keyboardController.attach(_answerController, _focusNode);
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _feedbackController.dispose();
    _resultController.dispose();
    _answerController.dispose();
    _focusNode.dispose();
    _keyboardController.dispose();
    _scratchPad.dispose();
    super.dispose();
  }

  Future<void> _loadQuestions() async {
    try {
      final questions =
          await WrongQuestionService.I.getTrainingQuestions(widget.sessionId);
      if (mounted) {
        setState(() {
          _questions = questions;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('加载题目失败: $e')),
        );
      }
    }
  }

  Future<void> _submitAnswer() async {
    final question = _questions[_currentIndex];
    final questionOrder = question['questionOrder'] as int;
    final options = (question['options'] as List<dynamic>?)?.cast<String>();

    String userAnswer;
    if (options != null && options.isNotEmpty) {
      // 选择题：从 _answers map 读取选项字母
      userAnswer = _answers[questionOrder] ?? '';
    } else {
      // 填空题/简答题：从文本控制器读取
      userAnswer = _answerController.text.trim();
      _answers[questionOrder] = userAnswer;
    }

    if (userAnswer.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请先填写答案')),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      final feedback = await WrongQuestionService.I.submitAnswer(
        widget.sessionId,
        questionOrder,
        userAnswer,
      );
      if (mounted) {
        setState(() {
          _submitting = false;
          _showingFeedback = true;
          _feedbackResult = feedback;
        });
        _feedbackController.forward(from: 0);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _submitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('提交失败: $e')),
        );
      }
    }
  }

  void _nextQuestion() {
    if (_currentIndex < _questions.length - 1) {
      // 收起键盘，避免旧状态残留
      _keyboardController.collapse();
      setState(() {
        _currentIndex++;
        _showingFeedback = false;
        _feedbackResult = null;
      });
      // 切换题目时清空输入框（原版无外部 controller 会自动清空）
      _answerController.clear();
    } else {
      _finishTraining();
    }
  }

  Future<void> _finishTraining() async {
    setState(() => _submitting = true);
    try {
      final result =
          await WrongQuestionService.I.finishTraining(widget.sessionId);
      if (mounted) {
        setState(() {
          _finished = true;
          _result = result;
          _submitting = false;
        });
        _resultController.forward(from: 0);
        final cleared = result['cleared'] as bool? ?? false;
        if (cleared) {
          TaskTracker.I.onWrongQuestionTrainingComplete();
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _submitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('结束训练失败: $e')),
        );
      }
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
          title:
              const Text('错题训练', style: TextStyle(fontWeight: FontWeight.w700)),
          backgroundColor: Colors.transparent,
          foregroundColor: AppColors.textDark,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.close_rounded),
            onPressed: () => _showQuitDialog(),
          ),
        ),
        body: GradientBackground(
          child: SafeArea(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _finished
                    ? _buildResultView()
                    : _buildQuestionView(),
          ),
        ),
      ),
    );
  }

  Widget _buildQuestionView() {
    final question = _questions[_currentIndex];
    final questionOrder = question['questionOrder'] as int;
    final options = (question['options'] as List<dynamic>?)?.cast<String>();

    return Column(
      children: [
        // 进度指示器
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: _buildProgressIndicator(),
        ),
        Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () => _keyboardController.collapse(),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) {
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.05, 0),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
              child: SingleChildScrollView(
                key: ValueKey(_currentIndex),
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 题目类型标签 + 题号
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                AppColors.primary,
                                AppColors.primaryLight
                              ],
                            ),
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withOpacity(0.2),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Text(
                            _typeLabel(question['type'] as int),
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '第 ${_currentIndex + 1} / ${_questions.length} 题',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textGrey.withOpacity(0.8),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    // 题目内容
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border:
                            Border.all(color: Colors.grey.shade100, width: 1.5),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.shadowOuter.withOpacity(0.3),
                            blurRadius: 16,
                            spreadRadius: -2,
                            offset: const Offset(0, 6),
                          ),
                          const BoxShadow(
                            color: AppColors.innerHighlight,
                            blurRadius: 2,
                            offset: Offset(0, -1),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (_isImageQuestion(question))
                            Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.subjectEnglish.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                '图形题',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.subjectEnglish,
                                ),
                              ),
                            ),
                          MixedMathText(
                            text: question['content'] as String,
                            style: const TextStyle(
                              fontSize: 16,
                              color: AppColors.textDark,
                              fontWeight: FontWeight.w700,
                              height: 1.7,
                            ),
                          ),
                          if (_isImageQuestion(question)) ...[
                            const SizedBox(height: 16),
                            _buildQuestionImage(
                                question['imageUrl'] as String),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (!_showingFeedback) ...[
                      // 选项或输入框
                      if (options != null && options.isNotEmpty)
                        ...options.asMap().entries.map((entry) {
                          final index = entry.key;
                          final option = entry.value;
                          final letter = String.fromCharCode(65 + index);
                          final isSelected = _answers[questionOrder] == letter;
                          return _OptionCard(
                            label: letter,
                            text: option,
                            isSelected: isSelected,
                            index: index,
                            onTap: () => setState(
                                () => _answers[questionOrder] = letter),
                          );
                        })
                      else
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                                color: Colors.grey.shade200, width: 1.5),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.shadowOuter.withOpacity(0.3),
                                blurRadius: 12,
                                spreadRadius: -2,
                                offset: const Offset(0, 4),
                              ),
                              const BoxShadow(
                                color: AppColors.innerHighlight,
                                blurRadius: 1,
                                offset: Offset(0, -1),
                              ),
                            ],
                          ),
                          child: TextField(
                            controller: _answerController,
                            focusNode: _focusNode,
                            readOnly: XiaohuaKeyboardScope.isEnabled(context),
                            showCursor: true,
                            maxLines: 5,
                            style: const TextStyle(
                              fontSize: 15,
                              color: AppColors.textDark,
                              fontWeight: FontWeight.w600,
                            ),
                            decoration: InputDecoration(
                              hintText: '请输入你的答案...',
                              contentPadding: const EdgeInsets.all(18),
                              border: InputBorder.none,
                              hintStyle: TextStyle(
                                  color: Colors.grey.shade400, fontSize: 15),
                            ),
                          ),
                        ),
                    ] else ...[
                      _buildFeedbackCard(),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        // 底部按钮
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.subjectId == 'math')
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: ScratchPadButton(
                      controller: _scratchPad,
                      questionKey: () =>
                          'q${_questions[_currentIndex]['questionOrder']}',
                      onOpen: () => _keyboardController.collapse(),
                    ),
                  ),
                ),
              PrimaryButton(
                label: _showingFeedback
                    ? (_currentIndex < _questions.length - 1 ? '下一题' : '完成训练')
                    : '提交答案',
                loading: _submitting,
                onPressed: _showingFeedback ? _nextQuestion : _submitAnswer,
              ),
            ],
          ),
        ),
        // 自定义键盘面板
        XiaohuaKeyboard(
          controller: _keyboardController,
          textEditingController: _answerController,
          focusNode: _focusNode,
        ),
      ],
    );
  }

  Widget _buildProgressIndicator() {
    final progress = (_currentIndex + 1) / _questions.length;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '训练进度',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textGrey.withOpacity(0.7),
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '${(progress * 100).toInt()}%',
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // 分段圆点进度条
        Row(
          children: List.generate(_questions.length, (index) {
            final isCompleted = index < _currentIndex ||
                (index == _currentIndex && _showingFeedback);
            final isCurrent = index == _currentIndex && !_showingFeedback;

            return Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                margin: EdgeInsets.only(
                  right: index < _questions.length - 1 ? 4 : 0,
                ),
                height: 6,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(3),
                  color: isCompleted
                      ? AppColors.primary
                      : isCurrent
                          ? AppColors.primary.withOpacity(0.3)
                          : Colors.grey.shade200,
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildResultView() {
    final accuracy = (_result?['accuracy'] as num?)?.toDouble() ?? 0;
    final correctCount = (_result?['correctCount'] as num?)?.toInt() ?? 0;
    final totalCount = (_result?['totalCount'] as num?)?.toInt() ?? 0;
    final earnedCoins = (_result?['earnedCoins'] as num?)?.toInt() ?? 0;
    final passed = accuracy >= 50;

    return AnimatedBuilder(
      animation: _resultController,
      builder: (context, child) {
        final mainFade =
            Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(
          parent: _resultController,
          curve: const Interval(0.0, 0.4, curve: Curves.easeOut),
        ));
        final mainSlide = Tween<Offset>(
          begin: const Offset(0, 0.3),
          end: Offset.zero,
        ).animate(CurvedAnimation(
          parent: _resultController,
          curve: const Interval(0.0, 0.5, curve: Curves.easeOutCubic),
        ));
        final ringProgress =
            Tween<double>(begin: 0, end: accuracy / 100).animate(
          CurvedAnimation(
            parent: _resultController,
            curve: const Interval(0.2, 0.8, curve: Curves.easeOutCubic),
          ),
        );
        final statsFade =
            Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(
          parent: _resultController,
          curve: const Interval(0.5, 0.8, curve: Curves.easeOut),
        ));
        final buttonSlide = Tween<Offset>(
          begin: const Offset(0, 0.5),
          end: Offset.zero,
        ).animate(CurvedAnimation(
          parent: _resultController,
          curve: const Interval(0.6, 1.0, curve: Curves.easeOutCubic),
        ));

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              FadeTransition(
                opacity: mainFade,
                child: SlideTransition(
                  position: mainSlide,
                  child: _buildResultRing(ringProgress, accuracy, passed),
                ),
              ),
              const SizedBox(height: 28),
              FadeTransition(
                opacity: mainFade,
                child: SlideTransition(
                  position: mainSlide,
                  child: Text(
                    passed ? '训练完成！' : '训练结束',
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textDark,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              FadeTransition(
                opacity: mainFade,
                child: Text(
                  passed ? '表现不错，继续加油！' : '再接再厉，下次一定更好！',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textGrey.withOpacity(0.85),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              FadeTransition(
                opacity: statsFade,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.grey.shade100),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 16,
                        spreadRadius: -2,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _ResultStatItem(
                          icon: Icons.check_circle_rounded,
                          value: '$correctCount',
                          label: '答对',
                          color: AppColors.success,
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 40,
                        color: Colors.grey.shade200,
                      ),
                      Expanded(
                        child: _ResultStatItem(
                          icon: Icons.help_outline_rounded,
                          value: '$totalCount',
                          label: '总题数',
                          color: AppColors.primary,
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 40,
                        color: Colors.grey.shade200,
                      ),
                      if (earnedCoins > 0)
                        Expanded(
                          child: _ResultStatItem(
                            icon: Icons.monetization_on_rounded,
                            value: '$earnedCoins',
                            label: '金币',
                            color: Colors.amber.shade700,
                          ),
                        )
                      else
                        Expanded(
                          child: _ResultStatItem(
                            icon: Icons.percent_rounded,
                            value: '${accuracy.toStringAsFixed(0)}%',
                            label: '正确率',
                            color:
                                passed ? AppColors.success : AppColors.warning,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (earnedCoins > 0) ...[
                const SizedBox(height: 16),
                FadeTransition(
                  opacity: statsFade,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.amber.withOpacity(0.12),
                          Colors.amber.withOpacity(0.04),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: Colors.amber.withOpacity(0.2), width: 1.5),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.monetization_on_rounded,
                            color: Colors.amber.shade700, size: 22),
                        const SizedBox(width: 8),
                        Text(
                          '获得 $earnedCoins 金币',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.amber.shade800,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 32),
              SlideTransition(
                position: buttonSlide,
                child: PrimaryButton(
                  label: '返回错题本',
                  onPressed: () => context.go('/wrong-questions'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildResultRing(
      Animation<double> progress, double accuracy, bool passed) {
    return AnimatedBuilder(
      animation: progress,
      builder: (context, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            // 外圈光晕
            Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: passed
                    ? AppColors.primaryLight.withOpacity(0.08)
                    : AppColors.greyLight,
              ),
            ),
            // 环形进度
            SizedBox(
              width: 120,
              height: 120,
              child: CircularProgressIndicator(
                value: progress.value,
                strokeWidth: 10,
                backgroundColor: Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation<Color>(
                  passed
                      ? AppColors.primary
                      : AppColors.textGrey.withOpacity(0.5),
                ),
              ),
            ),
            // 中心内容
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  passed ? Icons.emoji_events_rounded : Icons.school_rounded,
                  size: 32,
                  color: passed
                      ? AppColors.primaryLight
                      : AppColors.textGrey.withOpacity(0.5),
                ),
                const SizedBox(height: 4),
                Text(
                  '${(progress.value * accuracy).toStringAsFixed(0)}%',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: passed ? AppColors.primary : AppColors.textGrey,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildFeedbackCard() {
    final isCorrect = _feedbackResult?['isCorrect'] as bool? ?? false;
    final correctAnswer = _feedbackResult?['correctAnswer'] as String? ?? '';
    final explanation = _feedbackResult?['explanation'] as String? ?? '';
    final question = _questions[_currentIndex];
    final questionOrder = question['questionOrder'] as int;
    final userAnswer = _answers[questionOrder] ?? '';

    return AnimatedBuilder(
      animation: _feedbackController,
      builder: (context, child) {
        final fadeAnim =
            Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(
          parent: _feedbackController,
          curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
        ));
        final slideAnim = Tween<Offset>(
          begin: const Offset(0, 0.2),
          end: Offset.zero,
        ).animate(CurvedAnimation(
          parent: _feedbackController,
          curve: const Interval(0.0, 0.6, curve: Curves.easeOutCubic),
        ));

        return FadeTransition(
          opacity: fadeAnim,
          child: SlideTransition(
            position: slideAnim,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isCorrect
                      ? [
                          AppColors.successBg,
                          AppColors.successBg.withOpacity(0.5),
                        ]
                      : [
                          AppColors.errorLight,
                          AppColors.errorLight.withOpacity(0.5),
                        ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isCorrect
                      ? AppColors.success.withOpacity(0.3)
                      : AppColors.error.withOpacity(0.3),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: (isCorrect ? AppColors.success : AppColors.error)
                        .withOpacity(0.08),
                    blurRadius: 16,
                    spreadRadius: -2,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: isCorrect
                              ? AppColors.success.withOpacity(0.12)
                              : AppColors.error.withOpacity(0.12),
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          isCorrect ? Icons.check_rounded : Icons.close_rounded,
                          color:
                              isCorrect ? AppColors.success : AppColors.error,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        isCorrect ? '回答正确！' : '回答错误',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color:
                              isCorrect ? AppColors.success : AppColors.error,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildFeedbackRow(
                    '你的答案',
                    userAnswer,
                    isCorrect ? AppColors.success : AppColors.error,
                    isCorrect
                        ? Icons.check_circle_outline
                        : Icons.cancel_outlined,
                  ),
                  const SizedBox(height: 10),
                  _buildFeedbackRow(
                    '正确答案',
                    correctAnswer,
                    AppColors.success,
                    Icons.check_circle_rounded,
                  ),
                  if (explanation.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Container(
                      height: 1,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            (isCorrect ? AppColors.success : AppColors.error)
                                .withOpacity(0.2),
                            (isCorrect ? AppColors.success : AppColors.error)
                                .withOpacity(0.05),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Icon(
                          Icons.lightbulb_outline,
                          size: 16,
                          color: AppColors.textGrey.withOpacity(0.6),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '解析',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textDark.withOpacity(0.8),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    MixedMathText(
                      text: explanation,
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.textGrey.withOpacity(0.9),
                        height: 1.7,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFeedbackRow(
      String label, String value, Color valueColor, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: valueColor.withOpacity(0.7)),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textGrey.withOpacity(0.7),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                MixedMathText(
                  text: value,
                  style: TextStyle(
                    fontSize: 15,
                    color: valueColor,
                    fontWeight: FontWeight.w700,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  bool _isImageQuestion(Map<String, dynamic> question) {
    final url = question['imageUrl'] as String?;
    return url != null && url.trim().isNotEmpty;
  }

  /// 图形题配图：相对 URL 拼接服务器地址，与闯关答题页保持一致
  Widget _buildQuestionImage(String imageUrl) {
    final resolvedUrl =
        imageUrl.startsWith('http://') || imageUrl.startsWith('https://')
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

  String _typeLabel(int type) {
    return switch (type) {
      1 => '选择题',
      2 => '填空题',
      3 => '简答题',
      _ => '未知题型',
    };
  }

  void _showQuitDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFFFDFBF7),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          '确认退出',
          style:
              TextStyle(fontWeight: FontWeight.w800, color: AppColors.textDark),
        ),
        content: const Text(
          '退出后训练进度将丢失，确定要退出吗？',
          style: TextStyle(color: AppColors.textGrey, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            style: TextButton.styleFrom(foregroundColor: AppColors.textGrey),
            child:
                const Text('取消', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.go('/wrong-questions');
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child:
                const Text('退出', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

class _OptionCard extends StatefulWidget {
  final String label;
  final String text;
  final bool isSelected;
  final int index;
  final VoidCallback onTap;

  const _OptionCard({
    required this.label,
    required this.text,
    required this.isSelected,
    required this.index,
    required this.onTap,
  });

  @override
  State<_OptionCard> createState() => _OptionCardState();
}

class _OptionCardState extends State<_OptionCard>
    with SingleTickerProviderStateMixin {
  bool _pressed = false;
  late AnimationController _selectController;

  @override
  void initState() {
    super.initState();
    _selectController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  @override
  void didUpdateWidget(_OptionCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSelected && !oldWidget.isSelected) {
      _selectController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _selectController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      child: AnimatedScale(
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOutBack,
        scale: _pressed ? 0.97 : 1.0,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: widget.isSelected
                ? AppColors.primary.withOpacity(0.06)
                : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color:
                  widget.isSelected ? AppColors.primary : Colors.grey.shade200,
              width: widget.isSelected ? 2 : 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: (widget.isSelected
                        ? AppColors.primary
                        : AppColors.shadowOuter)
                    .withOpacity(
                        _pressed ? 0.1 : (widget.isSelected ? 0.12 : 0.35)),
                blurRadius: _pressed ? 6 : (widget.isSelected ? 12 : 14),
                spreadRadius: -2,
                offset: Offset(0, _pressed ? 2 : (widget.isSelected ? 5 : 6)),
              ),
              const BoxShadow(
                color: AppColors.innerHighlight,
                blurRadius: 1,
                offset: Offset(0, -1),
              ),
            ],
          ),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOutCubic,
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  gradient: widget.isSelected
                      ? const LinearGradient(
                          colors: [AppColors.primary, AppColors.primaryLight],
                        )
                      : LinearGradient(
                          colors: [
                            Colors.grey.shade100,
                            Colors.grey.shade50,
                          ],
                        ),
                  shape: BoxShape.circle,
                  boxShadow: widget.isSelected
                      ? [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.25),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : null,
                ),
                alignment: Alignment.center,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: widget.isSelected
                      ? const Icon(Icons.check_rounded,
                          color: Colors.white, size: 20)
                      : Text(
                          widget.label,
                          key: ValueKey('label_${widget.label}'),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textGrey,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: MixedMathText(
                  text: widget.text,
                  style: TextStyle(
                    fontSize: 14,
                    color: widget.isSelected
                        ? AppColors.textDark
                        : AppColors.textGrey.withOpacity(0.9),
                    fontWeight:
                        widget.isSelected ? FontWeight.w700 : FontWeight.w500,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultStatItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _ResultStatItem({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 20, color: color.withOpacity(0.7)),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: AppColors.textGrey.withOpacity(0.7),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
