import 'package:flutter_test/flutter_test.dart';
import 'package:xiaohua_class/models/task/task.dart';

void main() {
  test('每日任务解析槽位和可用状态', () {
    final task = Task.fromJson({
      'taskId': 'ut-1',
      'taskType': 'lesson_learning',
      'taskName': '今日课文',
      'description': '完成一次语文或数学课文练习',
      'category': 1,
      'slot': 'mainline',
      'slotName': '主线学习',
      'isAvailable': true,
      'isFallback': false,
      'currentValue': 0,
      'targetValue': 1,
      'status': 0,
    });

    expect(task.slot, 'mainline');
    expect(task.slotName, '主线学习');
    expect(task.isAvailable, isTrue);
    expect(task.isFallback, isFalse);
    expect(task.progressText, '0/1');
  });

  test('新任务类型显示正确的进度文本', () {
    final task = Task.fromJson({
      'taskId': 'ut-3',
      'taskType': 'focus_session',
      'taskName': '专注时段',
      'description': '累计专注学习达到15分钟',
      'category': 1,
      'slot': 'review',
      'slotName': '复盘成长',
      'isAvailable': true,
      'currentValue': 300,
      'targetValue': 900,
      'status': 1,
    });

    expect(task.progressText, '5/15 分钟');
    expect(task.progressRatio, closeTo(1 / 3, 0.001));
  });

  test('免做槽位不会被当作可完成任务', () {
    final task = Task.fromJson({
      'taskId': 'ut-2',
      'taskType': 'daily_unavailable',
      'taskName': '主线学习',
      'description': '今日无需完成',
      'category': 1,
      'slot': 'mainline',
      'slotName': '主线学习',
      'isAvailable': false,
      'targetValue': 0,
      'status': 0,
    });

    expect(task.isAvailable, isFalse);
    expect(task.progressText, '今日无需完成');
  });

  test('每周试炼解析科目、日期和独立奖励', () {
    final task = Task.fromJson({
      'taskId': 'weekly-1',
      'taskType': 'weekly_exam',
      'taskName': '每周试炼',
      'description': '完成一次数学科目试炼',
      'category': 2,
      'subjectId': 'math',
      'subjectName': '数学',
      'weekStart': '2026-08-10',
      'weekEnd': '2026-08-16',
      'isAvailable': true,
      'isLocked': false,
      'rewardCoins': 10,
      'currentValue': 0,
      'targetValue': 1,
      'status': 0,
    });

    expect(task.category, TaskCategory.weekly);
    expect(task.subjectId, 'math');
    expect(task.subjectName, '数学');
    expect(task.rewardCoins, 10);
    expect(task.weekStart, DateTime(2026, 8, 10));
    expect(task.weekEnd, DateTime(2026, 8, 16));
  });
}
