import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_colors.dart';
import '../../models/challenge/english_video.dart';
import '../../services/challenge/english_video_repository.dart';
import '../../services/challenge/quiz_storage.dart';
import '../../services/unlock_service.dart';
import '../../widgets/gradient_background.dart';

class EnglishVideoListPage extends StatefulWidget {
  const EnglishVideoListPage({super.key});

  /// 混合关卡顺序解锁：先导看完即可，正式关卡必须测验通过。
  static Set<String> calculateLockedIds(
      List<EnglishVideo> videos, Set<String> passedIds, bool isAdmin) {
    if (isAdmin) return {};
    final ordered = List<EnglishVideo>.from(videos)
      ..sort((a, b) => a.orderNo.compareTo(b.orderNo));
    final locked = <String>{};
    var chainOpen = true;
    for (var i = 0; i < ordered.length; i++) {
      if (!chainOpen) locked.add(ordered[i].videoId);
      final currentComplete = ordered[i].quizRequired
          ? passedIds.contains(ordered[i].videoId)
          : ordered[i].watched;
      chainOpen = chainOpen && currentComplete;
    }
    return locked;
  }

  @override
  State<EnglishVideoListPage> createState() => _EnglishVideoListPageState();
}

class _EnglishVideoListPageState extends State<EnglishVideoListPage> {
  List<EnglishVideo> _videos = [];
  Set<String> _locked = {};
  Set<String> _passed = {};
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await EnglishVideoRepository.I.flushWatchBackfill();
      final videos = await EnglishVideoRepository.I.fetchVideos();
      final passed = await QuizStorage.I.getPassedLessonIds();
      final admin = await UnlockService.I.isAdmin();
      videos.sort((a, b) => a.orderNo.compareTo(b.orderNo));
      if (mounted) {
        setState(() {
          _videos = videos;
          _passed = passed;
          _locked =
              EnglishVideoListPage.calculateLockedIds(videos, passed, admin);
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = '加载失败，请检查网络';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.scaffoldBg,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          title: const Text('英语语法闯关',
              style: TextStyle(fontWeight: FontWeight.w700)),
          backgroundColor: Colors.transparent,
          foregroundColor: AppColors.subjectEnglish,
          elevation: 0,
        ),
        body: GradientBackground(child: SafeArea(child: _body())),
      );

  Widget _body() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.error_outline, size: 44, color: Colors.redAccent),
        const SizedBox(height: 12),
        Text(_error!),
        const SizedBox(height: 12),
        FilledButton.icon(
            onPressed: _load,
            icon: const Icon(Icons.refresh),
            label: const Text('重试')),
      ]));
    }
    if (_videos.isEmpty) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.video_library_outlined,
              size: 48, color: AppColors.subjectEnglish),
          const SizedBox(height: 12),
          const Text('英语语法课程正在准备中'),
          const SizedBox(height: 12),
          FilledButton.icon(
              onPressed: _load,
              icon: const Icon(Icons.refresh),
              label: const Text('刷新')),
        ]),
      );
    }
    final sections = <int, List<EnglishVideo>>{};
    for (final video in _videos) {
      sections.putIfAbsent(video.sectionNo, () => []).add(video);
    }
    final keys = sections.keys.toList()..sort();
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          for (final key in keys) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 18, 4, 10),
              child: Row(children: [
                Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                        color: AppColors.subjectEnglish,
                        shape: BoxShape.circle)),
                const SizedBox(width: 8),
                Text(sections[key]!.first.section,
                    style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        color: AppColors.textDark)),
                const Spacer(),
                Text('${sections[key]!.length} 课',
                    style: const TextStyle(color: AppColors.textGrey)),
              ]),
            ),
            for (final video in sections[key]!) _card(video),
          ]
        ],
      ),
    );
  }

  Widget _card(EnglishVideo video) {
    final locked = _locked.contains(video.videoId);
    final passed = _passed.contains(video.videoId);
    final complete = video.quizRequired ? passed : video.watched;
    final status = locked
        ? '未解锁'
        : complete
            ? '已完成'
            : video.watched
                ? '待答题'
                : '可观看';
    final color = locked
        ? Colors.grey
        : complete
            ? AppColors.success
            : AppColors.subjectEnglish;
    return Semantics(
      button: !locked,
      label: '第${video.orderNo}课 ${video.title}，$status',
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        color: locked ? Colors.grey.shade50 : Colors.white,
        elevation: locked ? 0 : 2,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: color.withOpacity(.18))),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: locked
              ? null
              : () async {
                  await context
                      .push('/challenge/english/video/${video.videoId}/play');
                  if (mounted) _load();
                },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              Container(
                  width: 46,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                      color: color.withOpacity(.12),
                      borderRadius: BorderRadius.circular(14)),
                  child: locked
                      ? const Icon(Icons.lock_outline, color: Colors.grey)
                      : Text('${video.orderNo}',
                          style: TextStyle(
                              color: color, fontWeight: FontWeight.w900))),
              const SizedBox(width: 14),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(video.title,
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: locked ? Colors.grey : AppColors.textDark)),
                    const SizedBox(height: 5),
                    Text(
                        '${_duration(video.durationSec)} · ${video.quizRequired ? '看完答题' : '先导课程'}',
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.textGrey)),
                  ])),
              Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                  decoration: BoxDecoration(
                      color: color.withOpacity(.1),
                      borderRadius: BorderRadius.circular(99)),
                  child: Text(status,
                      style: TextStyle(
                          fontSize: 11,
                          color: color,
                          fontWeight: FontWeight.w700))),
            ]),
          ),
        ),
      ),
    );
  }

  String _duration(int seconds) =>
      '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
}
