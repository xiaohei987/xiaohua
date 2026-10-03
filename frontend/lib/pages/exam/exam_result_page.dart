import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_colors.dart';
import '../../config/app_config.dart';
import '../../models/exam/exam_paper.dart';
import '../../models/exam/exam_question.dart';
import '../../models/exam/exam_result.dart';
import '../../services/exam/exam_repository.dart';
import '../../widgets/gradient_background.dart';

/// 考试结果页面
class ExamResultPage extends StatefulWidget {
  final String resultId;
  const ExamResultPage({super.key, required this.resultId});

  @override
  State<ExamResultPage> createState() => _ExamResultPageState();
}

class _ExamResultPageState extends State<ExamResultPage> {
  ExamResult? _result;
  ExamPaper? _paper;
  List<Map<String, dynamic>> _questionResults = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadResult();
  }

  Future<void> _loadResult() async {
    try {
      final detail = await ExamRepository.I.getResultDetail(widget.resultId);
      if (!mounted) return;
      setState(() {
        final resultJson = detail['result'] as Map<String, dynamic>;
        // 注入金币奖励信息
        if (detail['coinReward'] != null) {
          resultJson['coinReward'] = detail['coinReward'];
        }
        _result = ExamResult.fromJson(resultJson);
        _paper = ExamPaper.fromJson(detail['paper'] as Map<String, dynamic>);
        _questionResults = List<Map<String, dynamic>>.from(detail['questionResults'] as List);
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null) {
      return Scaffold(
        body: Center(child: Text('加载失败: $_error')),
      );
    }

    final result = _result!;
    final paper = _paper!;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          '考试结果',
          style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1.5),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textDark,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go('/home'),
        ),
      ),
      body: GradientBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 12),
                    _buildScoreCard(result),
                    const SizedBox(height: 20),
                    _buildStatsRow(result),
                    const SizedBox(height: 24),
                    _buildStarRow(result),
                    const SizedBox(height: 24),
                    _buildActionButtons(paper),
                    const SizedBox(height: 24),
                    const Padding(
                      padding: EdgeInsets.only(left: 4),
                      child: Text(
                        '答题详情',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ..._questionResults.asMap().entries.map((e) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _buildQuestionResultCard(e.value, e.key + 1),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildScoreCard(ExamResult result) {
    final accuracy = result.accuracy;
    final color = accuracy >= 80
        ? AppColors.success
        : accuracy >= 60
            ? AppColors.primary
            : AppColors.error;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color, color.withOpacity(0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text(
            '得分',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white70,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${result.score}',
            style: const TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          Text(
            '/ ${result.totalScore} 分',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.8),
            ),
          ),
          if (result.coinReward != null && result.coinReward! > 0) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.monetization_on_rounded, size: 16, color: Colors.amber.shade300),
                const SizedBox(width: 4),
                Text(
                  '+${result.coinReward} 金币',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.amber.shade300,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatsRow(ExamResult result) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            label: '正确率',
            value: '${result.accuracy.toStringAsFixed(1)}%',
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildStatCard(
            label: '正确题数',
            value: '${result.correctCount}/${result.totalQuestions}',
            color: AppColors.subjectMath,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildStatCard(
            label: '用时',
            value: result.formattedTimeSpent,
            color: AppColors.subjectHistory,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.85),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.7), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.12),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textGrey,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStarRow(ExamResult result) {
    final stars = result.starCount;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (int i = 0; i < 3; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Icon(
              Icons.star_rounded,
              size: 36,
              color: i < stars ? AppColors.warning : AppColors.greyBorder,
            ),
          ),
      ],
    );
  }

  Widget _buildActionButtons(ExamPaper paper) {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () => context.go('/home'),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.85),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.greyBorder),
              ),
              alignment: Alignment.center,
              child: const Text(
                '返回首页',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: GestureDetector(
            onTap: () {
              if (paper.paperId.startsWith('rand-')) {
                // 随机试卷：回到学科页重新生成新试卷
                context.go('/exam/subject/${paper.subjectId}');
              } else {
                // 固定试卷：直接重新开始
                context.pushReplacement('/exam/practice/${paper.paperId}');
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryDark],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: const Text(
                '重新考试',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  String _resolveImageUrl(String url) {
    if (url.startsWith('http')) return url;
    const base = AppConfig.apiBase;
    final serverBase =
        base.endsWith('/api') ? base.substring(0, base.length - 4) : base;
    if (url.startsWith('/')) {
      return '$serverBase$url';
    }
    return '$serverBase/api/file/download/$url';
  }

  Widget _buildQuestionImage(String url) {
    final resolvedUrl = _resolveImageUrl(url);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GestureDetector(
        onTap: () {
          showDialog(
            context: context,
            builder: (ctx) => Dialog(
              backgroundColor: Colors.black87,
              insetPadding: const EdgeInsets.all(16),
              child: InteractiveViewer(
                maxScale: 4,
                child: Image.network(resolvedUrl, fit: BoxFit.contain),
              ),
            ),
          );
        },
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.network(
            resolvedUrl,
            height: 160,
            fit: BoxFit.contain,
            errorBuilder: (ctx, err, stack) => const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }

  Widget _buildQuestionResultCard(Map<String, dynamic> data, int index) {
    final question = ExamQuestion.fromJson(data['question'] as Map<String, dynamic>);
    final userAnswer = data['userAnswer'] as String?;
    final isCorrect = (data['isCorrect'] as int) == 1;
    final gotScore = data['gotScore'] as int;
    final aiComment = data['aiComment'] as String?;
    final isAiGraded = (data['isAiGraded'] as int?) == 1;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.85),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isCorrect ? AppColors.success.withOpacity(0.2) : AppColors.error.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: isCorrect ? AppColors.success.withOpacity(0.15) : AppColors.error.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(
                  isCorrect ? Icons.check_rounded : Icons.close_rounded,
                  size: 14,
                  color: isCorrect ? AppColors.success : AppColors.error,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '$index. ${question.typeLabel}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark,
                  ),
                ),
              ),
              if (isAiGraded)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'AI批改',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              Text(
                '$gotScore/${question.score}分',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: isCorrect ? AppColors.success : AppColors.error,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            question.content,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textDark,
              height: 1.5,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (question.imageUrls != null && question.imageUrls!.isNotEmpty) ...[
            const SizedBox(height: 8),
            ...question.imageUrls!.map((url) => _buildQuestionImage(url)),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              const Text(
                '你的答案: ',
                style: TextStyle(fontSize: 12, color: AppColors.textGrey),
              ),
              Expanded(
                child: Text(
                  userAnswer ?? '未作答',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isCorrect ? AppColors.success : AppColors.error,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Text(
                '正确答案: ',
                style: TextStyle(fontSize: 12, color: AppColors.textGrey),
              ),
              Expanded(
                child: Text(
                  question.correctAnswer,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.success,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          if (aiComment != null && aiComment.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.05),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.primary.withOpacity(0.1)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.auto_awesome, size: 14, color: AppColors.primary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      aiComment,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textDark,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (question.explanation != null && question.explanation!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              '解析: ${question.explanation}',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textGrey,
                height: 1.4,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}
