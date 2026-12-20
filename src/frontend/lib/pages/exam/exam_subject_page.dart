import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_colors.dart';
import '../../main.dart' show appRouter;
import '../../models/exam/exam_subject.dart';
import '../../services/exam/exam_repository.dart';
import '../../services/unlock_service.dart';
import '../../widgets/gradient_background.dart';
import '../game/close_game.dart';

/// 学科详情页：年级学期筛选 + 练习模式选择
class ExamSubjectPage extends StatefulWidget {
  final String subjectId;
  const ExamSubjectPage({super.key, required this.subjectId});

  @override
  State<ExamSubjectPage> createState() => _ExamSubjectPageState();
}

class _ExamSubjectPageState extends State<ExamSubjectPage> {
  late ExamSubject _subject;
  String _selectedGrade = '7';
  String _selectedSemester = '上册';
  bool _dialogOpen = false;
  bool _playingGame = false;
  // 未完成的考试
  Map<String, dynamic>? _ongoingExam;
  bool _checkingOngoing = true;
  // 解锁状态
  bool _isUnlocked = false;
  bool _checkingUnlock = true;

  final List<Map<String, String>> _grades = [
    {'id': '7', 'name': '七年级'},
  ];

  final List<String> _semesters = ['上册', '下册'];

  @override
  void initState() {
    super.initState();
    _subject = ExamSubject.defaults.firstWhere(
      (s) => s.id == widget.subjectId,
      orElse: () => ExamSubject.defaults.first,
    );
    _checkOngoingExam();
    _checkUnlockStatus();
  }

  Future<void> _checkUnlockStatus() async {
    final unlocked = await UnlockService.I.isUnlocked(
      widget.subjectId, _selectedGrade, _selectedSemester,
    );
    if (mounted) {
      setState(() {
        _isUnlocked = unlocked;
        _checkingUnlock = false;
      });
    }
  }

  @override
  void didUpdateWidget(covariant ExamSubjectPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.subjectId != widget.subjectId) {
      _subject = ExamSubject.defaults.firstWhere(
        (s) => s.id == widget.subjectId,
        orElse: () => ExamSubject.defaults.first,
      );
      _checkOngoingExam();
      _checkUnlockStatus();
    }
  }

  Future<void> _checkOngoingExam() async {
    try {
      final ongoing = await ExamRepository.I.getOngoingExam();
      if (mounted) {
        setState(() {
          _ongoingExam = ongoing;
          _checkingOngoing = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _checkingOngoing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          _subject.name,
          style: const TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1.5),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: _subject.color,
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
                    _buildSubjectBanner(),
                    const SizedBox(height: 24),
                    _buildFilterRow(),
                    const SizedBox(height: 24),
                    const Padding(
                      padding: EdgeInsets.only(left: 4),
                      child: Text(
                        '选择练习模式',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildModeCard(
                      title: 'AI 试卷练习',
                      subtitle: _checkingUnlock
                          ? '正在检查解锁状态...'
                          : !_isUnlocked
                              ? '请先完成学习闯关中${_subject.name} ${_grades.firstWhere((g) => g['id'] == _selectedGrade)['name']} $_selectedSemester的所有关卡'
                              : _ongoingExam != null
                                  ? '您有未完成的试卷，点击继续答题'
                                  : '120分标准卷 · AI实时出题 · 自动评分',
                      icon: Icons.smart_toy_rounded,
                      color: _subject.color,
                      enabled: _isUnlocked,
                      onTap: () => _isUnlocked ? _startRandomPaper() : _showUnlockDialog(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSubjectBanner() {
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [_subject.color, _subject.color.withOpacity(0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: Colors.white.withOpacity(0.13),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: _subject.color.withOpacity(0.22),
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
            child: Icon(_subject.icon, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _subject.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '当前筛选: ${_grades.firstWhere((g) => g['id'] == _selectedGrade)['name']} $_selectedSemester',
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

  Widget _buildFilterRow() {
    return Row(
      children: [
        Expanded(
          child: _buildFilterChip(
            label: _grades.firstWhere((g) => g['id'] == _selectedGrade)['name']!,
            onTap: () => _showGradePicker(),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildFilterChip(
            label: _selectedSemester,
            onTap: () => _showSemesterPicker(),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip({required String label, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.85),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withOpacity(0.7), width: 1.5),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadowOuter,
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
            ),
            const Icon(Icons.keyboard_arrow_down, size: 18, color: AppColors.textGrey),
          ],
        ),
      ),
    );
  }

  void _showGradePicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('选择年级', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            ),
            ..._grades.map((g) => ListTile(
              title: Text(g['name']!),
              trailing: _selectedGrade == g['id'] ? Icon(Icons.check, color: _subject.color) : null,
              onTap: () {
                setState(() => _selectedGrade = g['id']!);
                Navigator.pop(ctx);
                _checkUnlockStatus();
              },
            )),
          ],
        ),
      ),
    );
  }

  void _showSemesterPicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('选择学期', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            ),
            ..._semesters.map((s) => ListTile(
              title: Text(s),
              trailing: _selectedSemester == s ? Icon(Icons.check, color: _subject.color) : null,
              onTap: () {
                setState(() => _selectedSemester = s);
                Navigator.pop(ctx);
                _checkUnlockStatus();
              },
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildModeCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: enabled ? Colors.white.withOpacity(0.92) : Colors.white.withOpacity(0.6),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: enabled ? color.withOpacity(0.15) : AppColors.greyBorder,
            width: 1,
          ),
          boxShadow: enabled
              ? [
                  BoxShadow(
                    color: color.withOpacity(0.12),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                  const BoxShadow(
                    color: AppColors.innerHighlight,
                    blurRadius: 1,
                    offset: Offset(0, -1),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                gradient: enabled
                    ? LinearGradient(
                        colors: [color, color.withOpacity(0.7)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                color: enabled ? null : AppColors.greyLight,
                borderRadius: BorderRadius.circular(16),
              ),
              alignment: Alignment.center,
              child: Icon(
                icon,
                color: enabled ? Colors.white : AppColors.greyDisabled,
                size: 26,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: enabled ? AppColors.textDark : AppColors.greyDisabled,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: enabled ? AppColors.textGrey : AppColors.greyDisabled,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            if (!enabled)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.greyLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  '暂未开放',
                  style: TextStyle(
                    fontSize: 10,
                    color: AppColors.greyDisabled,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _startRandomPaper() async {
    // 如果 ongoing exam 检查还在进行中，先等待结果
    if (_checkingOngoing) {
      await _checkOngoingExam();
    }

    // 如果有未完成的考试，弹出提示让用户选择
    if (_ongoingExam != null) {
      if (!mounted) return;
      final paperId = _ongoingExam!['result']['paperId'] as String?;
      final bool? shouldContinue = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.quiz, color: AppColors.primary),
              SizedBox(width: 8),
              Text('您有未完成的考试'),
            ],
          ),
          content: const Text('是否前往之前未完成的考试继续答题？'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('放弃旧考试，生成新卷'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('继续答题'),
            ),
          ],
        ),
      );

      if (shouldContinue == true && paperId != null) {
        if (mounted) {
          context.push('/exam/practice/$paperId');
        }
        return;
      }

      // 用户选择"放弃旧考试"，调用放弃接口后生成新试卷
      if (shouldContinue == false) {
        try {
          await ExamRepository.I.abandonOngoingExam();
          setState(() => _ongoingExam = null);
        } catch (e) {
          // 忽略放弃失败，继续生成新试卷
        }
        // 继续下面的生成新试卷逻辑
      } else {
        // 关闭对话框，不做任何操作
        return;
      }
    }

    // 没有未完成考试，询问是否生成新试卷
    if (!mounted) return;
    final bool? shouldGenerate = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.smart_toy_rounded, color: AppColors.primary),
            SizedBox(width: 8),
            Text('生成试卷'),
          ],
        ),
        content: const Text('是否生成一份新的AI试卷？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('否'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('是'),
          ),
        ],
      ),
    );

    if (shouldGenerate == true) {
      await _generateAndEnterPaper();
    }
  }

  Future<void> _generateAndEnterPaper() async {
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
                '正在生成试卷与题目配图...',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'AI出题和绘制配图需要一点时间，请稍候',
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
      final paperData = await ExamRepository.I.generatePaper(
        subjectId: widget.subjectId,
        gradeId: _selectedGrade,
        semester: _selectedSemester,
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
        final errMsg = e.toString();
        if (errMsg.contains('未完成的考试')) {
          // 状态不一致，刷新 ongoing exam 状态后让用户重新选择
          await _checkOngoingExam();
          if (mounted && _ongoingExam != null) {
            await _startRandomPaper();
            return;
          }
        }
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('组卷失败: $e')),
        );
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

  void _showUnlockDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.lock_outline, color: AppColors.warning),
            SizedBox(width: 8),
            Text('请先解锁'),
          ],
        ),
        content: Text(
          '请先完成学习闯关中${_subject.name} ${_grades.firstWhere((g) => g['id'] == _selectedGrade)['name']} $_selectedSemester的所有关卡，解锁后即可进行考试试炼。',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('知道了'),
          ),
        ],
      ),
    );
  }
}
