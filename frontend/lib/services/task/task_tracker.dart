import 'dart:async';

import 'task_service.dart';

/// 任务进度追踪器 — 全局单例
///
/// 各模块在完成学习动作后调用此类上报进度。
/// 支持本地缓存，网络异常时暂存，下次联网批量上报。
class TaskTracker {
  TaskTracker._();
  static final TaskTracker I = TaskTracker._();

  final List<TaskProgressEvent> _pendingEvents = [];
  Future<void> Function()? flushStudyTime;
  Future<void> _reports = Future<void>.value();

  /// 学习闯关完成
  void onChallengeComplete(
    String lessonId,
    int correctCount,
    int totalQuestions,
    double accuracy, {
    String? subjectId,
  }) {
    final pct = _toPercent(accuracy);
    _report(TaskProgressEvent(
      eventType: 'challenge_complete',
      refType: 'lesson_id',
      refId: lessonId,
      value: 1,
      isCorrect: correctCount == totalQuestions,
      accuracy: pct,
      subjectId: subjectId,
    ));
    // 同时上报答题数
    _report(TaskProgressEvent(
      eventType: 'question_answer',
      value: correctCount,
      isCorrect: true,
    ));
  }

  /// 无测验先导视频看完后，仅推进对应学科的每日主线任务。
  void onIntroVideoComplete(String videoId, String subjectId) {
    _report(TaskProgressEvent(
      eventType: 'challenge_complete',
      refType: 'lesson_id',
      refId: videoId,
      value: 1,
      isCorrect: true,
      accuracy: 100,
      subjectId: subjectId,
    ));
  }

  /// 针对练习完成（古诗默写/数学计算）。[subjectId] 为练习所属科目（知识点练习上报，
  /// 供"随机知识点任务"科目绑定判定；古诗/数学等不传则不约束）
  void onPracticeComplete(
    String practiceType,
    int correctCount,
    int totalQuestions,
    double accuracy, {
    String? subjectId,
  }) {
    final pct = _toPercent(accuracy);
    _report(TaskProgressEvent(
      eventType: 'practice_complete',
      refType: 'practice_type',
      refId: practiceType,
      value: 1,
      accuracy: pct,
      subjectId: subjectId,
    ));
    if (!_isEbbinghausPractice(practiceType)) {
      // 艾宾浩斯任务完全独立，不推进每日任务的答题进度。
      _report(TaskProgressEvent(
        eventType: 'question_answer',
        value: correctCount,
        isCorrect: true,
      ));
    }
  }

  /// 考试完成
  void onExamComplete(
    String resultId,
    String subjectId,
    int correctCount,
    int totalQuestions,
  ) {
    _report(TaskProgressEvent(
      eventType: 'exam_complete',
      refType: 'exam_result_id',
      refId: resultId,
      value: 1,
      subjectId: subjectId,
    ));
  }

  /// AI老师提问
  void onAiChat() {
    _report(TaskProgressEvent(
      eventType: 'ai_chat',
      value: 1,
    ));
  }

  /// 随机古诗完成（type = 'recite' | 'dictation'）
  void onPoemRandom(String type, double accuracy) {
    _report(TaskProgressEvent(
      eventType: 'poem_random',
      refId: type,
      value: 1,
      accuracy: _toPercent(accuracy),
    ));
  }

  /// 随机知识点复习完成（type = 'recite' | 'dictation'）。
  /// [subjectId] 为所练知识点的科目，供"随机知识点任务"科目绑定判定
  void onKnowledgeRandomComplete(String type, double accuracy, {String? subjectId}) {
    _report(TaskProgressEvent(
      eventType: 'knowledge_random',
      refId: type,
      value: 1,
      accuracy: _toPercent(accuracy),
      subjectId: subjectId,
    ));
  }

  /// 错题训练完成
  void onWrongQuestionTrainingComplete() {
    _report(TaskProgressEvent(
      eventType: 'wrong_question_training_complete',
      value: 1,
    ));
  }

  bool _isEbbinghausPractice(String practiceType) {
    return practiceType == 'knowledge_recite' ||
        practiceType == 'knowledge_dictation';
  }

  /// 学习时长
  Future<void> onStudyTime(int seconds) async {
    if (seconds <= 0) return;
    await _report(TaskProgressEvent(
      eventType: 'study_time',
      value: seconds,
    ));
  }

  double _toPercent(double ratio) => (ratio * 100).clamp(0.0, 100.0);

  Future<void> _report(TaskProgressEvent event) {
    _reports = _reports.then((_) async {
      try {
        await TaskService.I.reportEvent(event);
      } catch (_) {
        // 离线期间事件持续累积（学习时长每分钟一条），封顶防止内存无限增长，
        // 超出后丢弃最旧的事件。
        if (_pendingEvents.length >= 200) {
          _pendingEvents.removeAt(0);
        }
        _pendingEvents.add(event);
      }
    });
    return _reports;
  }

  /// 批量重试上报积压事件
  Future<void> flushPending() async {
    await _reports;
    while (_pendingEvents.isNotEmpty) {
      final event = _pendingEvents.removeAt(0);
      try {
        await TaskService.I.reportEvent(event);
      } catch (e) {
        _pendingEvents.insert(0, event);
        break;
      }
    }
  }
}
