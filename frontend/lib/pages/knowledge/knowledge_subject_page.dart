import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../config/app_colors.dart';
import '../../models/knowledge/knowledge_subject.dart';
import '../../services/knowledge/knowledge_repository.dart';
import '../../widgets/gradient_background.dart';

class KnowledgeSubjectPage extends StatefulWidget {
  const KnowledgeSubjectPage({super.key});

  @override
  State<KnowledgeSubjectPage> createState() => _KnowledgeSubjectPageState();
}

class _KnowledgeSubjectPageState extends State<KnowledgeSubjectPage> {
  List<KnowledgeSubject> _subjects = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadSubjects();
  }

  Future<void> _loadSubjects() async {
    try {
      final subjects = await KnowledgeRepository.I.getSubjects();
      if (mounted) {
        setState(() {
          _subjects = subjects;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('加载学科失败: $e')),
        );
      }
    }
  }

  Color _getSubjectColor(String subjectId) {
    return switch (subjectId) {
      'history' => AppColors.subjectHistory,
      'geography' => AppColors.subjectGeography,
      'biology' => AppColors.subjectBiology,
      'politics' => AppColors.subjectPolitics,
      'chinese' => AppColors.subjectChinese,
      'math' => AppColors.subjectMath,
      'english' => AppColors.subjectEnglish,
      _ => AppColors.secondary,
    };
  }

  IconData _getSubjectIcon(String subjectId) {
    return switch (subjectId) {
      'history' => Icons.account_balance_rounded,
      'geography' => Icons.public_rounded,
      'biology' => Icons.eco_rounded,
      'politics' => Icons.gavel_rounded,
      'chinese' => Icons.menu_book_rounded,
      'math' => Icons.calculate_rounded,
      'english' => Icons.translate_rounded,
      _ => Icons.school_rounded,
    };
  }

  void _onSubjectTap(KnowledgeSubject subject) {
    if (!subject.isAvailable) return;
    // 与学习闯关学科入口保持一致：语文/数学进年级选择，其余直达对应学科背诵页
    final requiresGrade =
        subject.subjectId == 'chinese' || subject.subjectId == 'math';
    context.push(requiresGrade
        ? '/challenge/subject/${subject.subjectId}/grade'
        : '/challenge/${subject.subjectId}-recite');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          '知识点复习',
          style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1.5),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.secondary,
        elevation: 0,
      ),
      body: GradientBackground(
        child: SafeArea(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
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
                          const SizedBox(height: 28),
                          const Padding(
                            padding: EdgeInsets.only(left: 4),
                            child: Text(
                              '选择学科',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textDark,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          ..._subjects.map((s) => _buildSubjectCard(s)),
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
          colors: [AppColors.subjectHistory, Color(0xFF8D4E32)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: Colors.white.withOpacity(0.13), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.subjectHistory.withOpacity(0.22),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.18),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withOpacity(0.28), width: 1),
            ),
            alignment: Alignment.center,
            child: const Icon(Icons.mic_rounded, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '知识点复习',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 0.4,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  '背诵或默写知识点内容，巩固学习成果',
                  style: TextStyle(fontSize: 12.5, color: Colors.white, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubjectCard(KnowledgeSubject subject) {
    final color = _getSubjectColor(subject.subjectId);
    final available = subject.isAvailable;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: available ? () => _onSubjectTap(subject) : null,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: available ? Colors.white.withOpacity(0.92) : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: available ? color.withOpacity(0.15) : Colors.grey.shade300,
              width: 1,
            ),
            boxShadow: available
                ? [
                    BoxShadow(
                      color: color.withOpacity(0.08),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : [],
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: available
                      ? LinearGradient(
                          colors: [color, color.withOpacity(0.7)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : null,
                  color: available ? null : Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: Icon(
                  _getSubjectIcon(subject.subjectId),
                  color: available ? Colors.white : Colors.grey.shade500,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      subject.subjectName,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: available ? AppColors.textDark : Colors.grey.shade500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      available ? '进入闯关背诵' : '敬请期待',
                      style: TextStyle(
                        fontSize: 13,
                        color: available ? AppColors.textGrey : Colors.grey.shade400,
                      ),
                    ),
                  ],
                ),
              ),
              if (!available)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '未开放',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade500,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
              else
                Icon(Icons.chevron_right, color: Colors.grey.shade400, size: 22),
            ],
          ),
        ),
      ),
    );
  }
}
