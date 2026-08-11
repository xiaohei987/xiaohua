import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/poems/poem_data.dart';
import '../../models/poem.dart';
import '../../config/app_colors.dart';
import '../../services/coin_service.dart';
import '../../services/poem/poem_storage.dart';
import '../../services/progress_sync_service.dart';
import '../../services/store_service.dart';
import '../../services/task/task_tracker.dart';
import '../../services/wrong_question_service.dart';
import '../../widgets/gradient_background.dart';
import '../../widgets/keyboard/keyboard_controller.dart';
import '../../widgets/keyboard/keyboard_scope.dart';
import '../../widgets/keyboard/xiaohua_keyboard.dart';

class PoemDictationPage extends StatefulWidget {
  final String poemId;
  final String mode;

  const PoemDictationPage(
      {super.key, required this.poemId, this.mode = 'select'});

  @override
  State<PoemDictationPage> createState() => _PoemDictationPageState();
}

class _PoemDictationPageState extends State<PoemDictationPage> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  final _keyboardController = XiaohuaKeyboardController();
  String _mode = 'preview'; // 'preview' | 'writing' | 'results'
  DictationResult? _result;
  late Poem _poem;
  String? _hintText;
  bool _usingHint = false;

  // 倒计时自动隐藏
  int _displaySeconds = 60;
  int _remainingSeconds = 0;
  bool _sentenceVisible = true;
  bool _timerActive = false;
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    _poem = PoemData.I.getPoemById(widget.poemId)!;
    _controller.addListener(_onTextChanged);
    _loadDisplayConfig();
  }

  void _loadDisplayConfig() {
    CoinService.I.fetchThresholds().then((t) {
      if (mounted) {
        setState(() => _displaySeconds = t['sentence_display_seconds'] ?? 60);
      }
    }).catchError((_) {});
  }

  void _onTextChanged() {
    setState(() {});
  }

  @override
  void dispose() {
    _timerActive = false;
    _countdownTimer?.cancel();
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    _focusNode.dispose();
    _keyboardController.dispose();
    super.dispose();
  }

  void _startCountdown() {
    if (_timerActive) return;
    _countdownTimer?.cancel();
    if (_displaySeconds <= 0) return;
    setState(() {
      _sentenceVisible = true;
      _remainingSeconds = _displaySeconds;
    });
    _timerActive = true;
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || !_timerActive) {
        _timerActive = false;
        return;
      }
      if (_remainingSeconds <= 1) {
        _timerActive = false;
        _countdownTimer?.cancel();
        setState(() {
          _remainingSeconds = 0;
          _sentenceVisible = false;
        });
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _result = DictationResult.reciteComputeLCS(_poem, text);
      _mode = 'results';
    });

    // 保存结果以触发解锁
    PoemStorage.I.saveResult(_poem.id, 'dictation', _result!.charAccuracy);
    ProgressSyncService.I
        .savePoemProgress(_poem.id, 'dictation', _result!.charAccuracy);

    // 上报任务进度
    if (_result != null) {
      TaskTracker.I.onPracticeComplete(
        'poem_dictation',
        _result!.charMatchCount,
        _result!.charTotalCount,
        _result!.charAccuracy,
      );

      if (widget.mode == 'random') {
        TaskTracker.I.onPoemRandom('dictation', _result!.charAccuracy);
      }

      // 获取阈值并判定是否发放金币
      CoinService.I.fetchThresholds().then((thresholds) {
        final threshold =
            (thresholds['poem_dictation_accuracy_threshold'] ?? 60) / 100.0;
        if (_result!.charAccuracy >= threshold && mounted) {
          CoinService.I
              .rewardPractice('poem_dictation', _result!.charAccuracy)
              .then((earned) {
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
        }
      }).catchError((e) {
        debugPrint('获取阈值失败: $e');
      });

      // 上报错题
      for (final lr in _result!.lineResults) {
        if (!lr.isCorrect && !lr.isExtra) {
          WrongQuestionService.I.addWrongQuestion({
            'subjectId': 'chinese',
            'sourceType': 'poem',
            'sourceId': _poem.id,
            'questionContent': lr.correctLine,
            'correctAnswer': lr.correctLine,
            'userAnswer': lr.userLine ?? '',
          }).catchError((e) {
            debugPrint('古诗错题上报失败: $e');
          });
        }
      }
    }
  }

  void _startDictation() {
    setState(() => _mode = 'writing');
    _startCountdown();
  }

  void _retry() {
    _countdownTimer?.cancel();
    setState(() {
      _controller.clear();
      _mode = 'preview';
      _result = null;
      _hintText = null;
    });
  }

  Future<void> _useHintCard() async {
    if (_usingHint) return;
    setState(() => _usingHint = true);
    try {
      await StoreService.I.useItem('hint_pack');
      if (!mounted) return;
      // 生成提示：每行首字
      final hint = _poem.lines.map((line) {
        final clean = line.replaceAll(RegExp(r'[，。、！？：；""' '（）《》s]'), '');
        return clean.isNotEmpty ? '${clean[0]}...' : '';
      }).join('\n');
      setState(() => _hintText = hint);
      _startCountdown();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('使用1张提示卡，已显示每句首字提示'),
          backgroundColor: AppColors.warning,
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('提示卡不足，请前往小银行兑换')),
        );
      }
    } finally {
      if (mounted) setState(() => _usingHint = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return XiaohuaKeyboardScope(
      enabled: true,
      controller: _keyboardController,
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBg,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          title: const Text(
            '古诗默写',
            style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1.5),
          ),
          backgroundColor: Colors.transparent,
          foregroundColor: AppColors.secondary,
          elevation: 0,
        ),
        body: GradientBackground(
          child: SafeArea(
            child: _mode == 'preview'
                ? _buildPreviewView()
                : _mode == 'writing'
                    ? _buildWritingView()
                    : _buildResultView(),
          ),
        ),
      ),
    );
  }

  // ========================================
  // 预览视图
  // ========================================
  Widget _buildPreviewView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildPoemInfoCard(),
            const SizedBox(height: 20),
            _buildFullContentCard(),
            const SizedBox(height: 24),
            _buildStartButton(),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildFullContentCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.7)),
        boxShadow: [
          BoxShadow(
            color: AppColors.secondary.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: const Icon(Icons.visibility,
                    color: AppColors.primary, size: 18),
              ),
              const SizedBox(width: 10),
              const Text(
                '默写内容预览',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.scaffoldBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _poem.lines.asMap().entries.map((entry) {
                final index = entry.key + 1;
                final line = entry.value;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        margin: const EdgeInsets.only(right: 10, top: 2),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '$index',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          line,
                          style: const TextStyle(
                            fontSize: 16,
                            height: 1.8,
                            color: AppColors.textDark,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStartButton() {
    return SizedBox(
      height: 54,
      child: ElevatedButton(
        onPressed: _startDictation,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.edit, size: 20),
            SizedBox(width: 8),
            Text(
              '开始默写',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ========================================
  // 默写视图
  // ========================================

  Widget _buildSentenceCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.7)),
        boxShadow: [
          BoxShadow(
            color: AppColors.secondary.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: const Icon(Icons.menu_book,
                    color: AppColors.primary, size: 18),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  '古诗内容',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.secondary,
                  ),
                ),
              ),
              // 倒计时徽章
              if (_displaySeconds > 0)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _remainingSeconds <= 10
                        ? AppColors.error.withOpacity(0.12)
                        : AppColors.primary.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _sentenceVisible ? Icons.timer : Icons.visibility_off,
                        size: 16,
                        color: _remainingSeconds <= 10
                            ? AppColors.error
                            : AppColors.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _sentenceVisible ? '${_remainingSeconds}s' : '已隐藏',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: _remainingSeconds <= 10
                              ? AppColors.error
                              : AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          if (_sentenceVisible || _displaySeconds <= 0)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.scaffoldBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: _poem.lines.asMap().entries.map((entry) {
                  final index = entry.key + 1;
                  final line = entry.value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          margin: const EdgeInsets.only(right: 10, top: 2),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '$index',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            line,
                            style: const TextStyle(
                              fontSize: 16,
                              height: 1.8,
                              color: AppColors.textDark,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            )
          else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                children: [
                  Icon(Icons.visibility_off,
                      size: 36, color: Colors.grey.shade400),
                  const SizedBox(height: 8),
                  Text(
                    '内容已隐藏，请凭记忆默写',
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildWritingView() {
    return Column(
      children: [
        Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () => _keyboardController.collapse(),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildPoemInfoCard(),
                    const SizedBox(height: 20),
                    _buildSentenceCard(),
                    const SizedBox(height: 20),
                    _buildInputArea(),
                    if (_hintText != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.amber.shade50,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.amber.shade200),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.lightbulb_rounded,
                                    size: 16, color: AppColors.warning),
                                SizedBox(width: 6),
                                Text('提示',
                                    style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.warning)),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(_hintText!,
                                style: const TextStyle(
                                    fontSize: 15,
                                    height: 1.8,
                                    color: AppColors.textDark)),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: OutlinedButton.icon(
                        onPressed: _usingHint ? null : _useHintCard,
                        icon: _usingHint
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.lightbulb_outline, size: 18),
                        label: const Text('使用提示卡',
                            style: TextStyle(fontWeight: FontWeight.w600)),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.warning,
                          side: const BorderSide(
                              color: AppColors.warning, width: 1.2),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildSubmitButton(),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
        ),
        // 自定义键盘面板
        XiaohuaKeyboard(
          controller: _keyboardController,
          textEditingController: _controller,
          focusNode: _focusNode,
        ),
      ],
    );
  }

  Widget _buildPoemInfoCard() {
    return Container(
      padding: const EdgeInsets.all(24),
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
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${_poem.dynasty} · ${_poem.author}',
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.warning,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            _poem.title,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _SemesterTag(semester: _poem.semester),
              const SizedBox(width: 8),
              Text(
                '共 ${_poem.lineCount} 句',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textGrey,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.7)),
        boxShadow: [
          BoxShadow(
            color: AppColors.secondary.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: const Icon(Icons.edit_note,
                    color: AppColors.primary, size: 18),
              ),
              const SizedBox(width: 10),
              const Text(
                '请默写全诗',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            focusNode: _focusNode,
            readOnly: XiaohuaKeyboardScope.of(context).enabled,
            showCursor: true,
            maxLines: null,
            minLines: 10,
            style: const TextStyle(
              fontSize: 17,
              height: 2.0,
              color: AppColors.textDark,
              letterSpacing: 1,
            ),
            decoration: InputDecoration(
              hintText: '在此默写《${_poem.title}》…',
              hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 15),
              filled: true,
              fillColor: AppColors.scaffoldBg,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide:
                    const BorderSide(color: AppColors.primary, width: 1.8),
              ),
              contentPadding: const EdgeInsets.all(18),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      height: 52,
      child: ElevatedButton(
        onPressed: _controller.text.trim().isEmpty ? null : _submit,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.grey.shade300,
          disabledForegroundColor: Colors.grey.shade500,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
        ),
        child: const Text(
          '提交默写',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }

  // ========================================
  // 结果视图
  // ========================================
  Widget _buildResultView() {
    final r = _result!;
    final accuracy = r.accuracy;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  _buildScoreCircle(accuracy),
                  const SizedBox(height: 16),
                  _buildStars(r.starCount),
                  const SizedBox(height: 8),
                  Text(
                    _poem.title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '默对 ${_result!.charMatchCount} / ${_result!.charTotalCount} 字',
                    style: const TextStyle(
                      fontSize: 15,
                      color: AppColors.textGrey,
                    ),
                  ),
                  if (_result!.charAccuracy >= 0.6) ...[
                    const SizedBox(height: 12),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.monetization_on_rounded,
                            size: 18, color: AppColors.warning),
                        SizedBox(width: 4),
                        Text(
                          '+2 金币',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.warning,
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 24),
                  _buildLineComparison(r),
                ],
              ),
            ),
          ),
        ),
        _buildBottomActions(),
      ],
    );
  }

  Widget _buildScoreCircle(double accuracy) {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primaryLight, AppColors.primary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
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
            style: TextStyle(color: Colors.white, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildStars(int stars) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (i) {
        return Icon(
          i < stars ? Icons.star : Icons.star_border,
          color: i < stars ? AppColors.primary : Colors.grey.shade300,
          size: 36,
        );
      }),
    );
  }

  Widget _buildLineComparison(DictationResult r) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.secondary.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '逐句对比',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 16),
          ...r.lineResults.asMap().entries.map((entry) {
            final i = entry.key;
            final lr = entry.value;
            return _buildLineItem(i + 1, lr);
          }),
        ],
      ),
    );
  }

  Widget _buildLineItem(int index, LineResult lr) {
    Color bgColor;
    IconData icon;
    Color iconColor;

    if (lr.isCorrect) {
      bgColor = AppColors.successBg;
      icon = Icons.check_circle;
      iconColor = AppColors.secondary;
    } else if (lr.isMissing) {
      bgColor = const Color(0xFFF5F0E0);
      icon = Icons.remove_circle_outline;
      iconColor = AppColors.warning;
    } else if (lr.isExtra) {
      bgColor = const Color(0xFFFEF3E0);
      icon = Icons.add_circle_outline;
      iconColor = AppColors.warning;
    } else if (lr.charAccuracy > 0) {
      bgColor = const Color(0xFFF5F0E0);
      icon = Icons.warning_amber_rounded;
      iconColor = AppColors.warning;
    } else {
      bgColor = AppColors.errorLight;
      icon = Icons.cancel;
      iconColor = AppColors.error;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(6),
                ),
                alignment: Alignment.center,
                child: Text(
                  '$index',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: iconColor,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Icon(icon, size: 18, color: iconColor),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (lr.isMissing) ...[
                      const Text(
                        '（漏写）',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.warning,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        lr.correctLine,
                        style: const TextStyle(
                          fontSize: 15,
                          color: AppColors.secondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ] else if (lr.isExtra) ...[
                      Text(
                        lr.userLine!,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.warning,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                      const Text(
                        '（多余）',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.warning,
                        ),
                      ),
                    ] else if (lr.isCorrect) ...[
                      Text(
                        lr.userLine!,
                        style: const TextStyle(
                          fontSize: 15,
                          color: AppColors.secondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ] else if (lr.charAccuracy > 0) ...[
                      _buildCharDiff(lr.userLine!, lr.correctLine),
                      const SizedBox(height: 6),
                      Text(
                        '${lr.charMatchCount}/${lr.charTotalCount} 字正确 (${(lr.charAccuracy * 100).toInt()}%)',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.warning,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ] else ...[
                      Text(
                        lr.userLine!,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.error,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '正确：${lr.correctLine}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.secondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 逐字对比着色：显示原文，对的绿色，错的红色
  Widget _buildCharDiff(String userText, String correctText) {
    final userChars = DictationResult.normalize(userText).split('');
    final correctChars = DictationResult.normalize(correctText).split('');
    final spans = <InlineSpan>[];

    for (var i = 0; i < correctChars.length; i++) {
      if (i < userChars.length) {
        final match = userChars[i] == correctChars[i];
        spans.add(WidgetSpan(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
            decoration: BoxDecoration(
              color: match ? AppColors.successBg : AppColors.errorLight,
              borderRadius: BorderRadius.circular(3),
              border: Border.all(
                color: match
                    ? AppColors.success.withOpacity(0.3)
                    : AppColors.error.withOpacity(0.3),
                width: 0.5,
              ),
            ),
            child: Text(
              correctChars[i],
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: match ? AppColors.secondary : AppColors.error,
              ),
            ),
          ),
        ));
      } else {
        spans.add(WidgetSpan(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
            decoration: BoxDecoration(
              color: AppColors.errorLight,
              borderRadius: BorderRadius.circular(3),
              border: Border.all(
                color: AppColors.error.withOpacity(0.3),
                width: 0.5,
              ),
            ),
            child: Text(
              correctChars[i],
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ));
      }
    }

    return RichText(text: TextSpan(children: spans));
  }

  Widget _buildBottomActions() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 50,
                child: OutlinedButton(
                  onPressed: () => context.pop(),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.secondary,
                    side: const BorderSide(
                        color: AppColors.secondary, width: 1.4),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    '返回',
                    style: TextStyle(
                        fontWeight: FontWeight.w600, letterSpacing: 1),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _retry,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    '再写一次',
                    style: TextStyle(
                        fontWeight: FontWeight.w700, letterSpacing: 1),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SemesterTag extends StatelessWidget {
  final String semester;
  const _SemesterTag({required this.semester});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.secondary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        semester,
        style: const TextStyle(
          fontSize: 12,
          color: AppColors.secondary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
