import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_colors.dart';
import '../../data/poems/poem_data.dart';
import '../../models/poem.dart';
import '../../services/auth_service.dart';
import '../../services/coin_service.dart';
import '../../services/poem/poem_storage.dart';
import '../../services/progress_sync_service.dart';
import '../../services/speech_service.dart';
import '../../services/store_service.dart';
import '../../services/unlock_service.dart';
import '../../services/task/task_tracker.dart';
import '../../utils/pinyin_utils.dart';
import '../../widgets/gradient_background.dart';

/// 古诗背诵页面
class PoemRecitePage extends StatefulWidget {
  final String poemId;
  final String mode;

  const PoemRecitePage({super.key, required this.poemId, this.mode = 'select'});

  @override
  State<PoemRecitePage> createState() => _PoemRecitePageState();
}

class _PoemRecitePageState extends State<PoemRecitePage>
    with TickerProviderStateMixin {
  late final Poem _poem;

  // 语音
  final _speechService = SpeechService.I;
  bool _speechReady = false;
  bool _isListening = false;
  bool _explicitlyStopped = false;
  String _recognizedText = '';
  Timer? _listenStateTimer;

  // 页面状态: 'recite' | 'result'
  String _mode = 'recite';
  double _accuracy = 0.0;
  int _matchedChars = 0;
  bool _contentVisible = true;
  bool _submitting = false;
  int? _earnedCoins;
  bool _usingHint = false;
  String? _hintText;
  DictationResult? _reciteResult;

  // 倒计时自动隐藏
  int _displaySeconds = 60;
  int _remainingSeconds = 0;
  bool _timerActive = false;
  Timer? _countdownTimer;

  late AnimationController _pulseController;

  bool _isAdmin = false;

  @override
  void initState() {
    super.initState();
    _poem = PoemData.I.getPoemById(widget.poemId)!;
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _initSpeech();
    _loadUser();
    _loadDisplayConfig(); // _startCountdown 在配置加载后调用
    // Web 上浏览器可能自动停止识别，定期同步状态并自动续听
    _listenStateTimer = Timer.periodic(const Duration(seconds: 1), (_) async {
      if (!mounted) return;
      final serviceListening = _speechService.isListening;
      if (_isListening && !serviceListening && !_explicitlyStopped) {
        debugPrint('Speech auto-restart: unexpected stop detected');
        try {
          await _speechService.startListening((text) {
            if (mounted && text.isNotEmpty) {
              setState(() => _recognizedText = text);
            }
          });
        } catch (e) {
          debugPrint('Speech auto-restart failed: $e');
          // await 期间页面可能已销毁
          if (mounted) setState(() => _isListening = false);
        }
      }
    });
  }

  Future<void> _initSpeech() async {
    final available = await _speechService.init();
    if (mounted) setState(() => _speechReady = available);
  }

  Future<void> _loadUser() async {
    try {
      final user = await AuthService.I.profile();
      final viewAsNormal = await UnlockService.I.isViewAsNormal();
      if (mounted) {
        setState(() {
          _isAdmin = user.role == 'admin' && !viewAsNormal;
        });
      }
    } catch (_) {
      // ignore
    }
  }

  void _loadDisplayConfig() {
    CoinService.I.fetchThresholds().then((t) {
      if (mounted) {
        setState(() => _displaySeconds = t['sentence_display_seconds'] ?? 60);
        _startCountdown();
      }
    }).catchError((_) {
      if (mounted) _startCountdown();
    });
  }

  void _startCountdown() {
    if (_timerActive) return;
    _countdownTimer?.cancel();
    if (_displaySeconds <= 0) return;
    setState(() {
      _contentVisible = true;
      _remainingSeconds = _displaySeconds;
    });
    _timerActive = true;
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || !_timerActive) { _timerActive = false; return; }
      if (_remainingSeconds <= 1) {
        _timerActive = false;
        _countdownTimer?.cancel();
        setState(() {
          _remainingSeconds = 0;
          _contentVisible = false;
        });
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  Future<void> _toggleListening() async {
    if (!_speechReady) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('录音功能不可用，请检查麦克风权限')),
      );
      return;
    }

    if (_isListening) {
      _explicitlyStopped = true;
      setState(() => _isListening = false);
      final text = await _speechService.stopListening();
      if (mounted && text != null && text.isNotEmpty) {
        setState(() => _recognizedText = text);
      }
    } else {
      _explicitlyStopped = false;
      setState(() {
        _isListening = true;
        _recognizedText = '';
      });
      try {
        await _speechService.startListening((_) {});
      } catch (e) {
        if (mounted) {
          setState(() => _isListening = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('录音启动失败: $e')),
          );
        }
      }
    }
  }

  Future<void> _submit() async {
    if (_recognizedText.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请输入或语音输入背诵内容')),
      );
      return;
    }

    final result = DictationResult.reciteComputeByPinyinLCS(_poem, _recognizedText);
    final accuracy = result.charAccuracy;
    final matched = result.charMatchCount;
    final total = result.charTotalCount;

    setState(() {
      _reciteResult = result;
      _accuracy = accuracy;
      _matchedChars = matched;
      _submitting = true;
    });

    // 保存结果以触发解锁
    PoemStorage.I.saveResult(_poem.id, 'recite', accuracy);
    ProgressSyncService.I.savePoemProgress(_poem.id, 'recite', accuracy);

    // 上报任务进度
    TaskTracker.I.onPracticeComplete(
      'poem_recite',
      matched,
      total,
      accuracy,
    );

    if (widget.mode == 'random') {
      TaskTracker.I.onPoemRandom('recite', accuracy);
    }

    // 获取阈值并判定是否发放金币
    int earned = 0;
    try {
      final thresholds = await CoinService.I.fetchThresholds();
      final threshold =
          (thresholds['poem_recite_accuracy_threshold'] ?? 60) / 100.0;
      if (accuracy >= threshold) {
        earned = await CoinService.I.rewardPractice('poem_recite', accuracy);
      }
    } catch (e) {
      debugPrint('金币领取失败: $e');
    }

    if (mounted) {
      setState(() {
        _earnedCoins = earned;
        _mode = 'result';
        _submitting = false;
      });

      if (earned > 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('恭喜获得 $earned 金币！'),
            backgroundColor: AppColors.secondary,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  void _retry() {
    _countdownTimer?.cancel();
    setState(() {
      _recognizedText = '';
      _mode = 'recite';
      _accuracy = 0.0;
      _matchedChars = 0;
      _earnedCoins = null;
      _reciteResult = null;
      _hintText = null;
    });
    _startCountdown();
  }

  Future<void> _useHintCard() async {
    if (_usingHint) return;
    setState(() => _usingHint = true);
    try {
      await StoreService.I.useItem('hint_pack');
      if (!mounted) return;
      final hint = _poem.lines.map((line) {
        final clean = line.replaceAll(RegExp(r'[，。、！？：；""''（）《》s]'), '');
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
  void dispose() {
    _pulseController.dispose();
    _timerActive = false;
    _listenStateTimer?.cancel();
    _countdownTimer?.cancel();
    // 无条件请求停止：录音可能正处于启动过程中（页面 _isListening 还是 false）
    _speechService.stopListening();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          '古诗背诵',
          style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1.5),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.secondary,
        elevation: 0,
      ),
      body: GradientBackground(
        child: SafeArea(
          child: _mode == 'recite'
              ? _buildReciteView()
              : _buildResultView(),
        ),
      ),
    );
  }

  // ==================== 背诵视图 ====================
  Widget _buildReciteView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildPoemInfoCard(),
            const SizedBox(height: 20),
            _buildContentCard(),
            const SizedBox(height: 24),
            _buildSpeechCard(),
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
                        Icon(Icons.lightbulb_rounded, size: 16, color: AppColors.warning),
                        SizedBox(width: 6),
                        Text('提示', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.warning)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(_hintText!, style: const TextStyle(fontSize: 15, height: 1.8, color: AppColors.textDark)),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: OutlinedButton.icon(
                onPressed: _usingHint ? null : _useHintCard,
                icon: _usingHint
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.lightbulb_outline, size: 18),
                label: const Text('使用提示卡', style: TextStyle(fontWeight: FontWeight.w600)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.warning,
                  side: const BorderSide(color: AppColors.warning, width: 1.2),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(height: 24),
            _buildSubmitButton(),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildPoemInfoCard() {
    return Container(
      padding: const EdgeInsets.all(20),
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
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
              letterSpacing: 1,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildContentCard() {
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
                child: const Icon(Icons.menu_book, color: AppColors.primary, size: 18),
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
              // 倒计时徽章（displaySeconds=0 时显示手动切换）
              if (_displaySeconds > 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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
                        _contentVisible ? Icons.timer : Icons.visibility_off,
                        size: 16,
                        color: _remainingSeconds <= 10 ? AppColors.error : AppColors.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _contentVisible ? '${_remainingSeconds}s' : '已隐藏',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: _remainingSeconds <= 10 ? AppColors.error : AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                )
              else
                GestureDetector(
                  onTap: () => setState(() => _contentVisible = !_contentVisible),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _contentVisible ? '隐藏' : '显示',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          AnimatedCrossFade(
            firstChild: _buildPoemContent(),
            secondChild: Container(
              padding: const EdgeInsets.symmetric(vertical: 20),
              alignment: Alignment.center,
              child: Column(
                children: [
                  Icon(Icons.visibility_off, color: Colors.grey.shade400, size: 32),
                  const SizedBox(height: 8),
                  Text(
                    '内容已隐藏，请凭记忆背诵',
                    style: TextStyle(color: Colors.grey.shade500, fontSize: 14),
                  ),
                ],
              ),
            ),
            crossFadeState: _contentVisible
                ? CrossFadeState.showFirst
                : CrossFadeState.showSecond,
            duration: const Duration(milliseconds: 300),
          ),
        ],
      ),
    );
  }

  Widget _buildPoemContent() {
    return Column(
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
    );
  }

  Widget _buildSpeechCard() {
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
        crossAxisAlignment: CrossAxisAlignment.center,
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
                child: const Icon(Icons.mic, color: AppColors.primary, size: 18),
              ),
              const SizedBox(width: 10),
              const Text(
                '语音背诵',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildMicButton(),
          const SizedBox(height: 20),
          if (_recognizedText.isNotEmpty) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.scaffoldBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '识别结果：',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textGrey,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _recognizedText,
                    style: const TextStyle(
                      fontSize: 15,
                      color: AppColors.textDark,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            Text(
              _isListening ? '正在聆听，点击红色按钮停止...' : '点击麦克风按钮开始背诵',
              style: TextStyle(
                fontSize: 14,
                color: _isListening ? AppColors.primary : AppColors.textGrey,
              ),
            ),
          ],
          const SizedBox(height: 16),
          // 显示语音识别结果（只读）
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.scaffoldBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Text(
              _recognizedText.isEmpty ? '等待语音输入...' : _recognizedText,
              style: TextStyle(
                fontSize: 15,
                color: _recognizedText.isEmpty ? Colors.grey.shade400 : AppColors.textDark,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMicButton() {
    return GestureDetector(
      onTap: _toggleListening,
      child: AnimatedBuilder(
        animation: _pulseController,
        builder: (context, child) {
          final pulseScale = _isListening ? 1.0 + (_pulseController.value * 0.08) : 1.0;
          final pulseOpacity = _isListening ? 0.3 + (_pulseController.value * 0.2) : 0.0;

          return Stack(
            alignment: Alignment.center,
            children: [
              // 脉冲光环
              if (_isListening)
                Transform.scale(
                  scale: pulseScale,
                  child: Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primary.withOpacity(pulseOpacity),
                    ),
                  ),
                ),
              // 主按钮
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: _isListening
                        ? [AppColors.error, AppColors.error.withOpacity(0.8)]
                        : [AppColors.primary, AppColors.primaryDark],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: (_isListening ? AppColors.error : AppColors.primary)
                          .withOpacity(0.35),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Icon(
                  _isListening ? Icons.stop : Icons.mic,
                  color: Colors.white,
                  size: 48,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSubmitButton() {
    final enabled = _recognizedText.isNotEmpty && !_submitting;
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: enabled ? _submit : null,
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
        child: _submitting
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: Colors.white,
                ),
              )
            : const Text(
                '提交背诵',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
      ),
    );
  }

  // ==================== 结果视图 ====================
  Widget _buildResultView() {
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
                  _buildScoreCircle(),
                  const SizedBox(height: 16),
                  Text(
                    _poem.title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (_isAdmin) ...[
                    const SizedBox(height: 8),
                    Text(
                      '逐字匹配 $_matchedChars / ${_reciteResult?.charTotalCount ?? DictationResult.normalize(_poem.fullText).length} 字',
                      style: const TextStyle(
                        fontSize: 15,
                        color: AppColors.textGrey,
                      ),
                    ),
                  ],
                  if (_reciteResult != null) ...[
                    const SizedBox(height: 24),
                    _buildLineResults(),
                  ],
                  if (_earnedCoins != null && _earnedCoins! > 0) ...[
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.monetization_on_rounded,
                            size: 18, color: AppColors.warning),
                        const SizedBox(width: 4),
                        Text(
                          '+$_earnedCoins 金币',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.warning,
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 24),
                  if (_isAdmin) _buildKeywordComparison(),
                ],
              ),
            ),
          ),
        ),
        _buildBottomActions(),
      ],
    );
  }

  Widget _buildLineResults() {
    final result = _reciteResult!;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.list_alt, size: 16, color: AppColors.primary),
              const SizedBox(width: 6),
              Text(
                '逐句对比（匹配 ${result.charMatchCount}/${result.charTotalCount} 字）',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
          const Divider(height: 20),
          for (final r in result.lineResults)
            _buildReciteLineItem(r),
        ],
      ),
    );
  }

  Widget _buildReciteLineItem(LineResult r) {
    Color bgColor;
    IconData icon;
    Color iconColor;

    if (r.isCorrect) {
      bgColor = AppColors.successBg;
      icon = Icons.check_circle;
      iconColor = AppColors.secondary;
    } else if (r.isMissing) {
      bgColor = const Color(0xFFF5F0E0);
      icon = Icons.remove_circle_outline;
      iconColor = AppColors.warning;
    } else if (r.isExtra) {
      bgColor = const Color(0xFFFEF3E0);
      icon = Icons.add_circle_outline;
      iconColor = AppColors.warning;
    } else if (r.charAccuracy > 0) {
      bgColor = const Color(0xFFF5F0E0);
      icon = Icons.warning_amber_rounded;
      iconColor = AppColors.warning;
    } else {
      bgColor = AppColors.errorLight;
      icon = Icons.cancel;
      iconColor = AppColors.error;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 18, color: iconColor),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (r.isMissing) ...[
                      Text(
                        '漏背：${r.correctLine}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.warning,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ] else if (r.isExtra) ...[
                      Text(
                        '多余：${r.userLine!}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.warning,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    ] else if (r.isCorrect) ...[
                      Text(
                        r.userLine!,
                        style: const TextStyle(
                          fontSize: 15,
                          color: AppColors.success,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ] else if (r.charAccuracy > 0) ...[
                      Text(
                        '正确：${r.correctLine}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.secondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '你背：${r.userLine ?? ""}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.error,
                        ),
                      ),
                      Text(
                        '${r.charMatchCount}/${r.charTotalCount} 字正确 (${(r.charAccuracy * 100).toInt()}%)',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.warning,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ] else ...[
                      Text(
                        '正确：${r.correctLine}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.secondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      if (r.userLine != null && r.userLine!.isNotEmpty)
                        Text(
                          '你背：${r.userLine!}',
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.error,
                            decoration: TextDecoration.lineThrough,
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

  Widget _buildScoreCircle() {
    final color = _accuracy >= 0.6 ? AppColors.success : AppColors.primary;

    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.8), color],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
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
            '${(_accuracy * 100).toInt()}%',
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

  Widget _buildKeywordComparison() {
    final re = RegExp(r'[，。、！？：；""''（）《》s,.!?:;\'"()<>[]{}]');
    final userClean = _recognizedText.replaceAll(re, '').trim();
    final correctClean = _poem.fullText.replaceAll(re, '').trim();

    // 拼音对比
    final userPinyin = toPinyinList(userClean);
    final correctPinyin = toPinyinList(correctClean);
    final correctChars = correctClean.split('');

    final lineWidgets = <Widget>[];
    int correctPos = 0;

    for (final line in _poem.lines) {
      final lineClean = line.replaceAll(re, '').trim();
      final lineLen = lineClean.length;

      // 字上拼音色块
      final charCols = <Widget>[];
      for (var i = 0; i < lineLen; i++) {
        final ci = correctPos + i;
        if (ci >= correctChars.length || ci >= correctPinyin.length) break;

        final inRange = ci < userPinyin.length;
        final pyMatch = inRange && userPinyin[ci] == correctPinyin[ci];

        final Color bgColor;
        final Color borderColor;
        final Color fgColor;
        if (!inRange) {
          bgColor = AppColors.errorLight;
          borderColor = AppColors.error.withOpacity(0.3);
          fgColor = AppColors.error;
        } else if (pyMatch) {
          bgColor = AppColors.successBg;
          borderColor = AppColors.success.withOpacity(0.3);
          fgColor = AppColors.secondary;
        } else {
          bgColor = AppColors.errorLight;
          borderColor = AppColors.error.withOpacity(0.3);
          fgColor = AppColors.error;
        }

        charCols.add(Container(
          margin: const EdgeInsets.only(right: 1, bottom: 4),
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: borderColor, width: 0.5),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                correctPinyin[ci],
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: fgColor, height: 1.1),
              ),
              const SizedBox(height: 1),
              Text(
                correctChars[ci],
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: fgColor, height: 1.1),
              ),
            ],
          ),
        ));
      }

      lineWidgets.add(Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(line, style: const TextStyle(fontSize: 13, color: AppColors.textGrey, fontWeight: FontWeight.w500)),
            const SizedBox(height: 4),
            Wrap(children: charCols),
          ],
        ),
      ));

      correctPos += lineLen;
    }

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
            '拼音逐字对比',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 12),
          ...lineWidgets,
        ],
      ),
    );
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
                    side: const BorderSide(color: AppColors.secondary, width: 1.4),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    '返回',
                    style: TextStyle(fontWeight: FontWeight.w600, letterSpacing: 1),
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
                    '再背一次',
                    style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1),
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
