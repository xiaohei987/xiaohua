import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';

import '../../config/app_colors.dart';
import '../../models/challenge/math_video.dart';
import '../../models/challenge/question.dart';
import '../../models/challenge/quiz_preset.dart';
import '../../models/challenge/subtitle.dart';
import '../../services/challenge/math_video_repository.dart';
import '../../services/unlock_service.dart';
import '../../widgets/gradient_background.dart';
import '../../widgets/playback_speed_button.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/subtitle_overlay.dart';
import '../../widgets/video_control_button.dart';
import '../../widgets/video_pause_overlay.dart';
import '../../widgets/video_progress_overlay.dart';
import '../game/close_game.dart';
import 'fullscreen_video_page.dart';

/// 数学视频播放页：模式同语文播放页，支持字幕显示与倍速切换。

class MathVideoPlayPage extends StatefulWidget {
  final String videoId;
  final String gradeId;
  const MathVideoPlayPage({super.key, required this.videoId, required this.gradeId});

  @override
  State<MathVideoPlayPage> createState() => _MathVideoPlayPageState();
}

class _MathVideoPlayPageState extends State<MathVideoPlayPage> {
  VideoPlayerController? _controller;
  MathVideo? _video;
  List<SubtitleLine> _subtitles = [];
  bool _subtitleVisible = true;
  double _speed = 1.0;
  bool _isLoading = true;
  String? _error;
  bool _firstWatched = false; // 是否已完成首次观看
  bool _isReviewMode = false; // 复习模式（可拖动）
  bool _isFullscreen = false; // 全屏路由打开中（隐藏本页 VideoPlayer 防双渲染）
  Timer? _positionTimer;
  bool _quizGenerating = false;
  bool _quizCancelled = false;
  bool _playingGame = false;
  String _quizStatusText = 'AI 正在根据视频内容出题…';
  void Function(void Function())? _setDialogState;
  // 后端已负责 AI 内容重试；这里只为偶发网络错误保留一次重试，避免同一用户
  // 在服务端仍生成时连续提交大量重复任务。
  static const int _quizMaxAttempts = 2;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      await MathVideoRepository.I.flushWatchBackfill();
      final videos = await MathVideoRepository.I.fetchVideos(widget.gradeId);
      final video = videos.where((v) => v.videoId == widget.videoId).firstOrNull;
      if (video == null) {
        if (mounted) {
          setState(() {
            _isLoading = false;
            _error = '视频不存在';
          });
        }
        return;
      }
      final subtitles = await MathVideoRepository.I.fetchSubtitles(widget.videoId);
      final passed = await MathVideoRepository.I.isPassed(widget.videoId);
      final localWatched = await MathVideoRepository.I.readLocalWatched(widget.videoId);
      final isAdmin = await UnlockService.I.isAdmin();

      final controller = VideoPlayerController.networkUrl(
        Uri.parse(MathVideoRepository.I.getVideoUrl(video)),
      );
      try {
        await controller.initialize();
      } catch (e) {
        // 初始化失败必须释放：不释放会泄漏原生播放器纹理与网络连接，点一次重试叠一个
        controller.dispose();
        rethrow;
      }
      controller.addListener(_handleProgress);
      if (!mounted) {
        controller.dispose();
        return;
      }
      // 断点续播（复习模式或首次中途退出都从上次位置继续）
      final savedPos = await MathVideoRepository.I.getPosition(widget.videoId);
      if (savedPos > 0) {
        await controller.seekTo(Duration(seconds: savedPos));
      }
      await controller.play();
      _startPositionTimer();

      if (mounted) {
        setState(() {
          _controller = controller;
          _video = video;
          _subtitles = subtitles;
          _firstWatched = video.watched || localWatched || passed || isAdmin;
          _isReviewMode = video.watched || localWatched || passed || isAdmin;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = '视频加载失败，请检查网络';
        });
      }
    }
  }

  void _startPositionTimer() {
    _positionTimer?.cancel();
    _positionTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      final pos = _controller?.value.position.inSeconds ?? 0;
      if (pos > 0) {
        MathVideoRepository.I.savePosition(widget.videoId, pos);
      }
    });
  }

  /// 播放进度监听：首次观看播到 ≥95% 判定看完（后端标记 + 弹窗询问）
  void _handleProgress() {
    if (!mounted) return;
    final duration = _controller?.value.duration.inSeconds ?? 0;
    final position = _controller?.value.position.inSeconds ?? 0;
    if (duration > 0 && position >= duration * 0.95) {
      _markWatched();
    }
  }

  Future<void> _markWatched() async {
    if (_firstWatched) return;
    setState(() {
      _firstWatched = true;
      _isReviewMode = true;
    });
    await MathVideoRepository.I.markWatched(widget.videoId);
    _positionTimer?.cancel();
    if (mounted) {
      final goQuiz = await showDialog<bool>(
        context: context,
        barrierDismissible: true,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                      colors: [AppColors.secondaryLight, AppColors.secondary]),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.emoji_events, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              const Text('已完整观看！', style: TextStyle(fontWeight: FontWeight.w800)),
            ],
          ),
          content: const Text('现在开始答题吗？答对 70% 即可通关。',
              style: TextStyle(color: AppColors.textGrey, height: 1.5)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('稍后再说'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('开始答题'),
            ),
          ],
        ),
      );
      if (goQuiz == true && mounted) {
        await _startQuiz();
      }
    }
  }

  /// 进入沉浸式全屏（与全屏页共享 controller；全屏期间的看完判定/弹窗照常由本页监听触发）
  Future<void> _enterFullscreen() async {
    final controller = _controller;
    if (controller == null || _isFullscreen) return;
    setState(() => _isFullscreen = true);
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FullscreenVideoPage(
          controller: controller,
          initiallyReviewMode: _isReviewMode,
          onWatched: _markWatched,
          subtitles: _subtitles,
          subtitleVisible: _subtitleVisible,
          onToggleSubtitle: () => setState(() => _subtitleVisible = !_subtitleVisible),
          speed: _speed,
          onSpeedChanged: (v) => setState(() => _speed = v),
        ),
      ),
    );
    if (mounted) {
      setState(() => _isFullscreen = false);
    }
  }

  Future<void> _startQuiz() async {
    if (!mounted || _quizGenerating) return;
    _quizGenerating = true;
    _quizCancelled = false;
    _quizStatusText = 'AI 正在根据视频内容出题…';
    _setDialogState = null;
    // 出题等待期间暂停视频并停止进度保存（controller 与全屏页共享，全屏内触发同样生效）
    _positionTimer?.cancel();
    await _controller?.pause();
    if (!mounted) return;
    setState(() {});
    // 出题 loading（可取消；文案随重试进度更新）
    // 弹窗无论因何关闭（取消/去游戏/系统返回键）都重置状态：
    // 否则关闭后重试会调用已 dispose 的 setDialogState 抛异常，
    // _quizGenerating 卡死导致「开始答题」按钮永久失效
    var dialogOpen = true;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          _setDialogState = setDialogState;
          return AlertDialog(
            content: Row(
              children: [
                const CircularProgressIndicator(color: AppColors.primary),
                const SizedBox(width: 20),
                Expanded(child: Text(_quizStatusText)),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  _quizCancelled = true;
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
      _setDialogState = null;
    });

    // 自动重试直到出题成功（间隔 3 秒；可取消；设上限防止无限消耗）
    List<Question>? questions;
    for (int attempt = 1; attempt <= _quizMaxAttempts; attempt++) {
      if (!mounted || _quizCancelled) break;
      try {
        questions = await MathVideoRepository.I.generateQuiz(widget.videoId);
        break;
      } catch (e) {
        debugPrint('Quiz generation failed (attempt $attempt/$_quizMaxAttempts): $e');
        if (attempt >= _quizMaxAttempts) break;
        _quizStatusText = 'AI 出题失败，正在重试…（第 $attempt 次）';
        _setDialogState?.call(() {});
        await Future.delayed(const Duration(seconds: 3));
      }
    }

    if (!mounted) return;
    // 用户已取消（弹窗关闭）时丢弃生成结果，避免误关播放页
    if (questions != null && !_quizCancelled) {
      if (_playingGame) {
        // 用户在玩小游戏：关闭小游戏（含横屏恢复）后直接进入答题
        _playingGame = false;
        await closeGameRoutes();
      } else if (dialogOpen) {
        Navigator.of(context, rootNavigator: true).pop(); // 关闭 loading
      }
      if (!mounted) return;
      final title = _video?.title ?? '数学闯关';
      context.push(
        '/challenge/lesson/${widget.videoId}/quiz',
        extra: QuizPreset(title: title, questions: questions),
      );
    } else if (!_quizCancelled) {
      if (_playingGame) {
        _playingGame = false;
        await closeGameRoutes();
      } else if (dialogOpen) {
        Navigator.of(context, rootNavigator: true).pop();
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('AI 出题多次失败，请稍后再试')),
      );
    }
    // 用户取消：对话框已由取消按钮关闭，无需处理
    _quizGenerating = false;
  }

  @override
  void dispose() {
    _positionTimer?.cancel();
    final pos = _controller?.value.position.inSeconds ?? 0;
    if (pos > 0) {
      MathVideoRepository.I.savePosition(widget.videoId, pos);
    }
    _controller?.removeListener(_handleProgress);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: const Color(0xFFFAF7F1),
        appBar: AppBar(
            backgroundColor: Colors.transparent,
            foregroundColor: AppColors.primary,
            elevation: 0),
        body: const Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }
    if (_error != null) {
      return Scaffold(
        backgroundColor: const Color(0xFFFAF7F1),
        appBar: AppBar(
          title: const Text('视频', style: TextStyle(fontWeight: FontWeight.w700)),
          backgroundColor: Colors.transparent,
          foregroundColor: AppColors.primary,
          elevation: 0,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 40, color: Colors.red.shade300),
              const SizedBox(height: 16),
              Text(_error!, style: TextStyle(fontSize: 16, color: Colors.grey.shade600)),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _load,
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('重试'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final controller = _controller!;
    final video = _video!;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F1),
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(video.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
        backgroundColor: Colors.white.withOpacity(0.85),
        foregroundColor: AppColors.primary,
        elevation: 0.5,
      ),
      body: GradientBackground(
        child: SafeArea(
          child: Column(
            children: [
              // 视频区域（点按切换播放/暂停的手势只覆盖画面层，
              // 不包住进度条与全屏按钮，避免父级 onTap 与 Slider 拖动竞争）
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Center(
                  child: AspectRatio(
                    aspectRatio: controller.value.aspectRatio,
                    child: Container(
                      // 圆角黏土外框：柔和投影让画面从暖色背景中浮起
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.18),
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Positioned.fill(
                              child: GestureDetector(
                                onTap: () => setState(() {
                                  if (controller.value.isPlaying) {
                                    controller.pause();
                                    _positionTimer?.cancel();
                                  } else {
                                    controller.play();
                                    _startPositionTimer();
                                  }
                                }),
                                // 全屏打开时不渲染本页 VideoPlayer，避免与全屏页双渲染
                                child: !_isFullscreen
                                    ? VideoPlayer(controller)
                                    : const SizedBox.shrink(),
                              ),
                            ),
                            if (!controller.value.isPlaying) const VideoPauseOverlay(),
                            // 字幕（可开关）
                            SubtitleOverlay(
                              controller: controller,
                              subtitles: _subtitles,
                              visible: _subtitleVisible,
                            ),
                            // 左上角：字幕开关（无字幕数据时隐藏）
                            if (_subtitles.isNotEmpty)
                              Positioned(
                                top: 0,
                                left: 0,
                                child: VideoControlButton(
                                  icon: _subtitleVisible
                                      ? Icons.closed_caption
                                      : Icons.closed_caption_disabled,
                                  tooltip: '字幕开关',
                                  onPressed: () =>
                                      setState(() => _subtitleVisible = !_subtitleVisible),
                                ),
                              ),
                            // 右上角：倍速 + 全屏按钮
                            Positioned(
                              top: 0,
                              right: 0,
                              child: Row(
                                children: [
                                  PlaybackSpeedButton(
                                    controller: controller,
                                    speed: _speed,
                                    onChanged: (v) => setState(() => _speed = v),
                                  ),
                                  VideoControlButton(
                                    icon: Icons.fullscreen,
                                    tooltip: '全屏播放',
                                    onPressed: _enterFullscreen,
                                  ),
                                ],
                              ),
                            ),
                            // 底部进度覆盖层（首次禁拖/复习可拖）
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: 0,
                              child: Container(
                                color: Colors.black45,
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                child: VideoProgressOverlay(
                                  controller: controller,
                                  reviewMode: _isReviewMode,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!_isReviewMode) ...[
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border:
                                Border.all(color: AppColors.primary.withOpacity(0.18), width: 1.5),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withOpacity(0.10),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                              const BoxShadow(
                                color: AppColors.innerHighlight,
                                blurRadius: 1.5,
                                offset: Offset(0, -1),
                              ),
                            ],
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 30,
                                height: 30,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(colors: [
                                    AppColors.primary.withOpacity(0.18),
                                    AppColors.primary.withOpacity(0.06),
                                  ]),
                                  borderRadius: BorderRadius.circular(9),
                                ),
                                child: const Icon(Icons.info_outline,
                                    size: 17, color: AppColors.primary),
                              ),
                              const SizedBox(width: 10),
                              const Expanded(
                                child: Text(
                                  '首次学习需完整观看，看完后解锁答题；支持倍速播放，可随时暂停，下次继续观看。',
                                  style: TextStyle(
                                      fontSize: 13, color: AppColors.textDark, height: 1.5),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      if (_isReviewMode)
                        PrimaryButton(
                          label: '开始答题',
                          icon: Icons.quiz_outlined,
                          onPressed: _startQuiz,
                        ),
                    ],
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
