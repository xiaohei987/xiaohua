import 'package:flutter/material.dart';

import '../../../config/app_colors.dart';
import '../../../models/exam/exam_result.dart';

/// 学期总览统计卡片（2x2 Bento Grid 布局）
class AnalyticsSummaryCards extends StatelessWidget {
  final List<ExamResult> history;
  const AnalyticsSummaryCards({super.key, required this.history});

  @override
  Widget build(BuildContext context) {
    if (history.isEmpty) return const SizedBox.shrink();

    final count = history.length;
    final avgAccuracy =
        history.map((e) => e.accuracy).reduce((a, b) => a + b) / count;
    final maxAccuracy =
        history.map((e) => e.accuracy).reduce((a, b) => a > b ? a : b);
    final improvement = history.first.accuracy - history.last.accuracy;

    final stats = [
      _StatData('考试次数', count.toString(), AppColors.primary,
          Icons.assignment_turned_in_rounded),
      _StatData('平均正确率', '${avgAccuracy.toStringAsFixed(1)}%',
          AppColors.subjectMath, Icons.trending_up_rounded),
      _StatData('最高正确率', '${maxAccuracy.toStringAsFixed(1)}%',
          AppColors.subjectHistory, Icons.emoji_events_rounded),
      _StatData(
          '进步幅度',
          '${improvement >= 0 ? '+' : ''}${improvement.toStringAsFixed(1)}%',
          improvement >= 0 ? AppColors.success : AppColors.error,
          Icons.speed_rounded),
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.45,
      children: stats.map((s) => _StatCard(data: s)).toList(),
    );
  }
}

class _StatData {
  final String label;
  final String value;
  final Color color;
  final IconData icon;
  const _StatData(this.label, this.value, this.color, this.icon);
}

class _StatCard extends StatefulWidget {
  final _StatData data;
  const _StatCard({required this.data});

  @override
  State<_StatCard> createState() => _StatCardState();
}

class _StatCardState extends State<_StatCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.92),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: widget.data.color.withOpacity(0.08),
                blurRadius: 20,
                offset: const Offset(0, 8),
                spreadRadius: -4,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: widget.data.color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(widget.data.icon, size: 20, color: widget.data.color),
              ),
              const Spacer(),
              Text(
                widget.data.value,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: widget.data.color,
                  letterSpacing: 0.3,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                widget.data.label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textGrey,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
