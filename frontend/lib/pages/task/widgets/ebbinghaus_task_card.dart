import 'package:flutter/material.dart';

import '../../../config/app_colors.dart';
import '../../../models/task/ebbinghaus_task.dart';

class EbbinghausTaskCard extends StatelessWidget {
  final EbbinghausTask task;
  final VoidCallback? onTap;

  const EbbinghausTaskCard({
    super.key,
    required this.task,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final accent = _accentColor(task.subjectId);
    final icon = _subjectIcon(task.subjectId);
    final progress = task.totalToday == 0
        ? 1.0
        : (task.doneCount / task.totalToday).clamp(0.0, 1.0);

    return Semantics(
      button: onTap != null && !task.completed,
      enabled: onTap != null && !task.completed,
      label:
          '${task.subjectName}艾宾浩斯任务，${task.completed ? '今日已完成' : '剩余${task.remainingCount}项'}',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: task.completed ? null : onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: task.completed
                  ? accent.withOpacity(0.07)
                  : Colors.white.withOpacity(0.94),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: task.completed
                    ? accent.withOpacity(0.22)
                    : Colors.white.withOpacity(0.8),
              ),
              boxShadow: [
                BoxShadow(
                  color: accent.withOpacity(task.completed ? 0.08 : 0.14),
                  blurRadius: 18,
                  offset: const Offset(0, 7),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: accent.withOpacity(0.13),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    task.completed ? Icons.check_rounded : icon,
                    color: accent,
                    size: 27,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              task.subjectName,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textDark,
                              ),
                            ),
                          ),
                          Text(
                            '+${task.rewardCoins} 金币',
                            style: TextStyle(
                              color:
                                  task.completed ? AppColors.success : accent,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 7),
                      Wrap(
                        spacing: 12,
                        runSpacing: 4,
                        children: [
                          _CountLabel(
                            icon: Icons.fiber_new_rounded,
                            text: '新学 ${task.newCount}',
                            color: accent,
                          ),
                          _CountLabel(
                            icon: Icons.refresh_rounded,
                            text: '复习 ${task.reviewCount}',
                            color: AppColors.secondary,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 6,
                          backgroundColor: AppColors.greyLight,
                          valueColor: AlwaysStoppedAnimation(
                            task.completed ? AppColors.success : accent,
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        task.completed
                            ? '今日计划已完成 · 已毕业 ${task.graduated}/${task.knowledgeTotal}'
                            : '已完成 ${task.doneCount}/${task.totalToday} · 剩余 ${task.remainingCount} 项',
                        style: const TextStyle(
                          color: AppColors.textGrey,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!task.completed) ...[
                  const SizedBox(width: 8),
                  Icon(Icons.chevron_right_rounded, color: accent, size: 24),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _accentColor(String subjectId) {
    switch (subjectId) {
      case 'history':
        return const Color(0xFFB65C3A);
      case 'geography':
        return const Color(0xFF2196F3);
      case 'biology':
        return const Color(0xFF2E7D32);
      case 'politics':
        return const Color(0xFF9C27B0);
      default:
        return AppColors.primary;
    }
  }

  IconData _subjectIcon(String subjectId) {
    switch (subjectId) {
      case 'history':
        return Icons.account_balance_rounded;
      case 'geography':
        return Icons.public_rounded;
      case 'biology':
        return Icons.eco_rounded;
      case 'politics':
        return Icons.policy_rounded;
      default:
        return Icons.menu_book_rounded;
    }
  }
}

class _CountLabel extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const _CountLabel({
    required this.icon,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
