import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../config/app_colors.dart';
import '../../../models/exam/exam_result.dart';
import '../../../models/exam/exam_subject.dart';

/// 考试记录时间线（按周分组，可折叠）
class AnalyticsExamTimeline extends StatelessWidget {
  final List<ExamResult> history;
  const AnalyticsExamTimeline({super.key, required this.history});

  @override
  Widget build(BuildContext context) {
    if (history.isEmpty) {
      return _buildEmptyState(context);
    }

    final grouped = _groupByWeek(history);

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: grouped.length,
      itemBuilder: (context, index) {
        final weekKey = grouped.keys.elementAt(index);
        final items = grouped[weekKey]!;
        return _WeekGroup(
          weekKey: weekKey,
          items: items,
          isFirst: index == 0,
        );
      },
    );
  }

  /// 按周分组，key 格式: "2025-05-12"（该周周一的日期）
  Map<String, List<ExamResult>> _groupByWeek(List<ExamResult> list) {
    final map = <String, List<ExamResult>>{};
    for (final r in list) {
      final monday = _getMonday(r.startedAt);
      final key = '${monday.year}-${monday.month.toString().padLeft(2, '0')}-${monday.day.toString().padLeft(2, '0')}';
      map.putIfAbsent(key, () => []).add(r);
    }
    // 按周降序（最近的在前）
    final sorted = Map.fromEntries(
      map.entries.toList()..sort((a, b) => b.key.compareTo(a.key)),
    );
    return sorted;
  }

  /// 获取指定日期所在周的周一
  DateTime _getMonday(DateTime date) {
    final daysSinceMonday = date.weekday - 1; // weekday: 1=周一, 7=周日
    return date.subtract(Duration(days: daysSinceMonday));
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 8),
            spreadRadius: -4,
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(Icons.analytics_outlined,
              size: 48, color: AppColors.textGrey.withOpacity(0.4)),
          const SizedBox(height: 16),
          const Text(
            '还没有考试记录',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            '快去考试试炼检验学习成果吧~',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textGrey,
            ),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: () => context.push('/exam'),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryDark],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Text(
                '去考试',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 周分组头部 + 可折叠列表
class _WeekGroup extends StatefulWidget {
  final String weekKey; // "2025-05-12"（周一日期）
  final List<ExamResult> items;
  final bool isFirst;

  const _WeekGroup({
    required this.weekKey,
    required this.items,
    required this.isFirst,
  });

  @override
  State<_WeekGroup> createState() => _WeekGroupState();
}

class _WeekGroupState extends State<_WeekGroup>
    with SingleTickerProviderStateMixin {
  bool _expanded = true;

  /// 生成周标签，如 "5月12日 - 18日" 或 "5月26日 - 6月1日"
  String get _weekLabel {
    final parts = widget.weekKey.split('-');
    final monday = DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
    final sunday = monday.add(const Duration(days: 6));

    final mMonth = monday.month;
    final mDay = monday.day;
    final sMonth = sunday.month;
    final sDay = sunday.day;

    if (mMonth == sMonth) {
      return '$mMonth月$mDay日 - $sDay日';
    } else {
      return '$mMonth月$mDay日 - $sMonth月$sDay日';
    }
  }

  double get _avgAccuracy {
    final sum = widget.items.map((e) => e.accuracy).reduce((a, b) => a + b);
    return sum / widget.items.length;
  }

  @override
  void initState() {
    super.initState();
    _expanded = false;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // 月份头部
        GestureDetector(
          onTap: () => setState(() => _expanded = !_expanded),
          child: Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.92),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                  spreadRadius: -2,
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 4,
                  height: 18,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  _weekLabel,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoftBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${widget.items.length}次',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  '平均 ${(_avgAccuracy).toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textGrey.withOpacity(0.8),
                  ),
                ),
                const SizedBox(width: 8),
                AnimatedRotation(
                  turns: _expanded ? 0.5 : 0,
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOut,
                  child: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 20,
                    color: AppColors.textGrey.withOpacity(0.6),
                  ),
                ),
              ],
            ),
          ),
        ),
        // 月份下的考试记录
        AnimatedCrossFade(
          firstChild: _buildItemsList(),
          secondChild: const SizedBox.shrink(),
          crossFadeState: _expanded
              ? CrossFadeState.showFirst
              : CrossFadeState.showSecond,
          duration: const Duration(milliseconds: 250),
          sizeCurve: Curves.easeOut,
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildItemsList() {
    return Column(
      children: widget.items.asMap().entries.map((e) {
        final index = e.key;
        final result = e.value;
        final isLast = index == widget.items.length - 1;
        final color = _getSubjectColor(result.subjectId);

        return _TimelineItem(
          result: result,
          color: color,
          subjectName: _getSubjectName(result.subjectId),
          isLast: isLast,
        );
      }).toList(),
    );
  }

  Color _getSubjectColor(String? subjectId) {
    final subject = ExamSubject.defaults.firstWhere(
      (s) => s.id == subjectId,
      orElse: () => const ExamSubject(
          id: '', name: '', icon: Icons.school, color: AppColors.primary),
    );
    return subject.color;
  }

  String _getSubjectName(String? subjectId) {
    final subject = ExamSubject.defaults.firstWhere(
      (s) => s.id == subjectId,
      orElse: () => const ExamSubject(
          id: '', name: '未知学科', icon: Icons.school, color: AppColors.primary),
    );
    return subject.name;
  }
}

/// 单个考试记录项（精简设计）
class _TimelineItem extends StatefulWidget {
  final ExamResult result;
  final Color color;
  final String subjectName;
  final bool isLast;

  const _TimelineItem({
    required this.result,
    required this.color,
    required this.subjectName,
    required this.isLast,
  });

  @override
  State<_TimelineItem> createState() => _TimelineItemState();
}

class _TimelineItemState extends State<_TimelineItem> {
  bool _pressed = false;

  String get _dayLabel {
    final d = widget.result.startedAt;
    return '${d.month}月${d.day}日';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        context.push('/exam/result/${widget.result.resultId}');
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        child: Container(
          margin: EdgeInsets.only(
            left: 12,
            bottom: widget.isLast ? 0 : 8,
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 左侧时间轴
                _buildTimelineLine(),
                const SizedBox(width: 12),
                // 内容卡片
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.92),
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: widget.color.withOpacity(0.05),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                          spreadRadius: -2,
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // 学科图标 + 名称
                            Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: widget.color.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                widget.subjectName.isNotEmpty
                                    ? widget.subjectName.substring(0, 1)
                                    : '',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: widget.color,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              widget.subjectName,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: widget.color,
                              ),
                            ),
                            const Spacer(),
                            // 正确率（最突出）
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: _accuracyBgColor,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '${widget.result.accuracy.toStringAsFixed(1)}%',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: _accuracyTextColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        // 试卷标题
                        Text(
                          widget.result.paperTitle ?? '未知试卷',
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textDark,
                            height: 1.3,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 10),
                        // 底部信息行
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_today_outlined,
                              size: 12,
                              color: AppColors.textGrey.withOpacity(0.6),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _dayLabel,
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.textGrey.withOpacity(0.7),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Icon(
                              Icons.scoreboard_outlined,
                              size: 12,
                              color: AppColors.textGrey.withOpacity(0.6),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${widget.result.score}/${widget.result.totalScore}分',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.textGrey.withOpacity(0.7),
                              ),
                            ),
                            const Spacer(),
                            // 星级
                            Row(
                              children: List.generate(3, (i) {
                                return Icon(
                                  Icons.star_rounded,
                                  size: 14,
                                  color: i < widget.result.starCount
                                      ? AppColors.warning
                                      : AppColors.greyBorder.withOpacity(0.5),
                                );
                              }),
                            ),
                          ],
                        ),
                      ],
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

  Widget _buildTimelineLine() {
    return Column(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: widget.color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(
                color: widget.color.withOpacity(0.3),
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
        ),
        if (!widget.isLast)
          Expanded(
            child: Container(
              width: 2,
              margin: const EdgeInsets.only(top: 2),
              color: widget.color.withOpacity(0.15),
            ),
          ),
      ],
    );
  }

  Color get _accuracyBgColor {
    final a = widget.result.accuracy;
    if (a >= 80) return const Color(0xFFE8F5E9);
    if (a >= 60) return const Color(0xFFFFF3E0);
    return const Color(0xFFFFEBEE);
  }

  Color get _accuracyTextColor {
    final a = widget.result.accuracy;
    if (a >= 80) return const Color(0xFF2E7D32);
    if (a >= 60) return const Color(0xFFEF6C00);
    return const Color(0xFFC62828);
  }
}
