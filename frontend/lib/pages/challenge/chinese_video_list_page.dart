import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_colors.dart';
import '../../models/challenge/chinese_video.dart';
import '../../services/challenge/chinese_video_repository.dart';
import '../../services/challenge/quiz_storage.dart';
import '../../services/unlock_service.dart';
import '../../widgets/gradient_background.dart';

/// 语文视频闯关列表：按章节分组、顺序解锁（模式同数学视频列表）
class ChineseVideoListPage extends StatefulWidget {
  const ChineseVideoListPage({super.key});

  @override
  State<ChineseVideoListPage> createState() => _ChineseVideoListPageState();
}

class _ChineseVideoListPageState extends State<ChineseVideoListPage> {
  List<ChineseVideo> _videos = [];
  Set<String> _lockedIds = {};
  Set<String> _passedIds = {};
  bool _isLoading = true;
  String? _error;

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
      await ChineseVideoRepository.I.flushWatchBackfill();
      final videos = await ChineseVideoRepository.I.fetchVideos();
      final passedIds = await QuizStorage.I.getPassedLessonIds();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('语文视频闯关',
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
      return const Center(child: CircularProgressIndicator(color: AppColors.secondary));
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
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.06),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.video_library_outlined, size: 40, color: AppColors.primary),
            ),
            const SizedBox(height: 16),
            const Text('敬请期待',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF4A4A4A))),
            const SizedBox(height: 6),
            Text('语文视频课程正在准备中',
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
        itemCount: sortedChapters.length,
        itemBuilder: (context, chapterIndex) {
          final chapter = sortedChapters[chapterIndex];
          final chapterVideos = chapters[chapter]!..sort((a, b) => a.orderNo.compareTo(b.orderNo));
          final chapterName = chapterVideos.first.chapter;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(chapterName.isEmpty ? '第 $chapter 章' : chapterName,
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primary)),
                    ),
                    const SizedBox(width: 8),
                    Text('${chapterVideos.length} 个视频',
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
                  ],
                ),
              ),
              ...chapterVideos.map((v) => _VideoCard(
                    video: v,
                    locked: _lockedIds.contains(v.videoId),
                    passed: _passedIds.contains(v.videoId),
                    onTap: () async {
                      await context.push('/challenge/chinese/video/${v.videoId}/play');
                      if (mounted) _loadData();
                    },
                  )),
            ],
          );
        },
      ),
    );
  }
}

class _VideoCard extends StatelessWidget {
  final ChineseVideo video;
  final bool locked;
  final bool passed;
  final VoidCallback onTap;

  const _VideoCard({required this.video, required this.locked, required this.passed, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GestureDetector(
        onTap: locked ? null : onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: locked ? Colors.grey.shade100 : Colors.white.withOpacity(0.92),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.primary.withOpacity(0.12)),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  gradient: locked
                      ? LinearGradient(colors: [Colors.grey.shade300, Colors.grey.shade400])
                      : const LinearGradient(colors: [AppColors.primary, AppColors.secondary]),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: locked
                    ? const Icon(Icons.lock, color: Colors.white, size: 18)
                    : Text('${video.orderNo}',
                        style: const TextStyle(
                            color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  video.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: locked ? Colors.grey.shade400 : AppColors.textDark,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _buildBadge(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBadge() {
    Color color;
    IconData icon;
    String text;
    if (locked) {
      color = Colors.grey;
      icon = Icons.lock_outline;
      text = '未解锁';
    } else if (passed) {
      color = AppColors.success;
      icon = Icons.check_circle;
      text = '已通过';
    } else if (video.watched) {
      color = AppColors.secondary;
      icon = Icons.edit_note;
      text = '待答题';
    } else {
      color = AppColors.primary;
      icon = Icons.play_circle_outline;
      text = '可观看';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 3),
          Text(text, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
        ],
      ),
    );
  }
}
