import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_colors.dart';
import '../game/close_game.dart';
import '../../services/wrong_question_service.dart';
import '../../widgets/gradient_background.dart';
import '../../widgets/primary_button.dart';

/// 错题训练首页 — 展示各学科错题统计，选择学科进入训练
class WrongQuestionHomePage extends StatefulWidget {
  const WrongQuestionHomePage({super.key});

  @override
  State<WrongQuestionHomePage> createState() => _WrongQuestionHomePageState();
}

class _WrongQuestionHomePageState extends State<WrongQuestionHomePage>
    with TickerProviderStateMixin {
  Map<String, int> _stats = {};
  bool _loading = true;

  late final AnimationController _headerController;
  late final AnimationController _gridController;
  late final AnimationController _trainingController;

  final List<_SubjectItem> _subjects = [
    const _SubjectItem(
        id: 'chinese',
        name: '语文',
        icon: Icons.menu_book_rounded,
        color: AppColors.subjectChinese),
    const _SubjectItem(
        id: 'math',
        name: '数学',
        icon: Icons.calculate_rounded,
        color: AppColors.subjectMath),
    const _SubjectItem(
        id: 'english',
        name: '英语',
        icon: Icons.translate_rounded,
        color: AppColors.subjectEnglish),
    const _SubjectItem(
        id: 'history',
        name: '历史',
        icon: Icons.history_edu_rounded,
        color: AppColors.subjectHistory),
    const _SubjectItem(
        id: 'geography',
        name: '地理',
        icon: Icons.public_rounded,
        color: AppColors.subjectGeography),
    const _SubjectItem(
        id: 'politics',
        name: '政治',
        icon: Icons.balance_rounded,
        color: AppColors.subjectPolitics),
    const _SubjectItem(
        id: 'biology',
        name: '生物',
        icon: Icons.biotech_rounded,
        color: AppColors.subjectBiology),
  ];

  @override
  void initState() {
    super.initState();
    _headerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _gridController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _trainingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _loadStats();
  }

  @override
  void dispose() {
    _headerController.dispose();
    _gridController.dispose();
    _trainingController.dispose();
    super.dispose();
  }

  Future<void> _loadStats() async {
    try {
      final stats = await WrongQuestionService.I.getStats();
      if (mounted) {
        setState(() {
          _stats = stats;
          _loading = false;
        });
        _playEntranceAnimations();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        _playEntranceAnimations();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('加载统计失败: $e')),
        );
      }
    }
  }

  void _playEntranceAnimations() {
    _headerController.forward(from: 0);
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) _gridController.forward(from: 0);
    });
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) _trainingController.forward(from: 0);
    });
  }

  int get _totalWrong => _stats.values.fold(0, (sum, c) => sum + c);
  int get _subjectWithWrong => _stats.values.where((c) => c > 0).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          '错题训练',
          style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1.5),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textDark,
        elevation: 0,
      ),
      body: GradientBackground(
        child: SafeArea(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 120),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 460),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 12),
                          _buildHeader(),
                          const SizedBox(height: 28),
                          _buildSectionTitle('选择学科', '按学科查看错题并进行针对性训练'),
                          const SizedBox(height: 16),
                          _buildSubjectGrid(),
                          const SizedBox(height: 32),
                          _buildTrainingSection(),
                        ],
                      ),
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return AnimatedBuilder(
      animation: _headerController,
      builder: (context, child) {
        final slideAnim = Tween<Offset>(
          begin: const Offset(0, 0.3),
          end: Offset.zero,
        ).animate(CurvedAnimation(
          parent: _headerController,
          curve: const Interval(0.0, 0.6, curve: Curves.easeOutCubic),
        ));
        final fadeAnim = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(
          parent: _headerController,
          curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
        ));
        return FadeTransition(
          opacity: fadeAnim,
          child: SlideTransition(
            position: slideAnim,
            child: Container(
              padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryLight],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withOpacity(0.25), width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.22),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                  const BoxShadow(
                    color: AppColors.innerHighlight,
                    blurRadius: 1,
                    offset: Offset(0, -1),
                  ),
                ],
              ),
              child: Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  // 装饰圆圈
                  Positioned(
                    right: -30,
                    top: -30,
                    child: Container(
                      width: 130,
                      height: 130,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.08),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 40,
                    bottom: -40,
                    child: Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.06),
                      ),
                    ),
                  ),
                  Positioned(
                    left: -20,
                    bottom: 20,
                    child: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.04),
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.18),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.white.withOpacity(0.25), width: 1),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.psychology_alt_rounded, size: 13, color: Colors.white),
                                SizedBox(width: 4),
                                Text(
                                  '智能训练',
                                  style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '$_totalWrong',
                            style: const TextStyle(
                              fontSize: 40,
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -1,
                              height: 1.0,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Padding(
                            padding: EdgeInsets.only(bottom: 4),
                            child: Text(
                              '道错题',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _totalWrong > 0
                            ? '分布在 $_subjectWithWrong 个学科，定期复习巩固薄弱知识点'
                            : '继续保持，你还没有错题记录',
                        style: TextStyle(
                            fontSize: 13, color: Colors.white.withOpacity(0.88), height: 1.5),
                      ),
                      if (_totalWrong > 0) ...[
                        const SizedBox(height: 16),
                        _buildMiniStatsBar(),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildMiniStatsBar() {
    final maxCount = _stats.values.fold(0, (a, b) => a > b ? a : b);
    if (maxCount == 0) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '错题分布',
          style: TextStyle(
            fontSize: 11,
            color: Colors.white.withOpacity(0.7),
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        ..._stats.entries.where((e) => e.value > 0).take(3).map((entry) {
          final subject = _subjects.firstWhere((s) => s.id == entry.key);
          final ratio = entry.value / maxCount;
          return Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                SizedBox(
                  width: 36,
                  child: Text(
                    subject.name,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.white.withOpacity(0.9),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: ratio,
                      backgroundColor: Colors.white.withOpacity(0.12),
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                      minHeight: 5,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${entry.value}',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white.withOpacity(0.9),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildSectionTitle(String title, String subtitle) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.primary, AppColors.primaryDark],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textDark),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(fontSize: 12, color: AppColors.textGrey.withOpacity(0.85)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSubjectGrid() {
    return AnimatedBuilder(
      animation: _gridController,
      builder: (context, child) {
        return GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.35,
          children: _subjects.asMap().entries.map((entry) {
            final index = entry.key;
            final s = entry.value;
            final delay = index * 0.08;
            final itemAnim = CurvedAnimation(
              parent: _gridController,
              curve: Interval(delay, (delay + 0.5).clamp(0.0, 1.0), curve: Curves.easeOutCubic),
            );
            final slideAnim =
                Tween<Offset>(begin: const Offset(0, 0.4), end: Offset.zero).animate(itemAnim);
            final fadeAnim = Tween<double>(begin: 0, end: 1).animate(itemAnim);
            return FadeTransition(
              opacity: fadeAnim,
              child: SlideTransition(
                position: slideAnim,
                child: _SubjectCard(
                  item: s,
                  count: _stats[s.id] ?? 0,
                  onTap: () => context.push('/wrong-questions/list/${s.id}'),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  String? _selectedTrainingSubject;
  bool _startingTraining = false;
  bool _dialogOpen = false;
  bool _playingGame = false;

  /// 开始错题训练：AI 生成训练题需要等待，期间弹出等待框，
  /// 用户可去玩小游戏，生成完成后回到本页并进入训练。
  Future<void> _startTraining() async {
    // session 与后续路由必须使用同一时刻选定的学科：生成耗时较长，
    // 期间用户可能切换学科 chip，不能在 await 之后再读取可变字段。
    final subject = _selectedTrainingSubject!;
    setState(() => _startingTraining = true);
    _playingGame = false;
    _dialogOpen = true;
    // 弹窗无论因何关闭（按钮、代码 pop、系统返回键）都同步标志，
    // 避免 _closeWaitingUi 误把本页 pop 掉。
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.black87,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              const Text(
                'AI正在根据错题生成针对性训练题...',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'AI出题需要一点时间，请稍候',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 16),
              TextButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  _playingGame = true;
                  context.push('/game');
                },
                icon: const Icon(Icons.sports_esports, size: 18),
                label: const Text('等得无聊？去玩小游戏 🎮'),
              ),
            ],
          ),
        ),
      ),
    ).then((_) => _dialogOpen = false);

    try {
      final result = await WrongQuestionService.I.startTraining(subject);
      final sessionId = result['sessionId'] as String;
      if (mounted) {
        await _closeWaitingUi();
        if (mounted) {
          context.push(
              '/wrong-questions/training/$sessionId?subject=$subject');
        }
      }
    } catch (e) {
      if (mounted) {
        await _closeWaitingUi();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('开始训练失败: $e')),
          );
        }
      }
    } finally {
      if (mounted) setState(() => _startingTraining = false);
    }
  }

  /// 生成完成后收尾：关闭 loading 弹窗；若用户在玩小游戏，
  /// 先把小游戏相关路由全部弹出（等横屏恢复），再回到本页。
  Future<void> _closeWaitingUi() async {
    if (_playingGame) {
      _playingGame = false;
      await closeGameRoutes();
    } else if (_dialogOpen) {
      _dialogOpen = false;
      Navigator.pop(context); // 关闭loading
    }
  }

  Widget _buildTrainingSection() {
    return AnimatedBuilder(
      animation: _trainingController,
      builder: (context, child) {
        final slideAnim = Tween<Offset>(
          begin: const Offset(0, 0.3),
          end: Offset.zero,
        ).animate(CurvedAnimation(
          parent: _trainingController,
          curve: const Interval(0.0, 0.7, curve: Curves.easeOutCubic),
        ));
        final fadeAnim = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(
          parent: _trainingController,
          curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
        ));
        return FadeTransition(
          opacity: fadeAnim,
          child: SlideTransition(
            position: slideAnim,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.92),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.primary.withOpacity(0.15),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.12),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.04),
                    blurRadius: 4,
                    offset: const Offset(0, 14),
                  ),
                  const BoxShadow(
                    color: AppColors.innerHighlight,
                    blurRadius: 1,
                    offset: Offset(0, -1),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.primary, AppColors.primaryLight],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.25),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: const Icon(Icons.auto_fix_high_rounded,
                            color: Colors.white, size: 22),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'AI 错题训练',
                              style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textDark),
                            ),
                            SizedBox(height: 2),
                            Text(
                              '选择学科，AI 将根据错题生成针对性训练题',
                              style: TextStyle(fontSize: 12, color: AppColors.textGrey),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: _subjects.map((s) {
                      final count = _stats[s.id] ?? 0;
                      final isSelected = _selectedTrainingSubject == s.id;
                      final hasWrong = count > 0;
                      return _TrainingSubjectChip(
                        subject: s,
                        count: count,
                        isSelected: isSelected,
                        hasWrong: hasWrong,
                        onTap: hasWrong
                            ? () {
                                setState(() {
                                  _selectedTrainingSubject =
                                      isSelected ? null : s.id;
                                });
                              }
                            : null,
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  PrimaryButton(
                    label: '开始错题训练',
                    icon: Icons.rocket_launch_rounded,
                    loading: _startingTraining,
                    onPressed: _selectedTrainingSubject != null &&
                            !_startingTraining
                        ? _startTraining
                        : null,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SubjectItem {
  final String id;
  final String name;
  final IconData icon;
  final Color color;
  const _SubjectItem(
      {required this.id, required this.name, required this.icon, required this.color});
}

class _SubjectCard extends StatefulWidget {
  final _SubjectItem item;
  final int count;
  final VoidCallback onTap;
  const _SubjectCard({required this.item, required this.count, required this.onTap});

  @override
  State<_SubjectCard> createState() => _SubjectCardState();
}

class _SubjectCardState extends State<_SubjectCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final s = widget.item;
    final hasWrong = widget.count > 0;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOutBack,
        scale: _pressed ? 0.96 : 1.0,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.92),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: s.color.withOpacity(0.15),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: s.color.withOpacity(_pressed ? 0.08 : 0.15),
                blurRadius: _pressed ? 8 : 18,
                spreadRadius: -2,
                offset: Offset(0, _pressed ? 3 : 10),
              ),
              BoxShadow(
                color: AppColors.shadowOuter.withOpacity(_pressed ? 0.3 : 0.5),
                blurRadius: _pressed ? 4 : 8,
                offset: const Offset(0, 2),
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
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          s.color.withOpacity(0.15),
                          s.color.withOpacity(0.05),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: s.color.withOpacity(0.12),
                        width: 1,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Icon(s.icon, color: s.color, size: 22),
                  ),
                  const Spacer(),
                  if (hasWrong)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.error.withOpacity(0.08),
                            AppColors.error.withOpacity(0.04),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.error.withOpacity(0.15),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.error_outline, size: 12, color: AppColors.error),
                          const SizedBox(width: 4),
                          Text(
                            '${widget.count}道',
                            style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.error,
                                fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check_circle_outline,
                              size: 12, color: Colors.grey.shade400),
                          const SizedBox(width: 4),
                          Text(
                            '暂无',
                            style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade400,
                                fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const Spacer(),
              Text(
                s.name,
                style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                    letterSpacing: 0.3),
              ),
              const SizedBox(height: 4),
              Text(
                hasWrong ? '点击开始错题训练' : '继续保持好状态',
                style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textGrey.withOpacity(0.8),
                    height: 1.4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrainingSubjectChip extends StatefulWidget {
  final _SubjectItem subject;
  final int count;
  final bool isSelected;
  final bool hasWrong;
  final VoidCallback? onTap;

  const _TrainingSubjectChip({
    required this.subject,
    required this.count,
    required this.isSelected,
    required this.hasWrong,
    this.onTap,
  });

  @override
  State<_TrainingSubjectChip> createState() => _TrainingSubjectChipState();
}

class _TrainingSubjectChipState extends State<_TrainingSubjectChip>
    with SingleTickerProviderStateMixin {
  late AnimationController _pressController;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.subject;
    final isSelected = widget.isSelected;
    final hasWrong = widget.hasWrong;

    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) {
        if (hasWrong) _pressController.forward();
      },
      onTapUp: (_) {
        if (hasWrong) _pressController.reverse();
      },
      onTapCancel: () {
        if (hasWrong) _pressController.reverse();
      },
      child: AnimatedBuilder(
        animation: _pressController,
        builder: (context, child) {
          final scale = 1.0 - (_pressController.value * 0.05);
          return Transform.scale(
            scale: scale,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isSelected
                    ? s.color.withOpacity(0.1)
                    : hasWrong
                        ? Colors.grey.shade50
                        : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected
                      ? s.color.withOpacity(0.5)
                      : hasWrong
                          ? Colors.grey.shade200
                          : Colors.grey.shade200,
                  width: isSelected ? 2 : 1,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: s.color.withOpacity(0.15),
                          blurRadius: 10,
                          spreadRadius: -2,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: isSelected ? s.color : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      hasWrong ? s.icon : Icons.lock_outline,
                      size: 14,
                      color: isSelected ? Colors.white : Colors.grey.shade400,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    s.name,
                    style: TextStyle(
                      color: hasWrong
                          ? (isSelected ? s.color : AppColors.textDark)
                          : AppColors.textGrey,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  if (widget.count > 0) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? s.color.withOpacity(0.15)
                            : AppColors.error.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${widget.count}',
                        style: TextStyle(
                          fontSize: 11,
                          color: isSelected ? s.color : AppColors.error,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                  if (isSelected) ...[
                    const SizedBox(width: 6),
                    Icon(Icons.check_rounded, size: 16, color: s.color),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

