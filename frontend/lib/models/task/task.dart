import 'dart:convert';

enum TaskStatus { pending, inProgress, completed }

enum TaskCategory { daily, weekly, limited }

class Task {
  final String taskId;
  final String taskType;
  final String taskName;
  final String description;
  final TaskCategory category;
  final int currentValue;
  final int targetValue;
  final int rewardCoins;
  final TaskStatus status;
  final DateTime? completedAt;
  final Map<String, dynamic>? params;

  Task({
    required this.taskId,
    required this.taskType,
    required this.taskName,
    required this.description,
    required this.category,
    this.currentValue = 0,
    required this.targetValue,
    this.rewardCoins = 4,
    this.status = TaskStatus.pending,
    this.completedAt,
    this.params,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    int categoryInt = (json['category'] as num?)?.toInt() ?? 1;
    TaskCategory cat;
    if (categoryInt == 3) {
      cat = TaskCategory.limited;
    } else if (categoryInt == 2) {
      cat = TaskCategory.weekly;
    } else {
      cat = TaskCategory.daily;
    }

    int statusInt = (json['status'] as num?)?.toInt() ?? 0;
    TaskStatus st;
    if (statusInt == 2) {
      st = TaskStatus.completed;
    } else if (statusInt == 1) {
      st = TaskStatus.inProgress;
    } else {
      st = TaskStatus.pending;
    }

    Map<String, dynamic>? params;
    if (json['paramsJson'] != null) {
      try {
        params = jsonDecode(json['paramsJson'] as String) as Map<String, dynamic>;
      } catch (_) {
        params = null;
      }
    }

    return Task(
      taskId: json['taskId'] as String? ?? json['id']?.toString() ?? '',
      taskType: json['taskType'] as String? ?? '',
      taskName: json['taskName'] as String? ?? '',
      description: json['description'] as String? ?? '',
      category: cat,
      currentValue: (json['currentValue'] as num?)?.toInt() ?? 0,
      targetValue: (json['targetValue'] as num?)?.toInt() ?? 1,
      rewardCoins: (json['rewardCoins'] as num?)?.toInt() ??
          (categoryInt == 2 ? 10 : 4),
      status: st,
      completedAt: json['completedAt'] != null
          ? DateTime.tryParse(json['completedAt'] as String)
          : null,
      params: params,
    );
  }

  double get progressRatio =>
      targetValue > 0 ? (currentValue / targetValue).clamp(0.0, 1.0) : 0.0;

  bool get isCompleted => status == TaskStatus.completed;

  String get progressText {
    switch (taskType) {
      case 'duration':
        final minutes = currentValue ~/ 60;
        final targetMinutes = targetValue ~/ 60;
        return '$minutes/$targetMinutes 分钟';
      case 'accuracy':
        return '最高 $currentValue%';
      default:
        return '$currentValue/$targetValue';
    }
  }

  String get displayDescription {
    return description;
  }
}
