import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_colors.dart';
import '../../main.dart' show appRouter;
import '../../services/exam/exam_repository.dart';
import '../game/close_game.dart';
import '../../widgets/gradient_background.dart';

/// 数学章节选择页：按年级学期显示可用章节，选择后生成章节练习试卷
class MathChapterSelectPage extends StatefulWidget {
  final String gradeId;
  final String semester;

  const MathChapterSelectPage({
    super.key,
    required this.gradeId,
    required this.semester,
  });

  @override
  State<MathChapterSelectPage> createState() => _MathChapterSelectPageState();
}

class _MathChapterSelectPageState extends State<MathChapterSelectPage> {
  bool _generating = false;
  bool _dialogOpen = false;
  bool _playingGame = false;

  final List<Map<String, dynamic>> _chapters7A = [
    {
      'id': 'math_rational',
      'name': '有理数',
      'mode': 'AI出题',
      'icon': Icons.calculate,
      'color': const Color(0xFF3D5C40),
    },
    {
      'id': 'math_polynomial',
      'name': '整式的加减',
      'mode': 'AI出题',
      'icon': Icons.functions,
      'color': const Color(0xFF2E7D6F),
    },
    {
      'id': 'math_equation',
      'name': '一元一次方程',
      'mode': 'AI出题',
      'icon': Icons.balance,
      'color': const Color(0xFF5B8FF9),
    },
    {
      'id': 'math_geometry_basic',
      'name': '几何图形初步',
      'mode': 'AI出题',
      'icon': Icons.category,
      'color': const Color(0xFFB65C3A),
    },
  ];

  final List<Map<String, dynamic>> _chapters7B = [
    {
      'id': 'math_intersect_parallel',
      'name': '相交线与平行线',
      'mode': 'AI出题',
      'icon': Icons.horizontal_rule,
      'color': const Color(0xFF3D5C40),
    },
    {
      'id': 'math_real_number',
      'name': '实数',
      'mode': 'AI出题',
      'icon': Icons.all_inclusive,
      'color': const Color(0xFF2E7D6F),
    },
    {
      'id': 'math_coordinate',
      'name': '平面直角坐标系',
      'mode': 'AI出题',
      'icon': Icons.grid_on,
      'color': const Color(0xFF5B8FF9),
    },
    {
      'id': 'math_system_inequality',
      'name': '二元一次方程组与不等式',
      'mode': 'AI出题',
      'icon': Icons.auto_graph,
      'color': const Color(0xFFB65C3A),
    },
    {
      'id': 'math_statistics',
      'name': '数据的收集、整理与描述',
      'mode': 'AI出题',
      'icon': Icons.bar_chart,
      'color': const Color(0xFF9C27B0),
    },
  ];

  List<Map<String, dynamic>> get _currentChapters {
    return widget.semester == '上册' ? _chapters7A : _chapters7B;
  }

  String get _gradeSemesterText {
    final gradeName = widget.gradeId == '7' ? '七年级' : '${widget.gradeId}年级';
    return '$gradeName · ${widget.semester}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          '数学章节练习',
          style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1.5),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.subjectMath,
        elevation: 0,
      ),
      body: GradientBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 12),
                    _buildHeaderBanner(),
                    const SizedBox(height: 24),
                    _buildInfoBar(),
                    const SizedBox(height: 24),
                    _buildChapterGrid(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderBanner() {
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [AppColors.subjectMath, Color(0xFF5A8A5E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: Colors.white.withOpacity(0.13),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.subjectMath.withOpacity(0.22),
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
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.18),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.white.withOpacity(0.28),
                width: 1,
              ),
            ),
            alignment: Alignment.center,
            child: const Icon(Icons.calculate, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '数学',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _gradeSemesterText,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: Colors.white.withOpacity(0.85),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.85),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.7), width: 1.5),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, size: 16, color: AppColors.subjectMath.withOpacity(0.7)),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              '每章120分标准卷，限时120分钟',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textGrey,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChapterGrid() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 4, bottom: 16),
          child: Text(
            '选择章节',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
              letterSpacing: 0.5,
            ),
          ),
        ),
        ..._currentChapters.map((chapter) => _buildChapterCard(chapter)),
      ],
    );
  }

  Widget _buildChapterCard(Map<String, dynamic> chapter) {
    final Color color = chapter['color'] as Color;
    final bool isMixed = chapter['mode'] == 'AI+PDF混合';

    return GestureDetector(
      onTap: () => _onChapterTap(chapter),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.92),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: color.withOpacity(0.12),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.08),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
            const BoxShadow(
              color: AppColors.innerHighlight,
              blurRadius: 1,
              offset: Offset(0, -1),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [color, color.withOpacity(0.7)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.center,
              child: Icon(
                chapter['icon'] as IconData,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    chapter['name'] as String,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: isMixed
                              ? AppColors.warningBg
                              : AppColors.successBg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          chapter['mode'] as String,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isMixed
                                ? AppColors.warning
                                : AppColors.success,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        '120分 · 120分钟',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textGrey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: AppColors.textGrey.withOpacity(0.5),
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _onChapterTap(Map<String, dynamic> chapter) async {
    if (_generating) return;

    setState(() => _generating = true);
    _dialogOpen = true;
    _playingGame = false;

    // 弹窗无论因何关闭（按钮/系统返回键）都同步标志，
    // 避免 _finishGeneration 误把本页 pop 掉
    showDialog(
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
                '正在生成试卷，请稍候...',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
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
      final paperData = await ExamRepository.I.generatePaper(
        subjectId: 'math',
        gradeId: widget.gradeId,
        semester: widget.semester,
        chapter: chapter['id'] as String,
      );
      final randomPaperId = paperData['randomPaperId'] as String;

      if (mounted) {
        await _finishGeneration(randomPaperId);
      }
    } catch (e) {
      if (mounted) {
        if (_dialogOpen) {
          Navigator.pop(context); // 关闭loading
          _dialogOpen = false;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('组卷失败: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _generating = false);
      }
    }
  }

  /// 生成完成后收尾：关闭 loading 弹窗；若用户在玩小游戏，
  /// 先把小游戏相关路由全部弹出（等横屏恢复），再直接进入答题页。
  Future<void> _finishGeneration(String randomPaperId) async {
    if (_playingGame) {
      _playingGame = false;
      await closeGameRoutes();
    } else if (_dialogOpen) {
      _dialogOpen = false;
      Navigator.pop(context); // 关闭loading
    }
    appRouter.push('/exam/practice/$randomPaperId');
  }
}
