import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_colors.dart';
import '../../data/repositories/lesson_repository.dart';
import '../../models/challenge/math_video.dart';
import '../../services/challenge/math_video_repository.dart';
import '../../services/challenge/quiz_storage.dart';
import '../../services/unlock_service.dart';
import '../../widgets/gradient_background.dart';

class MathVideoListPage extends StatefulWidget {
  final String gradeId;
  const MathVideoListPage({super.key, required this.gradeId});

  @override
  State<MathVideoListPage> createState() => _MathVideoListPageState();
}

class _MathVideoListPageState extends State<MathVideoListPage> {
  List<MathVideo> _videos = [];
  Set<String> _lockedIds = {};
  Set<String> _passedIds = {};
  bool _isLoading = true;
  String? _error;

  String _gradeName(String gradeId) {
    for (final g in LessonRepository.I.getGrades()) {
      if (g.id == gradeId) return g.name;
    }
    return '数学';
  }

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
      await MathVideoRepository.I.flushWatchBackfill();
      final videos = await MathVideoRepository.I.fetchVideos(widget.gradeId);
      final passedIds = await QuizStorage.I.getPassedLessonIds();
      final isAdmin = await UnlockService.I.isAdmin();

      final orderedVideos = List<MathVideo>.from(videos)
        ..sort((a, b) => a.orderNo.compareTo(b.orderNo));
      final locked = <String>{};
      if (!isAdmin) {
        for (int i = 1; i < orderedVideos.length; i++) {
          if (!passedIds.contains(orderedVideos[i - 1].videoId)) {
            locked.add(orderedVideos[i].videoId);
          }
        }
      }
      if (mounted) {
        setState(() {
          _videos = videos;
          _lockedIds = locked;
          _passedIds = passedIds;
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

  /// 加载骨架屏：与正式卡片同构的占位，避免加载完成时的内容跳变
  Widget _buildSkeleton() {
    Widget line(double width, double height, {Color? color}) => Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: color ?? Colors.grey.shade200,
            borderRadius: BorderRadius.circular(height / 2),
          ),
        );

    final card = Container(
      height: 78,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.75),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white, width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                line(double.infinity, 14),
                const SizedBox(height: 8),
                line(150, 12, color: Colors.grey.shade100),
              ],
            ),
          ),
        ],
      ),
    );

    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        for (int group = 0; group < 2; group++) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 16, 4, 10),
            child: line(110, 26, color: Colors.grey.shade100),
          ),
          card,
          card,
          card,
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text('${_gradeName(widget.gradeId)}数学视频闯关',
            style: const TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1.5)),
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
      return _buildSkeleton();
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
      // 八/九年级或未导入数据时的空态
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
                border: Border.all(color: AppColors.primary.withOpacity(0.2), width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.12),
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
              child: const Icon(Icons.video_library_outlined, size: 44, color: AppColors.primary),
            ),
            const SizedBox(height: 16),
            const Text('敬请期待',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF4A4A4A))),
            const SizedBox(height: 6),
            Text('数学视频课程正在准备中',
                style: TextStyle(fontSize: 13, color: Colors.grey.shade500)),
          ],
        ),
      );
    }

    final chapters = <int, List<MathVideo>>{};
    for (final v in _videos) {
      chapters.putIfAbsent(v.chapterNo, () => []).add(v);
    }
    final sortedChapters = chapters.keys.toList()..sort();

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        itemCount: sortedChapters.length,
        itemBuilder: (context, chapterIndex) {
          final chapter = sortedChapters[chapterIndex];
          final chapterVideos = chapters[chapter]!..sort((a, b) => a.orderNo.compareTo(b.orderNo));
          return _ChapterGroup(
            chapterNo: chapter,
            videos: chapterVideos,
            lockedIds: _lockedIds,
            passedIds: _passedIds,
            onVideoTap: (video) async {
              await context.push(
                  '/challenge/math/video/${video.videoId}/play?grade=${widget.gradeId}');
              if (mounted) _loadData();
            },
          );
        },
      ),
    );
  }
}

class _ChapterGroup extends StatelessWidget {
  final int chapterNo;
  final List<MathVideo> videos;
  final Set<String> lockedIds;
  final Set<String> passedIds;
  final void Function(MathVideo) onVideoTap;

  const _ChapterGroup({
    required this.chapterNo,
    required this.videos,
    required this.lockedIds,
    required this.passedIds,
    required this.onVideoTap,
  });

  @override
  Widget build(BuildContext context) {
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
                      AppColors.primary.withOpacity(0.16),
                      AppColors.primary.withOpacity(0.06),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primary.withOpacity(0.22)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text('第 $chapterNo 章',
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.primaryDark)),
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
                child: Text('${videos.length} 个视频',
                    style: TextStyle(
                        fontSize: 11, fontWeight: FontWeight.w600, color: Colors.grey.shade500)),
              ),
            ],
          ),
        ),
        ...videos.map((v) => _VideoCard(
              video: v,
              locked: lockedIds.contains(v.videoId),
              passed: passedIds.contains(v.videoId),
              onTap: () => onVideoTap(v),
            )),
      ],
    );
  }
}

class _VideoCard extends StatefulWidget {
  final MathVideo video;
  final bool locked;
  final bool passed;
  final VoidCallback onTap;

  const _VideoCard({required this.video, required this.locked, required this.passed, required this.onTap});

  @override
  State<_VideoCard> createState() => _VideoCardState();
}

class _VideoCardState extends State<_VideoCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final video = widget.video;
    final locked = widget.locked;
    final statusColor = locked
        ? Colors.grey
        : widget.passed
            ? AppColors.success
            : video.watched
                ? AppColors.secondary
                : AppColors.primary;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: locked ? null : widget.onTap,
        onTapDown: locked ? null : (_) => setState(() => _pressed = true),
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
              color: locked ? Colors.grey.shade50 : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: locked ? Colors.grey.shade200 : statusColor.withOpacity(0.18),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: locked ? Colors.grey.shade200 : statusColor.withOpacity(0.10),
                  blurRadius: _pressed ? 6 : 16,
                  offset: Offset(0, _pressed ? 3 : 8),
                ),
                if (!locked)
                  const BoxShadow(
                    color: AppColors.innerHighlight,
                    blurRadius: 1.5,
                    offset: Offset(0, -1),
                  ),
              ],
            ),
            child: Row(
              children: [
                // 渐变序号徽章（锁定时为灰色锁）
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    gradient: locked
                        ? LinearGradient(colors: [Colors.grey.shade300, Colors.grey.shade400])
                        : const LinearGradient(
                            colors: [AppColors.primaryLight, AppColors.primary, AppColors.primaryDark],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: locked ? Colors.grey.shade300 : AppColors.primary.withOpacity(0.35),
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
                  child: locked
                      ? const Icon(Icons.lock, color: Colors.white, size: 20)
                      : Text('${video.orderNo}',
                          style: const TextStyle(
                              color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    video.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      height: 1.35,
                      color: locked ? Colors.grey.shade400 : AppColors.textDark,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                _StatusBadge(video: video, locked: locked, passed: widget.passed),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final MathVideo video;
  final bool locked;
  final bool passed;
  const _StatusBadge({required this.video, required this.locked, required this.passed});

  @override
  Widget build(BuildContext context) {
    if (locked) {
      return const _Badge(icon: Icons.lock_outline, text: '未解锁', color: Colors.grey);
    }
    if (passed) {
      return const _Badge(icon: Icons.check_circle, text: '已通过', color: AppColors.success);
    }
    if (video.watched) {
      return const _Badge(icon: Icons.edit_note, text: '待答题', color: AppColors.secondary);
    }
    return const _Badge(icon: Icons.play_circle_outline, text: '可观看', color: AppColors.primary);
  }
}

class _Badge extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  const _Badge({required this.icon, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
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
          Text(text, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color)),
        ],
      ),
    );
  }
}
