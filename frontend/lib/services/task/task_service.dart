import 'dart:async';

import '../../models/task/task.dart';
import '../api_client.dart';

/// 任务系统后端 API 调用
class TaskService {
  TaskService._();
  static final TaskService I = TaskService._();

  /// 获取今日任务列表
  Future<Map<String, dynamic>> getTodayTasks() async {
    final response = await ApiClient.I.dio.get('/tasks/today');
    return response.data['data'] as Map<String, dynamic>;
  }

  /// 上报任务进度事件
  Future<void> reportEvent(TaskProgressEvent event) async {
    await ApiClient.I.dio.post('/tasks/report', data: event.toJson());
  }
}

/// 任务进度事件
class TaskProgressEvent {
  final String eventType;
  final int value;
  final String? refType;
  final String? refId;
  final String? subjectId;
  final bool? isCorrect;
  final double? accuracy;

  TaskProgressEvent({
    required this.eventType,
    this.value = 1,
    this.refType,
    this.refId,
    this.subjectId,
    this.isCorrect,
    this.accuracy,
  });

  Map<String, dynamic> toJson() {
    final isCorrect = this.isCorrect;
    return {
      'eventType': eventType,
      'value': value,
      if (refType != null) 'refType': refType,
      if (refId != null) 'refId': refId,
      if (subjectId != null) 'subjectId': subjectId,
      if (isCorrect != null) 'isCorrect': isCorrect ? 1 : 0,
      if (accuracy != null) 'accuracy': accuracy,
    };
  }
}
