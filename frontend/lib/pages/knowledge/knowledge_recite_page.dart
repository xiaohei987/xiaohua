import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_colors.dart';
import '../../services/coin_service.dart';
import '../../models/knowledge/knowledge_point.dart';
import '../../models/user.dart';
import '../../services/auth_service.dart';
import '../../services/knowledge/knowledge_progress_storage.dart';
import '../../services/knowledge/knowledge_recite_service.dart';
import '../../services/knowledge/knowledge_repository.dart';
import '../../services/speech_service.dart';
import '../../services/store_service.dart';
import '../../services/task/task_tracker.dart';
import '../../widgets/gradient_background.dart';

/// 知识点背诵页面 — 全文背诵模式（与古诗背诵一致）
class KnowledgeRecitePage extends StatefulWidget {
  final String pointId;
  final String mode;

  const KnowledgeRecitePage({super.key, required this.pointId, this.mode = 'select'});

  @override
  State<KnowledgeRecitePage> createState() => _KnowledgeRecitePageState();
}

class _KnowledgeRecitePageState extends State<KnowledgeRecitePage>
    with TickerProviderStateMixin {
  KnowledgePoint? _point;
  bool _loading = true;
  String? _error;
  User? _user;

  // 语音
  final _speechService = SpeechService.I;
  bool _speechReady = false;
  bool _isListening = false;
  bool _explicitlyStopped = false;
  String _recognizedText = '';
  Timer? _listenStateTimer;

  // 页面状态: 'recite' | 'result'
  String _pageMode = 'recite';
  bool _contentVisible = true;
  bool _submitting = false;
  int? _earnedCoins;

  // 结果数据
  double _accuracy = 0.0;
  int _matchedChars = 0;
  int _totalChars = 0;
  List<_ReciteLineResult> _lineResults = [];

  // 分步背诵：按 subItems 逐条背诵
  List<String> _subItems = [];
  int _currentIndex = 0;
  List<String> _accumulatedTexts = [];
  bool _usingHint = false;
  String? _hintText;

  // 倒计时自动隐藏
  int _displaySeconds = 60;
  int _remainingSeconds = 0;
  Timer? _countdownTimer;

  bool get _hasSubItems => _subItems.length > 1;
  bool get _isLastSubItem => _currentIndex >= _subItems.length - 1;
  bool get _isFirstSubItem => _currentIndex == 0;

  late AnimationController _pulseController;

  bool get _isAdmin => _user?.role == 'admin';

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _initSpeech();
    _loadUser();
    _loadPoint();
    _loadDisplayConfig();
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
          setState(() => _isListening = false);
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
      if (mounted) setState(() => _user = user);
    } catch (_) {}
  }

  Future<void> _loadPoint() async {
    try {
      final point = await KnowledgeRepository.I.getPointDetail(widget.pointId);
      if (mounted) {
        setState(() {
          _point = point;
          _subItems = point.subItems;
          // 如果 subItems 只有一个但内容有多行，用 lines 替代
          if (_subItems.length <= 1 && point.lines.length > 1) {
            _subItems = point.lines;
          }
          _currentIndex = 0;
          _accumulatedTexts = List.filled(_subItems.length, '');
          _pageMode = 'recite';
          _loading = false;
        });
        _startCountdown();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _loading = false;
        });
      }
    }
  }

  void _loadDisplayConfig() {
    CoinService.I.fetchThresholds().then((t) {
      if (mounted) setState(() => _displaySeconds = t['knowledge_recite_display_seconds'] ?? 60);
    }).catchError((_) {});
  }

  void _startCountdown() {
    _countdownTimer?.cancel();
    if (_displaySeconds <= 0) return;
    setState(() {
      _contentVisible = true;
      _remainingSeconds = _displaySeconds;
    });
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_remainingSeconds <= 1) {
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
    if (_hasSubItems) {
      _accumulatedTexts[_currentIndex] = _recognizedText;
    }
    final fullText = _hasSubItems
        ? _accumulatedTexts.where((t) => t.isNotEmpty).join('\n')
        : _recognizedText;

    if (fullText.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请输入或语音输入背诵内容')),
      );
      return;
    }
    if (_point == null) return;

    setState(() => _submitting = true);

    final point = _point!;
    final result = _computeLineResults(point, fullText);
    final accuracy = result.charAccuracy;
    final matched = result.charMatchCount;
    final total = result.charTotalCount;

    // 保存结果以触发解锁
    KnowledgeProgressStorage.I.saveResult(point.pointId, 'recite', accuracy);

    try {
      final serverResult = await KnowledgeReciteService.I.submitRecite(
        pointId: widget.pointId,
        mode: widget.mode,
        userSpeech: fullText.trim(),
        matchedChars: matched,
        totalChars: total,
        accuracy: accuracy,
      );

      final earned = (serverResult['earnedCoins'] as num?)?.toInt() ?? 0;

      TaskTracker.I.onPracticeComplete(
        'knowledge_recite',
        matched,
        total,
        accuracy,
      );

      if (widget.mode == 'random') {
        TaskTracker.I.onKnowledgeRandomComplete('recite', accuracy);
      }

      if (mounted) {
        setState(() {
          _accuracy = accuracy;
          _matchedChars = matched;
          _totalChars = total;
          _lineResults = result.lineResults;
          _earnedCoins = earned;
          _pageMode = 'result';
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
    } catch (e) {
      if (mounted) {
        setState(() => _submitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('提交失败: $e')),
        );
      }
    }
  }

  void _retry() {
    _countdownTimer?.cancel();
    setState(() {
      _recognizedText = '';
      _accumulatedTexts = List.filled(_subItems.length, '');
      _currentIndex = 0;
      _pageMode = 'recite';
      _accuracy = 0.0;
      _matchedChars = 0;
      _totalChars = 0;
      _lineResults = [];
      _earnedCoins = null;
      _hintText = null;
    });
    _startCountdown();
  }

  Future<void> _useHintCard() async {
    if (_usingHint || _subItems.isEmpty) return;
    setState(() => _usingHint = true);
    try {
      await StoreService.I.useItem('hint_pack');
      final line = _subItems[_currentIndex];
      final clean = line.replaceAll(RegExp(r'[，。、！？：；""''（）《》\s,.!?:;\'"()<>]'), '');
      setState(() => _hintText = clean.isNotEmpty ? '首字提示：${clean[0]}${clean.length > 1 ? clean[1] : ''}...' : '');
      _startCountdown();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('使用1张提示卡'),
          backgroundColor: AppColors.warning,
          duration: Duration(seconds: 1),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('提示卡不足，请前往小银行兑换')),
        );
      }
    } finally {
      if (mounted) setState(() => _usingHint = false);
    }
  }

  void _goToPrevious() {
    if (_currentIndex <= 0) return;
    setState(() {
      _accumulatedTexts[_currentIndex] = _recognizedText;
      _currentIndex--;
      _recognizedText = _accumulatedTexts[_currentIndex];
    });
    _startCountdown();
  }

  void _goToNext() {
    if (_currentIndex >= _subItems.length - 1) return;
    setState(() {
      _accumulatedTexts[_currentIndex] = _recognizedText;
      _currentIndex++;
      _recognizedText = _accumulatedTexts[_currentIndex];
    });
    _startCountdown();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _listenStateTimer?.cancel();
    _countdownTimer?.cancel();
    if (_isListening) {
      _speechService.stopListening();
    }
    super.dispose();
  }

  Color get _subjectColor {
    final subjectId = _point?.bookId.split('_').firstOrNull ?? '';
    return switch (subjectId) {
      'history' => AppColors.subjectHistory,
      'geography' => AppColors.subjectGeography,
      'biology' => AppColors.subjectBiology,
      'politics' => AppColors.subjectPolitics,
      _ => AppColors.primary,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          '知识点复习 — 背诵',
          style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1.5),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.secondary,
        elevation: 0,
      ),
      body: GradientBackground(
        child: SafeArea(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
                  ? _buildErrorView()
                  : _point == null
                      ? const Center(child: Text('知识点不存在'))
                      : _pageMode == 'recite'
                          ? _buildReciteView()
                          : _buildResultView(),
        ),
      ),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, color: AppColors.error, size: 48),
          const SizedBox(height: 16),
          Text('加载失败: $_error', style: const TextStyle(color: AppColors.error)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loadPoint,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('重试'),
          ),
        ],
      ),
    );
  }

  // ==================== 背诵视图 ====================
  Widget _buildReciteView() {
    final point = _point!;

    if (_hasSubItems) {
      return _buildStepReciteView(point);
    }
    return _buildFullReciteView(point);
  }

  /// 分步背诵视图（多个 subItems）
  Widget _buildStepReciteView(KnowledgePoint point) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildPointInfoCard(point),
            const SizedBox(height: 20),
            _buildSubItemProgressCard(),
            const SizedBox(height: 16),
            _buildSubItemContentCard(point),
            const SizedBox(height: 24),
            _buildSpeechCard(),
            const SizedBox(height: 24),
            _buildNavigationRow(),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  /// 全文背诵视图（单个 subItem，保留原有行为）
  Widget _buildFullReciteView(KnowledgePoint point) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildPointInfoCard(point),
            const SizedBox(height: 20),
            _buildContentCard(point),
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
                child: Row(
                  children: [
                    const Icon(Icons.lightbulb_rounded, size: 16, color: AppColors.warning),
                    const SizedBox(width: 6),
                    Text(_hintText!, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.warning)),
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

  Widget _buildPointInfoCard(KnowledgePoint point) {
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
              color: _subjectColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '第${point.lessonOrder}课 · ${point.lessonTitle}',
              style: TextStyle(
                fontSize: 13,
                color: _subjectColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            point.title,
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

  /// 全文内容卡片（含显示/隐藏切换）
  Widget _buildContentCard(KnowledgePoint point) {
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
                  color: _subjectColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Icon(Icons.menu_book, color: _subjectColor, size: 18),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  '知识点内容',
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
                        : _subjectColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _contentVisible ? Icons.timer : Icons.visibility_off,
                        size: 16,
                        color: _remainingSeconds <= 10 ? AppColors.error : _subjectColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _contentVisible ? '${_remainingSeconds}s' : '已隐藏',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: _remainingSeconds <= 10 ? AppColors.error : _subjectColor,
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
                      color: _subjectColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _contentVisible ? '隐藏' : '显示',
                      style: TextStyle(
                        fontSize: 12,
                        color: _subjectColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          AnimatedCrossFade(
            firstChild: _buildFullContent(point),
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

  Widget _buildFullContent(KnowledgePoint point) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: point.lines.asMap().entries.map((entry) {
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
                  color: _subjectColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                alignment: Alignment.center,
                child: Text(
                  '$index',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: _subjectColor,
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

  // ── 分步背诵 UI 组件 ──

  Widget _buildSubItemProgressCard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.7)),
        boxShadow: [
          BoxShadow(
            color: AppColors.secondary.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '知识点 ${_currentIndex + 1} / ${_subItems.length}',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubItemContentCard(KnowledgePoint point) {
    final currentSubItem = _subItems[_currentIndex];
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
                  color: _subjectColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Icon(Icons.menu_book, color: _subjectColor, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '第 ${_currentIndex + 1} 个知识点',
                  style: const TextStyle(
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
                        : _subjectColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _contentVisible ? Icons.timer : Icons.visibility_off,
                        size: 16,
                        color: _remainingSeconds <= 10 ? AppColors.error : _subjectColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _contentVisible ? '${_remainingSeconds}s' : '已隐藏',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: _remainingSeconds <= 10 ? AppColors.error : _subjectColor,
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
                      color: _subjectColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _contentVisible ? '隐藏' : '显示',
                      style: TextStyle(
                        fontSize: 12,
                        color: _subjectColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          AnimatedCrossFade(
            firstChild: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                currentSubItem,
                style: const TextStyle(
                  fontSize: 16,
                  height: 1.8,
                  color: AppColors.textDark,
                  letterSpacing: 0.5,
                ),
              ),
            ),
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

  Widget _buildNavigationRow() {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 50,
            child: OutlinedButton(
              onPressed: _isFirstSubItem ? null : _goToPrevious,
              style: OutlinedButton.styleFrom(
                foregroundColor: _subjectColor,
                side: BorderSide(
                  color: _isFirstSubItem ? Colors.grey.shade300 : _subjectColor,
                  width: 1.4,
                ),
                disabledForegroundColor: Colors.grey.shade400,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                '上一个',
                style: TextStyle(fontWeight: FontWeight.w600, letterSpacing: 1),
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          flex: 2,
          child: SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: _isLastSubItem
                  ? (_recognizedText.isNotEmpty && !_submitting ? _submit : null)
                  : _goToNext,
              style: ElevatedButton.styleFrom(
                backgroundColor: _subjectColor,
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.grey.shade300,
                disabledForegroundColor: Colors.grey.shade500,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: _isLastSubItem
                  ? (_submitting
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
                        ))
                  : const Text(
                      '下一个',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                      ),
                    ),
            ),
          ),
        ),
      ],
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
          backgroundColor: _subjectColor,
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
    final point = _point!;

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
                    point.title,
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
                      '逐字匹配 $_matchedChars / $_totalChars 字',
                      style: const TextStyle(
                        fontSize: 15,
                        color: AppColors.textGrey,
                      ),
                    ),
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
                  _buildLineComparison(),
                  if (_isAdmin) ...[
                    const SizedBox(height: 24),
                    _buildKeywordComparison(),
                  ],
                ],
              ),
            ),
          ),
        ),
        _buildBottomActions(),
      ],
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

  /// 逐句对比
  Widget _buildLineComparison() {
    return Container(
      width: double.infinity,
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
                '逐句对比（匹配 $_matchedChars/$_totalChars 字）',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
          const Divider(height: 20),
          for (final r in _lineResults) _buildReciteLineItem(r),
        ],
      ),
    );
  }

  Widget _buildReciteLineItem(_ReciteLineResult r) {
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

  /// 逐字对比（管理员可见）
  Widget _buildKeywordComparison() {
    final point = _point!;
    final fullText = _hasSubItems
        ? _accumulatedTexts.where((t) => t.isNotEmpty).join('\n')
        : _recognizedText;
    final userChars = fullText.replaceAll(_punctuation, '').trim().split('');
    final correctChars = point.lines.join().replaceAll(_punctuation, '').trim().split('');
    final spans = <InlineSpan>[];

    for (var i = 0; i < correctChars.length; i++) {
      if (i < userChars.length) {
        final match = userChars[i] == correctChars[i];
        spans.add(WidgetSpan(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
            margin: const EdgeInsets.only(bottom: 2),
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
            margin: const EdgeInsets.only(bottom: 2),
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
            '逐字对比',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 16),
          RichText(text: TextSpan(children: spans)),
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
                    backgroundColor: _subjectColor,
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

// ==================== 逐行对比评分 ====================

final _punctuation = RegExp('[，。、！？：；“”‘’（）《》\\s,.!?:;\'"()<>\\[\\]{}]');

String _normalize(String s) {
  return s.replaceAll(_punctuation, '').trim();
}

(int, int, double) _charCompare(String userText, String correctText) {
  final userChars = _normalize(userText).split('');
  final correctChars = _normalize(correctText).split('');
  final maxLen = userChars.length > correctChars.length
      ? userChars.length
      : correctChars.length;

  int matched = 0;
  for (var i = 0; i < maxLen; i++) {
    if (i < correctChars.length && i < userChars.length) {
      if (userChars[i] == correctChars[i]) matched++;
    }
  }
  final total = correctChars.length;
  return (matched, total, total > 0 ? matched / total : 0);
}

class _ReciteLineResult {
  final String? userLine;
  final String correctLine;
  final bool isCorrect;
  final bool isMissing;
  final bool isExtra;
  final int charMatchCount;
  final int charTotalCount;
  final double charAccuracy;

  const _ReciteLineResult({
    this.userLine,
    required this.correctLine,
    required this.isCorrect,
    this.isMissing = false,
    this.isExtra = false,
    this.charMatchCount = 0,
    this.charTotalCount = 0,
    this.charAccuracy = 0,
  });
}

class _ReciteComputeResult {
  final List<_ReciteLineResult> lineResults;
  final int charMatchCount;
  final int charTotalCount;
  final double charAccuracy;

  const _ReciteComputeResult({
    required this.lineResults,
    required this.charMatchCount,
    required this.charTotalCount,
    required this.charAccuracy,
  });
}

/// 全文背诵评分：按知识点行逐句分段对比
_ReciteComputeResult _computeLineResults(KnowledgePoint point, String recognizedText) {
  final rawLines = recognizedText
      .split('\n')
      .map((l) => l.trim())
      .where((l) => l.isNotEmpty)
      .toList();

  if (rawLines.length > 1) {
    return _lineByLineCompute(point, rawLines);
  }
  return _continuousCompute(point, recognizedText);
}

_ReciteComputeResult _lineByLineCompute(KnowledgePoint point, List<String> userLines) {
  final correctLines = point.lines;
  final maxLen = userLines.length > correctLines.length
      ? userLines.length
      : correctLines.length;

  final results = <_ReciteLineResult>[];
  var totalMatched = 0;
  var totalChars = 0;

  for (final line in correctLines) {
    totalChars += _normalize(line).length;
  }

  for (var i = 0; i < maxLen; i++) {
    if (i < correctLines.length && i < userLines.length) {
      final (m, t, acc) = _charCompare(userLines[i], correctLines[i]);
      totalMatched += m;
      results.add(_ReciteLineResult(
        userLine: userLines[i],
        correctLine: correctLines[i],
        isCorrect: acc >= 1.0,
        charMatchCount: m,
        charTotalCount: t,
        charAccuracy: acc,
      ));
    } else if (i >= correctLines.length) {
      results.add(_ReciteLineResult(
        userLine: userLines[i],
        correctLine: '',
        isCorrect: false,
        isExtra: true,
      ));
    } else {
      results.add(_ReciteLineResult(
        correctLine: correctLines[i],
        isCorrect: false,
        isMissing: true,
      ));
    }
  }

  final charAcc = totalChars > 0 ? totalMatched / totalChars : 0.0;
  return _ReciteComputeResult(
    lineResults: results,
    charMatchCount: totalMatched,
    charTotalCount: totalChars,
    charAccuracy: charAcc,
  );
}

_ReciteComputeResult _continuousCompute(KnowledgePoint point, String recognizedText) {
  final userClean = _normalize(recognizedText);
  final userChars = userClean.split('');
  final correctFull = point.lines.join();
  final correctClean = _normalize(correctFull);
  final correctChars = correctClean.split('');

  int matched = 0;
  final maxLen = userChars.length > correctChars.length
      ? userChars.length
      : correctChars.length;
  for (var i = 0; i < maxLen; i++) {
    if (i < correctChars.length && i < userChars.length) {
      if (userChars[i] == correctChars[i]) matched++;
    }
  }
  final total = correctChars.length;
  final charAcc = total > 0 ? matched / total : 0.0;

  final lineResults = <_ReciteLineResult>[];
  int userPos = 0;

  for (final line in point.lines) {
    final lineClean = _normalize(line);
    final lineLen = lineClean.length;
    final endPos = userPos + lineLen;

    final userSegment = userPos < userChars.length
        ? userChars.sublist(userPos, endPos > userChars.length ? userChars.length : endPos).join()
        : '';

    final (lineMatched, lineTotal, lineAcc) = _charCompare(userSegment, line);

    lineResults.add(_ReciteLineResult(
      userLine: userSegment.isEmpty ? null : userSegment,
      correctLine: line,
      isCorrect: lineAcc >= 1.0,
      isMissing: userPos >= userChars.length,
      charMatchCount: lineMatched,
      charTotalCount: lineTotal,
      charAccuracy: lineAcc,
    ));

    userPos = endPos;
  }

  if (userPos < userChars.length) {
    lineResults.add(_ReciteLineResult(
      userLine: userChars.sublist(userPos).join(),
      correctLine: '',
      isCorrect: false,
      isExtra: true,
    ));
  }

  return _ReciteComputeResult(
    lineResults: lineResults,
    charMatchCount: matched,
    charTotalCount: total,
    charAccuracy: charAcc,
  );
}
