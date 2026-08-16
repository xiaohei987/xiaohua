import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_colors.dart';
import '../../models/wrong_question.dart';
import '../../services/wrong_question_service.dart';
import '../../widgets/gradient_background.dart';
import '../../widgets/primary_button.dart';

/// 某学科错题列表页
class WrongQuestionListPage extends StatefulWidget {
  final String subjectId;
  const WrongQuestionListPage({super.key, required this.subjectId});

  @override
  State<WrongQuestionListPage> createState() => _WrongQuestionListPageState();
}

class _WrongQuestionListPageState extends State<WrongQuestionListPage>
    with TickerProviderStateMixin {
  List<WrongQuestion> _questions = [];
  bool _loading = true;
  bool _startingTraining = false;
  int _page = 1;
  final int _size = 20;
  bool _hasMore = true;

  late final AnimationController _listController;

  String get _subjectName {
    return switch (widget.subjectId) {
      'chinese' => '语文',
      'math' => '数学',
      'history' => '历史',
      'geography' => '地理',
      'politics' => '政治',
      'biology' => '生物',
      _ => widget.subjectId,
    };
  }

  Color get _subjectColor {
    return switch (widget.subjectId) {
      'chinese' => AppColors.subjectChinese,
      'math' => AppColors.subjectMath,
      'history' => AppColors.subjectHistory,
      'geography' => AppColors.subjectGeography,
      'politics' => AppColors.subjectPolitics,
      'biology' => AppColors.subjectBiology,
      _ => AppColors.primary,
    };
  }

  @override
  void initState() {
    super.initState();
    _listController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _loadQuestions(refresh: true);
  }

  @override
  void dispose() {
    _listController.dispose();
    super.dispose();
  }

  Future<void> _loadQuestions({bool refresh = false}) async {
    if (refresh) {
      _page = 1;
      _hasMore = true;
    }
    if (!_hasMore && !refresh) return;

    try {
      final list = await WrongQuestionService.I.listBySubject(
        widget.subjectId,
        page: _page,
        size: _size,
      );
      if (mounted) {
        setState(() {
          if (refresh) {
            _questions = list;
          } else {
            _questions.addAll(list);
          }
          _hasMore = list.length >= _size;
          _page++;
          _loading = false;
        });
        if (refresh && list.isNotEmpty) {
          _listController.forward(from: 0);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('加载失败: $e')),
        );
      }
    }
  }

  Future<void> _startTraining() async {
    if (_questions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('暂无错题，无法开始训练')),
      );
      return;
    }
    setState(() => _startingTraining = true);
    try {
      final data = await WrongQuestionService.I.startTraining(widget.subjectId);
      final sessionId = data['sessionId'] as String;
      if (mounted) {
        context.push(
            '/wrong-questions/training/$sessionId?subject=${widget.subjectId}');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('开始训练失败: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _startingTraining = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: Text('$_subjectName错题本', style: const TextStyle(fontWeight: FontWeight.w700)),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textDark,
        elevation: 0,
      ),
      body: GradientBackground(
        child: SafeArea(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  children: [
                    if (_questions.isNotEmpty) _buildStatsHeader(),
                    Expanded(
                      child: _questions.isEmpty
                          ? _buildEmptyView()
                          : RefreshIndicator(
                              onRefresh: () => _loadQuestions(refresh: true),
                              color: AppColors.primary,
                              backgroundColor: Colors.white,
                              child: ListView.builder(
                                physics: const AlwaysScrollableScrollPhysics(
                                  parent: BouncingScrollPhysics(),
                                ),
                                padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                                itemCount: _questions.length + (_hasMore ? 1 : 0),
                                itemBuilder: (context, index) {
                                  if (index >= _questions.length) {
                                    _loadQuestions();
                                    return const Center(
                                      child: Padding(
                                        padding: EdgeInsets.all(16),
                                        child: CircularProgressIndicator(),
                                      ),
                                    );
                                  }
                                  final delay = index < 8 ? index * 0.08 : 0.0;
                                  final itemAnim = CurvedAnimation(
                                    parent: _listController,
                                    curve: Interval(
                                      delay,
                                      (delay + 0.5).clamp(0.0, 1.0),
                                      curve: Curves.easeOutCubic,
                                    ),
                                  );
                                  final slideAnim = Tween<Offset>(
                                    begin: const Offset(0.3, 0),
                                    end: Offset.zero,
                                  ).animate(itemAnim);
                                  final fadeAnim = Tween<double>(begin: 0, end: 1).animate(itemAnim);

                                  return FadeTransition(
                                    opacity: fadeAnim,
                                    child: SlideTransition(
                                      position: slideAnim,
                                      child: _QuestionCard(
                                        question: _questions[index],
                                        subjectColor: _subjectColor,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                    ),
                    if (_questions.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                        child: PrimaryButton(
                          label: '开始错题训练',
                          icon: Icons.psychology_alt_rounded,
                          loading: _startingTraining,
                          onPressed: _startingTraining ? null : _startTraining,
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildStatsHeader() {
    final total = _questions.length;
    final withKnowledge = _questions.where((q) => q.knowledgePoint != null).length;

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _subjectColor.withOpacity(0.1),
            _subjectColor.withOpacity(0.03),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _subjectColor.withOpacity(0.12), width: 1),
      ),
      child: Row(
        children: [
          Expanded(
            child: _StatItem(
              value: '$total',
              label: '总错题',
              color: _subjectColor,
            ),
          ),
          Container(width: 1, height: 36, color: _subjectColor.withOpacity(0.15)),
          Expanded(
            child: _StatItem(
              value: '$withKnowledge',
              label: '已标注知识点',
              color: AppColors.success,
            ),
          ),
          Container(width: 1, height: 36, color: _subjectColor.withOpacity(0.15)),
          Expanded(
            child: _StatItem(
              value: '${total > 0 ? (total * 1.5).toInt() : 0}',
              label: '预计复习(分)',
              color: AppColors.warning,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.success.withOpacity(0.1),
                  AppColors.success.withOpacity(0.03),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.success.withOpacity(0.08),
                  blurRadius: 24,
                  spreadRadius: -4,
                ),
              ],
            ),
            child: Icon(
              Icons.check_circle_outline,
              size: 56,
              color: AppColors.success.withOpacity(0.5),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            '暂无$_subjectName错题',
            style: const TextStyle(
              fontSize: 18,
              color: AppColors.textDark,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '继续加油，保持好状态！',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textGrey.withOpacity(0.7),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 24),
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.grey.shade200),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.arrow_back_rounded, size: 16, color: AppColors.textGrey),
                  SizedBox(width: 6),
                  Text(
                    '返回学科列表',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.textGrey,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  final Color color;

  const _StatItem({required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: AppColors.textGrey.withOpacity(0.8),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _QuestionCard extends StatelessWidget {
  final WrongQuestion question;
  final Color subjectColor;
  const _QuestionCard({
    required this.question,
    required this.subjectColor,
  });

  static const _sourceLabels = {
    'exam': '考试',
    'poem': '默写',
    'math_calc': '计算',
    'knowledge': '知识点',
  };
  static const _sourceIcons = {
    'exam': Icons.assignment_rounded,
    'poem': Icons.menu_book_rounded,
    'math_calc': Icons.calculate_rounded,
    'knowledge': Icons.lightbulb_rounded,
  };

  Widget _buildSourceBadge(String type) {
    final label = _sourceLabels[type] ?? type;
    final icon = _sourceIcons[type] ?? Icons.help_outline_rounded;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: subjectColor.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: subjectColor.withOpacity(0.15), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: subjectColor),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 12, color: subjectColor, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  Widget _buildKnowledgeBadge(String knowledge) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.warning.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.warning.withOpacity(0.2), width: 1),
      ),
      child: Text(knowledge, style: const TextStyle(fontSize: 11, color: AppColors.warning, fontWeight: FontWeight.w600)),
    );
  }

  String _formatDate(DateTime dt) {
    return '${dt.month}/${dt.day}';
  }

  Widget _buildQuestionContent(WrongQuestion q) {
    final content = q.questionContent ?? '题目内容暂无';
    final sourceType = q.sourceType;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [subjectColor.withOpacity(0.04), subjectColor.withOpacity(0.01)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: subjectColor.withOpacity(0.1), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 原题标签
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: subjectColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '原题',
                  style: TextStyle(fontSize: 11, color: subjectColor, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _questionTypeLabel(sourceType),
                style: TextStyle(fontSize: 11, color: AppColors.textGrey.withOpacity(0.7), fontWeight: FontWeight.w500),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // 题目文字
          Text(
            _formatQuestionText(content, sourceType),
            style: const TextStyle(
              fontSize: 17,
              color: AppColors.textDark,
              fontWeight: FontWeight.w700,
              height: 1.7,
            ),
          ),
        ],
      ),
    );
  }

  String _questionTypeLabel(String type) {
    return switch (type) {
      'poem' => '古诗默写',
      'exam' => '考试真题',
      'math_calc' => '数学计算',
      'knowledge' => '知识点默写',
      _ => type,
    };
  }

  String _formatQuestionText(String content, String type) {
    switch (type) {
      case 'poem':
        return '请默写：\n「$content」';
      case 'exam':
        return content;
      case 'math_calc':
        return content;
      case 'knowledge':
        return '请填写：\n「$content」';
      default:
        return content;
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = question;
    // 提示：错题不能手动删除，只有训练达标后自动清除
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withOpacity(0.7), width: 2),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowOuter.withOpacity(0.5),
            blurRadius: 18,
            spreadRadius: -2,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: AppColors.shadowPressed.withOpacity(0.4),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
          const BoxShadow(
            color: AppColors.innerHighlight,
            blurRadius: 2,
            offset: Offset(0, -1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 来源标签 + 知识点标签
          Row(
            children: [
              _buildSourceBadge(q.sourceType),
              const SizedBox(width: 8),
              if (q.knowledgePoint != null) _buildKnowledgeBadge(q.knowledgePoint!),
              const Spacer(),
              Text(
                _formatDate(q.createdAt),
                style: TextStyle(fontSize: 10, color: AppColors.textGrey.withOpacity(0.5)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // 原题展示
          _buildQuestionContent(q),
          const SizedBox(height: 14),
          // 答案对比
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.greyLight.withOpacity(0.5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.close_rounded, size: 12, color: AppColors.error.withOpacity(0.6)),
                          const SizedBox(width: 4),
                          const Text('你的答案', style: TextStyle(fontSize: 10, color: AppColors.textGrey, fontWeight: FontWeight.w600)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        (q.userAnswer != null && q.userAnswer!.isNotEmpty) ? q.userAnswer! : '（未作答）',
                        style: const TextStyle(fontSize: 14, color: AppColors.error, fontWeight: FontWeight.w700, height: 1.4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Icon(Icons.arrow_forward_rounded, size: 16, color: AppColors.textGrey.withOpacity(0.3)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.check_rounded, size: 12, color: AppColors.success.withOpacity(0.6)),
                          const SizedBox(width: 4),
                          const Text('正确答案', style: TextStyle(fontSize: 10, color: AppColors.textGrey, fontWeight: FontWeight.w600)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        q.correctAnswer ?? '未记录',
                        style: const TextStyle(fontSize: 14, color: AppColors.success, fontWeight: FontWeight.w700, height: 1.4),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

