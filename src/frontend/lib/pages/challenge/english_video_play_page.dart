import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';

import '../../config/app_colors.dart';
import '../../models/challenge/english_video.dart';
import '../../models/challenge/quiz_preset.dart';
import '../../services/challenge/english_video_repository.dart';
import '../../services/task/task_tracker.dart';
import '../../services/unlock_service.dart';
import '../../widgets/gradient_background.dart';
import '../../widgets/playback_speed_button.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/video_control_button.dart';
import '../../widgets/video_pause_overlay.dart';
import '../../widgets/video_progress_overlay.dart';
import 'fullscreen_video_page.dart';

class EnglishVideoPlayPage extends StatefulWidget {
  final String videoId;
  const EnglishVideoPlayPage({super.key, required this.videoId});

  @override
  State<EnglishVideoPlayPage> createState() => _EnglishVideoPlayPageState();
}

class _EnglishVideoPlayPageState extends State<EnglishVideoPlayPage> {
  VideoPlayerController? _controller;
  EnglishVideo? _video;
  Timer? _positionTimer;
  bool _loading = true;
  bool _watched = false;
  bool _reviewMode = false;
  bool _fullscreen = false;
  bool _generating = false;
  double _speed = 1;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      await EnglishVideoRepository.I.flushWatchBackfill();
      final videos = await EnglishVideoRepository.I.fetchVideos();
      final video =
          videos.where((v) => v.videoId == widget.videoId).firstOrNull;
      if (video == null) throw StateError('视频不存在');
      final local =
          await EnglishVideoRepository.I.readLocalWatched(widget.videoId);
      final passed = await EnglishVideoRepository.I.isPassed(widget.videoId);
      final admin = await UnlockService.I.isAdmin();
      final controller = VideoPlayerController.networkUrl(
          Uri.parse(EnglishVideoRepository.I.getVideoUrl(video)));
      try {
        await controller.initialize();
      } catch (e) {
        // 初始化失败必须释放：不释放会泄漏原生播放器纹理与网络连接，点一次重试叠一个
        controller.dispose();
        rethrow;
      }
      controller.addListener(_handleProgress);
      final saved = await EnglishVideoRepository.I.getPosition(widget.videoId);
      if (saved > 0) await controller.seekTo(Duration(seconds: saved));
      await controller.play();
      if (!mounted) {
        controller.dispose();
        return;
      }
      setState(() {
        _video = video;
        _controller = controller;
        _watched = video.watched || local || passed || admin;
        _reviewMode = _watched;
        _loading = false;
      });
      _startTimer();
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = '视频加载失败，请检查网络';
        });
      }
    }
  }

  void _startTimer() {
    _positionTimer?.cancel();
    _positionTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      final seconds = _controller?.value.position.inSeconds ?? 0;
      if (seconds > 0) {
        EnglishVideoRepository.I.savePosition(widget.videoId, seconds);
      }
    });
  }

  void _handleProgress() {
    if (_video == null) return;
    final value = _controller?.value;
    if (!_watched &&
        value != null &&
        value.duration.inSeconds > 0 &&
        value.position.inMilliseconds >= value.duration.inMilliseconds * .95) {
      _markWatched();
    }
  }

  Future<void> _markWatched() async {
    if (_watched) return;
    if (!mounted) return;
    setState(() {
      _watched = true;
      _reviewMode = true;
    });
    await EnglishVideoRepository.I.markWatched(widget.videoId);
    final video = _video!;
    if (!video.quizRequired) {
      TaskTracker.I.onIntroVideoComplete(widget.videoId, 'english');
      if (!mounted) return;
      await showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22)),
                title: const Text('本节已完成'),
                content: const Text('先导课程无需答题，下一集已经解锁。'),
                actions: [
                  FilledButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('知道了'))
                ],
              ));
      return;
    }
    if (!mounted) return;
    final start = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22)),
              title: const Text('已完整观看！'),
              content: const Text('现在开始答题吗？答对 70% 即可通关。'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: const Text('稍后再说')),
                FilledButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    child: const Text('开始答题')),
              ],
            ));
    if (start == true) await _startQuiz();
  }

  Future<void> _startQuiz() async {
    if (_generating) return;
    setState(() => _generating = true);
    await _controller?.pause();
    if (!mounted) return;
    // barrierDismissible 挡不住系统返回键：记录弹窗是否仍在，
    // 只有弹窗还开着才 pop，否则会把播放页自己弹掉（math 页同款处理）
    var dialogOpen = true;
    showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => const AlertDialog(
              content: Row(children: [
                CircularProgressIndicator(),
                SizedBox(width: 18),
                Expanded(child: Text('AI 正在根据整集内容出题…'))
              ]),
            ),
    ).then((_) => dialogOpen = false);
    try {
      final questions =
          await EnglishVideoRepository.I.generateQuiz(widget.videoId);
      if (!mounted) return;
      if (dialogOpen) {
        Navigator.of(context, rootNavigator: true).pop();
      }
      await context.push('/challenge/lesson/${widget.videoId}/quiz',
          extra: QuizPreset(
              title: _video?.title ?? '英语语法闯关',
              questions: questions,
              subject: 'english'));
    } catch (_) {
      if (mounted) {
        if (dialogOpen) {
          Navigator.of(context, rootNavigator: true).pop();
        }
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('AI 出题失败，请稍后重试')));
      }
    } finally {
      if (mounted) setState(() => _generating = false);
    }
  }

  Future<void> _enterFullscreen() async {
    final controller = _controller;
    if (controller == null || _fullscreen) return;
    setState(() => _fullscreen = true);
    await Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => FullscreenVideoPage(
                  controller: controller,
                  initiallyReviewMode: _reviewMode,
                  onWatched: _markWatched,
                  speed: _speed,
                  onSpeedChanged: (value) => setState(() => _speed = value),
                )));
    if (mounted) setState(() => _fullscreen = false);
  }

  @override
  void dispose() {
    _positionTimer?.cancel();
    final seconds = _controller?.value.position.inSeconds ?? 0;
    if (seconds > 0) {
      EnglishVideoRepository.I.savePosition(widget.videoId, seconds);
    }
    _controller?.removeListener(_handleProgress);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_error != null) {
      return Scaffold(appBar: AppBar(), body: Center(child: Text(_error!)));
    }
    final controller = _controller!;
    final video = _video!;
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
          title: Text(video.title), foregroundColor: AppColors.subjectEnglish),
      body: GradientBackground(
          child: SafeArea(
              child: Column(children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: AspectRatio(
            aspectRatio: controller.value.aspectRatio,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Stack(alignment: Alignment.center, children: [
                Positioned.fill(
                    child: GestureDetector(
                  onTap: () => setState(() {
                    if (controller.value.isPlaying) {
                      controller.pause();
                      _positionTimer?.cancel();
                    } else {
                      controller.play();
                      _startTimer();
                    }
                  }),
                  child: _fullscreen
                      ? const SizedBox.shrink()
                      : VideoPlayer(controller),
                )),
                if (!controller.value.isPlaying) const VideoPauseOverlay(),
                Positioned(
                    top: 0,
                    right: 0,
                    child: Row(children: [
                      PlaybackSpeedButton(
                          controller: controller,
                          speed: _speed,
                          onChanged: (value) => setState(() => _speed = value)),
                      VideoControlButton(
                          icon: Icons.fullscreen,
                          tooltip: '全屏播放',
                          onPressed: _enterFullscreen),
                    ])),
                Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      color: Colors.black45,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      child: VideoProgressOverlay(
                          controller: controller, reviewMode: _reviewMode),
                    )),
              ]),
            ),
          ),
        ),
        Expanded(
            child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(children: [
                  if (!_reviewMode)
                    const Card(
                        child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('首次学习需完整观看；播放到 95% 后完成本节。支持倍速和全屏，原视频已含字幕。'),
                    )),
                  if (_reviewMode && video.quizRequired)
                    PrimaryButton(
                      label: _generating ? '正在出题…' : '开始答题',
                      icon: Icons.quiz_outlined,
                      onPressed: _generating ? null : _startQuiz,
                    ),
                  if (_reviewMode && !video.quizRequired)
                    const Card(
                        child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.check_circle, color: AppColors.success),
                            SizedBox(width: 8),
                            Text('本节已完成'),
                          ]),
                    )),
                ]))),
      ]))),
    );
  }
}
