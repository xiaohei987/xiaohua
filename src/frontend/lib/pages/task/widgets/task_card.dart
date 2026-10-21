import 'package:flutter/material.dart';

import '../../../config/app_colors.dart';
import '../../../models/task/task.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback? onTap;

  const TaskCard({super.key, required this.task, this.onTap});

  @override
  Widget build(BuildContext context) {
    final isUnavailable = !task.isAvailable;
    final isCompleted = task.isCompleted && !isUnavailable;
    final accent = _slotColor(task.slot);
    final statusColor = isUnavailable
        ? AppColors.textGrey
        : isCompleted
            ? AppColors.success
            : accent;

    return Semantics(
      button: onTap != null,
      enabled: onTap != null,
      label:
          '${task.slotName}：${task.taskName}，${isUnavailable ? '今日无需完成' : isCompleted ? '已完成' : task.description}',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Container(
            constraints: const BoxConstraints(minHeight: 112),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isUnavailable
                  ? Colors.white.withOpacity(0.68)
                  : isCompleted
                      ? AppColors.successBg.withOpacity(0.72)
                      : Colors.white.withOpacity(0.96),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: isUnavailable
                    ? AppColors.greyLight
                    : statusColor.withOpacity(isCompleted ? 0.24 : 0.15),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: statusColor.withOpacity(isUnavailable ? 0.04 : 0.1),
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
                    gradient: isUnavailable || isCompleted
                        ? null
                        : LinearGradient(
                            colors: [accent, accent.withOpacity(0.72)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                    color: isUnavailable
                        ? AppColors.greyLight
                        : isCompleted
                            ? AppColors.success.withOpacity(0.14)
                            : null,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    isUnavailable
                        ? Icons.event_available_rounded
                        : isCompleted
                            ? Icons.check_rounded
                            : _getIcon(),
                    color: isUnavailable || isCompleted
                        ? statusColor
                        : Colors.white,
                    size: 25,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: accent.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              task.slotName,
                              style: TextStyle(
                                color: accent,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            isUnavailable
                                ? '免做'
                                : isCompleted
                                    ? '已完成'
                                    : '+${task.rewardCoins} 金币',
                            style: TextStyle(
                              color: statusColor,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 7),
                      Text(
                        task.taskName,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: isUnavailable
                              ? AppColors.textGrey
                              : AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 3),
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
                      if (!isUnavailable && !isCompleted) ...[
                        const SizedBox(height: 9),
                        Row(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: task.progressRatio,
                                  backgroundColor: AppColors.greyLight,
                                  valueColor:
                                      AlwaysStoppedAnimation(statusColor),
                                  minHeight: 6,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              task.progressText,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: statusColor,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                if (onTap != null && !isCompleted && !isUnavailable) ...[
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

  Color _slotColor(String slot) {
    switch (slot) {
      case 'mainline':
        return AppColors.primary;
      case 'practice':
        return const Color(0xFF0F9D8A);
      case 'review':
        return const Color(0xFFE68A2E);
      default:
        return AppColors.primary;
    }
  }

  IconData _getIcon() {
    switch (task.taskType) {
      case 'lesson_learning':
      case 'challenge':
        return Icons.school_rounded;
      case 'special_practice':
        return Icons.auto_awesome_rounded;
      case 'mistake_replay':
      case 'wrong_question':
        return Icons.restart_alt_rounded;
      case 'poem_dictation':
        return Icons.edit_note_rounded;
      case 'poem_recite':
        return Icons.record_voice_over_rounded;
      case 'math_calc':
        return Icons.calculate_rounded;
      case 'focus_session':
      case 'duration':
        return Icons.timer_rounded;
      case 'accuracy':
        return Icons.military_tech_rounded;
      case 'correct_count':
        return Icons.check_circle_rounded;
      default:
        return Icons.task_alt_rounded;
    }
  }
}
