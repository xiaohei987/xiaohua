import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../config/app_colors.dart';
import '../../../models/exam/exam_result.dart';
import '../../../models/exam/exam_subject.dart';

/// 学科对比柱状图
class AnalyticsSubjectComparison extends StatelessWidget {
  final List<ExamResult> history;
  const AnalyticsSubjectComparison({super.key, required this.history});

  @override
  Widget build(BuildContext context) {
    if (history.isEmpty) return const SizedBox.shrink();

    // 按学科分组计算平均正确率
    final Map<String, List<ExamResult>> grouped = {};
    for (final result in history) {
      final sid = result.subjectId ?? 'unknown';
      grouped.putIfAbsent(sid, () => []).add(result);
    }

    final subjects = ExamSubject.defaults;
    final barGroups = <BarChartGroupData>[];
    int xIndex = 0;

    for (final subject in subjects) {
      final results = grouped[subject.id] ?? [];
      final avgAccuracy = results.isEmpty
          ? 0.0
          : results.map((e) => e.accuracy).reduce((a, b) => a + b) /
              results.length;

      barGroups.add(
        BarChartGroupData(
          x: xIndex++,
          barRods: [
            BarChartRodData(
              toY: avgAccuracy,
              width: 28,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(8)),
              gradient: results.isEmpty
                  ? null
                  : LinearGradient(
                      colors: [
                        subject.color,
                        subject.color.withOpacity(0.7),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
              color: results.isEmpty ? AppColors.greyDisabled : null,
            ),
          ],
        ),
      );
    }

    return Container(
      height: 260,
      padding: const EdgeInsets.fromLTRB(8, 20, 16, 8),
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
      child: BarChart(
        BarChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 20,
            getDrawingHorizontalLine: (value) {
              return FlLine(
                color: Colors.grey.withOpacity(0.08),
                strokeWidth: 1,
                dashArray: [6, 6],
              );
            },
          ),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 20,
                reservedSize: 40,
                getTitlesWidget: (value, meta) {
                  return Text(
                    '${value.toInt()}%',
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.textGrey,
                    ),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 32,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index < 0 || index >= subjects.length) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      subjects[index].name,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textGrey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );
                },
              ),
            ),
            rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
          maxY: 100,
          barGroups: barGroups,
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              tooltipRoundedRadius: 16,
              getTooltipColor: (group) =>
                  AppColors.textDark.withOpacity(0.92),
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                final subject = subjects[groupIndex];
                return BarTooltipItem(
                  '${subject.name}\n',
                  const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                  children: [
                    TextSpan(
                      text: '${rod.toY.toStringAsFixed(1)}%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
