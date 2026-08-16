import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_colors.dart';
import '../../models/challenge/chinese_video.dart';
import '../../models/challenge/question.dart';
import '../../models/challenge/quiz_preset.dart';
import '../../models/challenge/quiz_result.dart';
import '../../services/challenge/chinese_video_repository.dart';
import '../../services/challenge/quiz_storage.dart';
import '../../services/unlock_service.dart';
import '../../widgets/gradient_background.dart';
import '../game/close_game.dart';

/// 语文专项复习：复用语文闯关的 AI 出题内容（每次实时生成、用完即丢），
/// 按闯关进度解锁可复习的知识点，并按章节拆分展示。
class ChineseReviewPage extends StatefulWidget {
  const ChineseReviewPage({super.key});

  @override
  State<ChineseReviewPage> createState() => _ChineseReviewPageState();
}

class _ChineseReviewPageState extends State<ChineseReviewPage> {
  List<ChineseVideo> _videos = [];
  Set<String> _lockedIds = {};
  Set<String> _passedIds = {};
  Map<String, QuizResult> _results = {};
  bool _isAdmin = false;
  bool _reviewedToday = false;
  bool _isLoading = true;
  String? _error;

  bool _generating = false;
  bool _playingGame = false;
  static const int _quizMaxAttempts = 2;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final videos = await ChineseVideoRepository.I.fetchVideos();
      final passedIds = await QuizStorage.I.getPassedLessonIds();
      final results = await QuizStorage.I.getAllResults();
      final isAdmin = await UnlockService.I.isAdmin();

      final orderedVideos = List<ChineseVideo>.from(videos)
        ..sort((a, b) => a.orderNo.compareTo(b.orderNo));
      final locked = <String>{};
      if (!isAdmin) {
        for (int i = 1; i < orderedVideos.length; i++) {
          if (!passedIds.contains(orderedVideos[i - 1].videoId)) {
            locked.add(orderedVideos[i].videoId);
          }
        }
      }

      final today = DateTime.now();
      final reviewedToday = results.entries.any((e) =>
          e.key.startsWith('chrv-') &&
          e.value.completedAt.year == today.year &&
          e.value.completedAt.month == today.month &&
          e.value.completedAt.day == today.day);

      if (mounted) {
        setState(() {
          _videos = videos;
          _lockedIds = locked;
          _passedIds = passedIds;
          _results = results;
          _isAdmin = isAdmin;
          _reviewedToday = reviewedToday;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = '加载失败，请检查网络';
        });
      }
    }
  }

  /// 是否可复习：闯关已解锁该关，且完整观看过视频（后端出题接口要求已观看；管理员豁免）
  bool _isReviewable(ChineseVideo video) {
    if (_isAdmin) return true;
    if (_lockedIds.contains(video.videoId)) return false;
    return video.watched;
  }

  /// 今日专项：按日期在可复习知识点中轮换，同一天内稳定不变
  ChineseVideo? _pickTodaySpecial() {
    final reviewable = List<ChineseVideo>.from(_videos)
      ..sort((a, b) => a.orderNo.compareTo(b.orderNo));
    reviewable.removeWhere((v) => !_isReviewable(v));
    if (reviewable.isEmpty) return null;
    final dayIndex = DateTime.now().difference(DateTime(2026)).inDays;
    return reviewable[dayIndex % reviewable.length];
  }

  Future<void> _startReview(ChineseVideo video) async {
    if (!mounted || _generating) return;
    _generating = true;
    _playingGame = false;
    var cancelled = false;
    var statusText = 'AI 正在根据视频内容出题…';
    void Function(void Function())? setDialogState;

    // 弹窗无论因何关闭（取消/去游戏/系统返回键）都重置状态：
    // 否则关闭后重试会调用已 dispose 的 setDialogState 抛异常，
    // 完成后也会误把本页 pop 掉
    var dialogOpen = true;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, dialogSetState) {
          setDialogState = dialogSetState;
          return AlertDialog(
            content: Row(
              children: [
                const CircularProgressIndicator(color: AppColors.primary),
                const SizedBox(width: 20),
                Expanded(child: Text(statusText)),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  cancelled = true;
                  Navigator.pop(dialogContext);
                },
                child: const Text('取消'),
              ),
              TextButton.icon(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  _playingGame = true;
                  context.push('/game');
                },
                icon: const Icon(Icons.sports_esports, size: 18),
                label: const Text('去玩小游戏'),
              ),
            ],
          );
        },
      ),
    ).then((_) {
      dialogOpen = false;
      setDialogState = null;
    });

    var questions = await _generateWithRetry(
      video.videoId,
      onRetry: (attempt) {
        statusText = 'AI 出题失败，正在重试…（第 $attempt 次）';
        // 弹窗已关（取消或去玩小游戏）后 setState 会抛异常，跳过界面更新
        if (cancelled || _playingGame) return;
        setDialogState?.call(() {});
      },
      isCancelled: () => cancelled,
    );

    if (!mounted) {
      _generating = false;
      return;
    }
    // 用户点取消时弹窗已自行关闭，不能再 pop（否则会误关当前页）；
    // 系统返回键关掉弹窗（cancelled=false 但 dialogOpen=false）同样跳过
    if (!cancelled) {
      if (_playingGame) {
        // 用户在玩小游戏：关闭小游戏（含横屏恢复）后再继续
        _playingGame = false;
        await closeGameRoutes();
      } else if (dialogOpen) {
        Navigator.of(context, rootNavigator: true).pop(); // 关闭 loading
      }
      if (!mounted) {
        _generating = false;
        return;
      }
      if (questions != null) {
        await context.push(
          '/challenge/lesson/chrv-${video.videoId}/quiz',
          extra: {
            'preset': QuizPreset(
              title: '复习 · ${video.title}',
              questions: questions,
              subject: 'chinese',
            ),
            'isReview': true,
          },
        );
        if (mounted) _loadData();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('AI 出题多次失败，请稍后再试')),
        );
      }
    }
    _generating = false;
  }

  Future<List<Question>?> _generateWithRetry(
    String videoId, {
    required void Function(int attempt) onRetry,
    required bool Function() isCancelled,
  }) async {
    for (int attempt = 1; attempt <= _quizMaxAttempts; attempt++) {
      if (!mounted || isCancelled()) return null;
      try {
        return await ChineseVideoRepository.I.generateQuiz(videoId);
      } catch (e) {
        debugPrint('复习出题失败 (attempt $attempt/$_quizMaxAttempts): $e');
        // 已取消则不再更新弹窗（弹窗已销毁，setState 会抛异常）
        if (attempt >= _quizMaxAttempts || isCancelled()) return null;
        onRetry(attempt);
        await Future.delayed(const Duration(seconds: 3));
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('语文专项复习',
            style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1.5)),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.secondary,
        elevation: 0,
      ),
      body: GradientBackground(
        child: SafeArea(
          child: _buildBody(),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primary));
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 40, color: Colors.red.shade300),
            const SizedBox(height: 16),
            Text(_error!, style: TextStyle(fontSize: 16, color: Colors.grey.shade600)),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadData,
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('重试'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.secondary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      );
    }
    if (_videos.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(color: AppColors.subjectChinese.withOpacity(0.2), width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.subjectChinese.withOpacity(0.12),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                  const BoxShadow(
                    color: AppColors.innerHighlight,
                    blurRadius: 2,
                    offset: Offset(0, -1),
                  ),
                ],
              ),
              child: const Icon(Icons.menu_book_outlined,
                  size: 44, color: AppColors.subjectChinese),
            ),
            const SizedBox(height: 16),
            const Text('敬请期待',
                style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF4A4A4A))),
            const SizedBox(height: 6),
            Text('语文复习内容正在准备中',
                style: TextStyle(fontSize: 13, color: Colors.grey.shade500)),
          ],
        ),
      );
    }

    final chapters = <int, List<ChineseVideo>>{};
    for (final v in _videos) {
      chapters.putIfAbsent(v.chapterNo, () => []).add(v);
    }
    final sortedChapters = chapters.keys.toList()..sort();

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        itemCount: sortedChapters.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: _buildTodayBanner(),
            );
          }
          final chapter = sortedChapters[index - 1];
          final chapterVideos = chapters[chapter]!
            ..sort((a, b) => a.orderNo.compareTo(b.orderNo));
          final chapterName = chapterVideos.first.chapter;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 16, 4, 10),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.subjectChinese.withOpacity(0.16),
                            AppColors.subjectChinese.withOpacity(0.06),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border:
                            Border.all(color: AppColors.subjectChinese.withOpacity(0.22)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: AppColors.subjectChinese,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(chapterName.isEmpty ? '第 $chapter 章' : chapterName,
                              style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primaryDark)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                      child: Text('${chapterVideos.length} 个知识点',
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey.shade500)),
                    ),
                  ],
                ),
              ),
              ...chapterVideos.map((v) => _ReviewCard(
                    video: v,
                    locked: _lockedIds.contains(v.videoId),
                    passed: _passedIds.contains(v.videoId),
                    reviewable: _isReviewable(v),
                    result: _results[v.videoId],
                    onTap: () => _startReview(v),
                  )),
            ],
          );
        },
      ),
    );
  }

  // ── 今日专项横幅 ─────────────────────────────────────
  Widget _buildTodayBanner() {
    final special = _pickTodaySpecial();
    if (special == null) {
      return Container(
        margin: const EdgeInsets.only(top: 12),
        padding: const EdgeInsets.fromLTRB(20, 16, 16, 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: Colors.white.withOpacity(0.78),
          border: Border.all(color: Colors.white, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: AppColors.secondary.withOpacity(0.06),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.subjectChinese.withOpacity(0.12),
                borderRadius: BorderRadius.circular(13),
              ),
              alignment: Alignment.center,
              child: const Icon(Icons.lock_outline,
                  color: AppColors.subjectChinese, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('今日专项',
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textDark)),
                  const SizedBox(height: 4),
                  Text('先去学习闯关完整观看语文视频，即可解锁复习',
                      style: TextStyle(
                          fontSize: 12.5, height: 1.4, color: Colors.grey.shade500)),
                ],
              ),
            ),
            TextButton(
              onPressed: () => context.push('/challenge/subject'),
              child: const Text('去闯关'),
            ),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          colors: [
            AppColors.subjectChinese,
            AppColors.primaryDark,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: Colors.white.withOpacity(0.25), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.subjectChinese.withOpacity(0.28),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.18),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withOpacity(0.28)),
            ),
            alignment: Alignment.center,
            child: const Icon(Icons.today, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text('今日专项',
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: 0.4)),
                    if (_reviewedToday) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Text('今日已完成 ✓',
                            style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: Colors.white)),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text('练习《${special.title}》知识点',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 12.5,
                        height: 1.4,
                        color: Colors.white.withOpacity(0.92))),
              ],
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: () => _startReview(special),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(999),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.10),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Text('开始复习',
                  style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryDark)),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────
// 知识点复习卡片（三态：可复习 / 待观看 / 闯关未解锁）
// ─────────────────────────────────────────────────────

class _ReviewCard extends StatefulWidget {
  final ChineseVideo video;
  final bool locked;
  final bool passed;
  final bool reviewable;
  final QuizResult? result;
  final VoidCallback onTap;

  const _ReviewCard({
    required this.video,
    required this.locked,
    required this.passed,
    required this.reviewable,
    required this.result,
    required this.onTap,
  });

  @override
  State<_ReviewCard> createState() => _ReviewCardState();
}

class _ReviewCardState extends State<_ReviewCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final video = widget.video;
    final disabled = !widget.reviewable;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: disabled ? null : widget.onTap,
        onTapDown: disabled ? null : (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedScale(
          scale: _pressed ? 0.98 : 1.0,
          duration: const Duration(milliseconds: 120),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: disabled ? Colors.grey.shade50 : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: disabled ? Colors.grey.shade200 : AppColors.subjectChinese.withOpacity(0.18),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: disabled
                      ? Colors.grey.shade200
                      : AppColors.subjectChinese.withOpacity(0.10),
                  blurRadius: _pressed ? 6 : 16,
                  offset: Offset(0, _pressed ? 3 : 8),
                ),
                if (!disabled)
                  const BoxShadow(
                    color: AppColors.innerHighlight,
                    blurRadius: 1.5,
                    offset: Offset(0, -1),
                  ),
              ],
            ),
            child: Row(
              children: [
                // 渐变序号徽章（不可复习时为灰色）
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    gradient: disabled
                        ? LinearGradient(
                            colors: [Colors.grey.shade300, Colors.grey.shade400])
                        : const LinearGradient(
                            colors: [
                              AppColors.primaryLight,
                              AppColors.subjectChinese,
                              AppColors.primaryDark
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: disabled
                            ? Colors.grey.shade300
                            : AppColors.subjectChinese.withOpacity(0.35),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                      const BoxShadow(
                        color: AppColors.innerHighlight,
                        blurRadius: 1.5,
                        offset: Offset(0, -1),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: disabled
                      ? const Icon(Icons.lock, color: Colors.white, size: 20)
                      : Text('${video.orderNo}',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w800)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        video.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          height: 1.35,
                          color: disabled ? Colors.grey.shade400 : AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _statusText(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: disabled ? Colors.grey.shade400 : Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                _buildBadge(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _statusText() {
    if (widget.reviewable) {
      final result = widget.result;
      if (result != null) {
        final pct = (result.accuracy * 100).round();
        return widget.passed
            ? '闯关成绩 $pct% · AI 出题 10 道'
            : '闯关成绩 $pct% · 再练一练';
      }
      return 'AI 实时出题 10 道 · 用完即丢';
    }
    if (widget.locked) return '闯关通过上一关后解锁复习';
    return '完整观看闯关视频后解锁复习';
  }

  Widget _buildBadge() {
    Color color;
    IconData icon;
    String text;
    if (widget.reviewable) {
      if (widget.passed) {
        color = AppColors.success;
        icon = Icons.check_circle;
        text = '可复习';
      } else {
        color = AppColors.secondary;
        icon = Icons.refresh_rounded;
        text = '可复习';
      }
    } else if (widget.locked) {
      color = Colors.grey;
      icon = Icons.lock_outline;
      text = '未解锁';
    } else {
      color = AppColors.subjectChinese;
      icon = Icons.play_circle_outline;
      text = '待观看';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withOpacity(0.18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(text,
              style: TextStyle(
                  fontSize: 11, fontWeight: FontWeight.w700, color: color)),
        ],
      ),
    );
  }
}
