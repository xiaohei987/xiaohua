import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_colors.dart';
import '../../data/repositories/lesson_repository.dart';
import '../../models/challenge/grade.dart';
import '../../services/unlock_service.dart';
import '../../widgets/gradient_background.dart';

class GradeSelectPage extends StatefulWidget {
  final String? subjectId;
  const GradeSelectPage({super.key, this.subjectId});

  @override
  State<GradeSelectPage> createState() => _GradeSelectPageState();
}

class _GradeSelectPageState extends State<GradeSelectPage> {
  bool _isAdmin = false;

  @override
  void initState() {
    super.initState();
    _checkAdmin();
  }

  Future<void> _checkAdmin() async {
    final admin = await UnlockService.I.isAdmin();
    if (mounted) {
      setState(() {
        _isAdmin = admin;
      });
    }
  }

  String _subjectHint() {
    final subjectId = widget.subjectId;
    if (subjectId == null) return '请选择你的年级';
    return '${_subjectName(subjectId)} · 请选择年级';
  }

  String _subjectName(String subjectId) {
    final subject =
        LessonRepository.I.getSubjects().where((s) => s.id == subjectId).firstOrNull;
    return subject?.name ?? subjectId;
  }

  @override
  Widget build(BuildContext context) {
    final grades = LessonRepository.I.getGrades();

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          '选择年级',
          style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1.5),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.secondary,
        elevation: 0,
      ),
      body: GradientBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Text(
                  _subjectHint(),
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppColors.textGrey,
                  ),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: ListView.separated(
                    itemCount: grades.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      final grade = grades[index];
                      return _GradeCard(
                        grade: grade,
                        isAdmin: _isAdmin,
                        subjectId: widget.subjectId,
                      );
                    },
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

class _GradeCard extends StatelessWidget {
  final Grade grade;
  final bool isAdmin;
  final String? subjectId;
  const _GradeCard({required this.grade, this.isAdmin = false, this.subjectId});

  @override
  Widget build(BuildContext context) {
    final isAvailable = grade.isAvailable || isAdmin;

    return GestureDetector(
      onTap: isAvailable
          ? () => context.push(subjectId == null
              ? '/challenge/grade/${grade.id}/subject'
              : subjectId == 'math'
                  ? '/challenge/math/videos/${grade.id}'
                  : '/challenge/grade/${grade.id}/subject/$subjectId/book')
          : null,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.92),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isAvailable
                ? AppColors.secondary.withOpacity(0.2)
                : Colors.grey.shade300,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: isAvailable
                  ? AppColors.secondary.withOpacity(0.08)
                  : Colors.grey.shade200,
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                gradient: isAvailable
                    ? const LinearGradient(
                        colors: [AppColors.secondary, AppColors.secondaryLight],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                color: isAvailable ? null : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.center,
              child: Text(
                grade.name.substring(0, 2),
                style: TextStyle(
                  color: isAvailable ? Colors.white : Colors.grey.shade500,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    grade.name,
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
                    grade.subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: isAvailable
                          ? AppColors.textGrey
                          : Colors.grey.shade400,
                    ),
                  ),
                ],
              ),
            ),
            if (!isAvailable)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  grade.comingSoonText ?? '敬请期待',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade500,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              )
            else
              const Icon(
                Icons.chevron_right,
                color: AppColors.secondary,
                size: 24,
              ),
          ],
        ),
      ),
    );
  }
}
