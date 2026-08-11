import 'package:flutter/material.dart';

import '../../../config/app_colors.dart';
import '../../../models/task/task.dart';

class WeeklyTaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback? onTap;

  const WeeklyTaskCard({super.key, required this.task, this.onTap});

  @override
  Widget build(BuildContext context) {
    final locked = task.isLocked || !task.isAvailable;
    final completed = task.isCompleted && !locked;
    final accent = _subjectColor(task.subjectId);
    final statusColor = locked
        ? AppColors.textGrey
        : completed
            ? AppColors.success
            : accent;

    return Semantics(
      button: onTap != null,
      enabled: onTap != null,
      label: '每周试炼，${task.subjectName ?? ''}，${locked ? '待解锁' : completed ? '已完成' : task.description}',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            constraints: const BoxConstraints(minHeight: 148),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: locked
                    ? [Colors.white.withOpacity(0.72), Colors.white.withOpacity(0.9)]
                    : [Colors.white, accent.withOpacity(0.08)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: statusColor.withOpacity(0.22)),
              boxShadow: [
                BoxShadow(
                  color: statusColor.withOpacity(0.12),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: locked
                        ? AppColors.greyLight
                        : completed
                            ? AppColors.successBg
                            : accent.withOpacity(0.14),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    locked
                        ? Icons.lock_outline_rounded
                        : completed
                            ? Icons.check_rounded
                            : Icons.emoji_events_rounded,
                    color: statusColor,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _tag('每周试炼', accent),
                          const Spacer(),
                          Text(
                            locked
                                ? '待解锁'
                                : completed
                                    ? '已完成'
                                    : '+${task.rewardCoins} 金币',
                            style: TextStyle(
                              color: statusColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        task.subjectName == null ? '完成任意科目闯关后解锁' : '${task.subjectName}试炼',
                        style: TextStyle(
                          color: locked ? AppColors.textGrey : AppColors.textDark,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _weekLabel(task),
                        style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        task.description,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textGrey,
                          height: 1.35,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (onTap != null && !locked && !completed)
                  const Padding(
                    padding: EdgeInsets.only(left: 8, top: 42),
                    child: Icon(Icons.chevron_right_rounded, size: 24),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tag(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w800)),
    );
  }

  String _weekLabel(Task task) {
    final start = task.weekStart;
    final end = task.weekEnd;
    if (start == null || end == null) return '本周一至周日';
    return '${start.month}月${start.day}日 - ${end.month}月${end.day}日';
  }

  Color _subjectColor(String? subjectId) {
    switch (subjectId) {
      case 'history':
        return AppColors.subjectHistory;
      case 'geography':
        return AppColors.subjectGeography;
      case 'biology':
        return AppColors.subjectBiology;
      case 'politics':
        return AppColors.subjectPolitics;
      case 'math':
        return AppColors.subjectMath;
      default:
        return AppColors.primary;
    }
  }
}
