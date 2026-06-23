import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../config/app_colors.dart';
import '../../../models/task/task.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback? onTap;

  const TaskCard({super.key, required this.task, this.onTap});

  @override
  Widget build(BuildContext context) {
    final isCompleted = task.isCompleted;
    final progressColor = isCompleted ? AppColors.success : AppColors.primary;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isCompleted
              ? AppColors.successBg.withOpacity(0.5)
              : Colors.white.withOpacity(0.92),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isCompleted
                ? AppColors.success.withOpacity(0.2)
                : Colors.white.withOpacity(0.7),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: progressColor.withOpacity(isCompleted ? 0.08 : 0.12),
              blurRadius: isCompleted ? 12 : 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            // 图标
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: isCompleted
                    ? null
                    : const LinearGradient(
                        colors: [AppColors.primary, AppColors.primaryDark],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                color: isCompleted
                    ? AppColors.success.withOpacity(0.15)
                    : null,
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.center,
              child: Icon(
                isCompleted ? Icons.check_rounded : _getIcon(),
                color: isCompleted ? AppColors.success : Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            // 内容
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.taskName,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: isCompleted ? AppColors.success : AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    task.description,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textGrey,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.monetization_on_rounded,
                        size: 12,
                        color: AppColors.warning,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        '${task.category == TaskCategory.weekly ? 10 : 4} 金币',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.warning,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  if (!isCompleted) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: task.progressRatio,
                              backgroundColor: AppColors.greyLight,
                              valueColor: AlwaysStoppedAnimation(progressColor),
                              minHeight: 6,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          task.progressText,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: progressColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            // 完成标记
            if (isCompleted)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  '已完成',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.success,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  IconData _getIcon() {
    switch (task.taskType) {
      case 'challenge':
        return Icons.school_rounded;
      case 'poem_dictation':
        return Icons.draw_rounded;
      case 'math_calc':
        return Icons.calculate_rounded;
      case 'duration':
        return Icons.timer_rounded;
      case 'accuracy':
        return Icons.emoji_events_rounded;
      case 'random_module':
        return Icons.shuffle_rounded;
      case 'correct_count':
        return Icons.check_circle_rounded;
      case 'ai_chat':
        return Icons.smart_toy_rounded;
      case 'weekly_exam':
        return Icons.assignment_turned_in_rounded;
      case 'wrong_question':
        return Icons.error_outline_rounded;
      case 'poem_recite':
        return Icons.record_voice_over_rounded;
      case 'knowledge_recite':
        return Icons.psychology_rounded;
      case 'knowledge_dictation':
        return Icons.edit_note_rounded;
      default:
        return Icons.star_rounded;
    }
  }
}
