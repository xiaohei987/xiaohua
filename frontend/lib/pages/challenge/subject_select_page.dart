import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_colors.dart';
import '../../data/repositories/lesson_repository.dart';
import '../../models/challenge/subject.dart';
import '../../services/unlock_service.dart';
import '../../widgets/gradient_background.dart';

class SubjectSelectPage extends StatefulWidget {
  final String? gradeId;
  final bool courseOnly;

  const SubjectSelectPage({super.key, this.gradeId, this.courseOnly = false});

  @override
  State<SubjectSelectPage> createState() => _SubjectSelectPageState();
}

class _SubjectSelectPageState extends State<SubjectSelectPage>
    with TickerProviderStateMixin {
  late AnimationController _listController;
  late List<Animation<double>> _itemAnimations;
  bool _isAdmin = false;

  @override
  void initState() {
    super.initState();
    _checkAdmin();
    final subjects = _subjects;
    _listController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 400 + subjects.length * 80),
    );
    _itemAnimations = List.generate(subjects.length, (i) {
      final start = i * 0.12;
      final end = start + 0.35;
      return Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(
          parent: _listController,
          curve: Interval(start.clamp(0, 1), end.clamp(0, 1), curve: Curves.easeOutCubic),
        ),
      );
    });
    _listController.forward();
  }

  Future<void> _checkAdmin() async {
    final admin = await UnlockService.I.isAdmin();
    if (mounted) {
      setState(() {
        _isAdmin = admin;
      });
    }
  }

  @override
  void dispose() {
    _listController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final subjects = _subjects;
    final gradeName = widget.gradeId == null ? null : _gradeName(widget.gradeId!);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          '选择科目',
          style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1.5),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.secondary,
        elevation: 0,
      ),
      body: GradientBackground(
        child: SafeArea(
          child: Stack(
            children: [
              // 背景装饰圆点
              _buildBgDecorations(),

              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(gradeName),
                    const SizedBox(height: 20),
                    Expanded(
                      child: ListView.separated(
                        itemCount: subjects.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          return AnimatedBuilder(
                            animation: _itemAnimations[index],
                            builder: (context, child) {
                              final value = _itemAnimations[index].value;
                              return Opacity(
                                opacity: value,
                                child: Transform.translate(
                                  offset: Offset(0, 20 * (1 - value)),
                                  child: child,
                                ),
                              );
                            },
                            child: _SubjectCard(
                              subject: subjects[index],
                              gradeId: widget.gradeId,
                              isAdmin: _isAdmin,
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Subject> get _subjects {
    final subjects = LessonRepository.I.getSubjects();
    if (!widget.courseOnly) return subjects;
    return subjects.where((subject) => subject.id == 'chinese' || subject.id == 'math' || subject.id == 'english').toList();
  }

  Widget _buildBgDecorations() {
    return Stack(
      children: [
        Positioned(
          top: 80,
          right: -30,
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary.withOpacity(0.06),
            ),
          ),
        ),
        Positioned(
          top: 200,
          left: -20,
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.secondary.withOpacity(0.05),
            ),
          ),
        ),
        Positioned(
          bottom: 120,
          right: 20,
          child: Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.subjectEnglish.withOpacity(0.05),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(String? gradeName) {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.secondary, AppColors.secondaryLight],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: AppColors.secondary.withOpacity(0.25),
                blurRadius: 12,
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
          child: const Icon(
            Icons.school_outlined,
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
                gradeName ?? '学习闯关',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '选择科目，开始闯关学习',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _gradeName(String gradeId) {
    final grades = LessonRepository.I.getGrades();
    final grade = grades.where((g) => g.id == gradeId).firstOrNull;
    return grade?.name ?? gradeId;
  }
}

class _SubjectCard extends StatefulWidget {
  final Subject subject;
  final String? gradeId;
  final bool isAdmin;

  const _SubjectCard({required this.subject, this.gradeId, this.isAdmin = false});

  @override
  State<_SubjectCard> createState() => _SubjectCardState();
}

class _SubjectCardState extends State<_SubjectCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final subject = widget.subject;
    final isAvailable = subject.isAvailable || widget.isAdmin;

    return GestureDetector(
      onTap: isAvailable
          ? () => context.push(subject.id == 'chinese'
              ? '/challenge/chinese/videos'
              : subject.id == 'english'
                  ? '/challenge/english/videos'
              : subject.requiresGrade
                  ? '/challenge/subject/${subject.id}/grade'
                  : '/challenge/${subject.id}-recite')
          : null,
      onTapDown: (_) {
        if (isAvailable) setState(() => _pressed = true);
      },
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        transform: Matrix4.identity()..scale(_pressed ? 0.98 : 1.0),
        child: Container(
          height: 88,
          decoration: BoxDecoration(
            color: isAvailable ? Colors.white : Colors.grey.shade50,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isAvailable
                  ? subject.color.withOpacity(0.15)
                  : Colors.grey.shade200,
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: isAvailable
                    ? subject.color.withOpacity(0.10)
                    : Colors.grey.shade200,
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
              if (isAvailable)
                const BoxShadow(
                  color: AppColors.innerHighlight,
                  blurRadius: 1.5,
                  offset: Offset(0, -1),
                ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              children: [
                // 右侧装饰圆弧
                Positioned(
                  right: -25,
                  top: -25,
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isAvailable
                          ? subject.color.withOpacity(0.06)
                          : Colors.grey.shade200.withOpacity(0.4),
                    ),
                  ),
                ),
                Positioned(
                  right: 10,
                  bottom: -15,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isAvailable
                          ? subject.color.withOpacity(0.04)
                          : Colors.grey.shade200.withOpacity(0.3),
                    ),
                  ),
                ),

                // 左侧色条
                Positioned(
                  left: 0,
                  top: 16,
                  bottom: 16,
                  child: Container(
                    width: 4,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isAvailable
                            ? [subject.color, subject.color.withOpacity(0.4)]
                            : [Colors.grey.shade300, Colors.grey.shade200],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),

                // 内容
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  child: Row(
                    children: [
                      // 图标
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          gradient: isAvailable
                              ? LinearGradient(
                                  colors: [
                                    subject.color.withOpacity(0.18),
                                    subject.color.withOpacity(0.06),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                )
                              : null,
                          color: isAvailable ? null : Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          subject.icon,
                          size: 24,
                          color: isAvailable
                              ? subject.color
                              : Colors.grey.shade400,
                        ),
                      ),
                      const SizedBox(width: 16),

                      // 文字信息
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              subject.name,
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: isAvailable
                                    ? AppColors.textDark
                                    : Colors.grey.shade500,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              isAvailable ? '进入闯关' : subject.comingSoonText ?? '敬请期待',
                              style: TextStyle(
                                fontSize: 12,
                                color: isAvailable
                                    ? AppColors.textGrey
                                    : Colors.grey.shade400,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // 右侧状态
                      if (!isAvailable)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.lock_outline,
                                size: 11,
                                color: Colors.grey.shade500,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                '未开放',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade500,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                subject.color.withOpacity(0.15),
                                subject.color.withOpacity(0.05),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            Icons.arrow_forward_ios,
                            size: 13,
                            color: subject.color,
                          ),
                        ),
                    ],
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
