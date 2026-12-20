import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import '../../models/challenge/subtitle.dart';
import '../../widgets/playback_speed_button.dart';
import '../../widgets/subtitle_overlay.dart';
import '../../widgets/video_control_button.dart';
import '../../widgets/video_pause_overlay.dart';
import '../../widgets/video_progress_overlay.dart';

/// 沉浸式全屏播放页。
/// 与播放页共享同一个 controller（controller 归播放页管理，本页不 dispose）。
/// 首次观看的禁拖动约束在全屏内同样生效（进度覆盖层复用 VideoProgressOverlay）。
/// 字幕与倍速为可选能力（由播放页传入；无字幕数据时不显示字幕控件）。
class FullscreenVideoPage extends StatefulWidget {
  final VideoPlayerController controller;

  /// 进入全屏时的观看模式（首次=false / 复习=true）
  final bool initiallyReviewMode;

  /// 播放进度到达 95% 时回调（播放页执行看完标记与弹窗；内部有防重入）
  final Future<void> Function() onWatched;

  /// 字幕数据（空/不传则不显示字幕）
  final List<SubtitleLine> subtitles;

  /// 字幕是否可见
  final bool subtitleVisible;

  /// 切换字幕可见性
  final VoidCallback? onToggleSubtitle;

  /// 当前播放倍速
  final double speed;

  /// 倍速变化回调
  final ValueChanged<double>? onSpeedChanged;

  const FullscreenVideoPage({
    super.key,
    required this.controller,
    required this.initiallyReviewMode,
    required this.onWatched,
    this.subtitles = const [],
    this.subtitleVisible = true,
    this.onToggleSubtitle,
    this.speed = 1.0,
    this.onSpeedChanged,
  });

  @override
  State<FullscreenVideoPage> createState() => _FullscreenVideoPageState();
}

class _FullscreenVideoPageState extends State<FullscreenVideoPage> {
  late bool _isReviewMode;
  bool _watchedReported = false;
  bool _wasPlaying = true;

  @override
  void initState() {
    super.initState();
    _isReviewMode = widget.initiallyReviewMode;
    // 全屏内同步"首次看完"切换（上报与弹窗由播放页的监听完成，此处只切 UI 模式）
    widget.controller.addListener(_handleProgress);
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  void _handleProgress() {
    // 播放/暂停可能由播放页改变（如出题时暂停共享 controller），需同步刷新中央播放按钮
    final isPlaying = widget.controller.value.isPlaying;
    if (isPlaying != _wasPlaying) {
      _wasPlaying = isPlaying;
      if (mounted) setState(() {});
    }
    if (_watchedReported) return;
    final duration = widget.controller.value.duration.inSeconds;
    final position = widget.controller.value.position.inSeconds;
    if (duration > 0 && position >= duration * 0.95) {
      _watchedReported = true;
      widget.onWatched();
      if (mounted) {
        setState(() => _isReviewMode = true);
      }
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_handleProgress);
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Center(
          child: AspectRatio(
            aspectRatio: controller.value.aspectRatio,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // 画面层（点按切换播放/暂停；不包住进度条，避免手势竞争）
                Positioned.fill(
                  child: GestureDetector(
                    onTap: () => setState(() {
                      if (controller.value.isPlaying) {
                        controller.pause();
                      } else {
                        controller.play();
                      }
                    }),
                    child: VideoPlayer(controller),
                  ),
                ),
                if (!controller.value.isPlaying) const VideoPauseOverlay(),
                // 字幕（可开关）
                SubtitleOverlay(
                  controller: controller,
                  subtitles: widget.subtitles,
                  visible: widget.subtitleVisible,
                ),
                // 顶部：字幕开关 / 倍速 / 退出全屏
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.black54, Colors.transparent],
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    child: Row(
                      children: [
                        if (widget.subtitles.isNotEmpty)
                          VideoControlButton(
                            icon: widget.subtitleVisible
                                ? Icons.closed_caption
                                : Icons.closed_caption_disabled,
                            tooltip: '字幕开关',
                            onPressed: widget.onToggleSubtitle,
                          ),
                        const Spacer(),
                        if (widget.onSpeedChanged != null)
                          PlaybackSpeedButton(
                            controller: controller,
                            speed: widget.speed,
                            onChanged: widget.onSpeedChanged!,
                          ),
                        VideoControlButton(
                          icon: Icons.fullscreen_exit,
                          tooltip: '退出全屏',
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),
                ),
                // 底部：进度覆盖层（首次禁拖/复习可拖）
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black54],
                      ),
                    ),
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
    );
  }
}
