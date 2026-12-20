import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'api_client.dart';

/// 进度同步服务：从后端拉取进度写入本地，或将本地进度上报后端。
class ProgressSyncService {
  ProgressSyncService._();
  static final ProgressSyncService I = ProgressSyncService._();

  /// 从后端拉取全部进度，写入 SharedPreferences。
  /// 闯关：quiz.result.{lessonId}
  /// 古诗：poem.{type}.{poemId}
  /// 知识点：knowledge.{type}.{pointId}
  Future<void> syncFromServer() async {
    try {
      final response = await ApiClient.I.dio.get('/progress/sync');
      final data = response.data['data'] as Map<String, dynamic>;
      final sp = await SharedPreferences.getInstance();

      // 闯关进度
      final lessons = data['lessons'] as List<dynamic>? ?? [];
      for (final item in lessons) {
        final m = item as Map<String, dynamic>;
        final lessonId = m['lessonId'] as String;
        final accuracy = (m['accuracy'] as num?)?.toDouble() ?? 0.0;
        // 仅在本地没有记录时写入，避免覆盖更详细的本地数据
        final existing = sp.getString('quiz.result.$lessonId');
        if (existing == null) {
          final correctCount = (accuracy * 100).round();
          sp.setString('quiz.result.$lessonId', jsonEncode({
            'lessonId': lessonId,
            'totalQuestions': 100,
            'correctCount': correctCount,
            'totalScore': 100,
            'earnedScore': correctCount,
            'completedAt': DateTime.now().toIso8601String(),
            'answers': <String, String>{},
            'questionCorrect': List.filled(100, false)
              ..fillRange(0, correctCount, true),
          }));
        }
      }

      // 古诗进度
      final poems = data['poems'] as List<dynamic>? ?? [];
      for (final item in poems) {
        final m = item as Map<String, dynamic>;
        final poemId = m['poemId'] as String;
        final type = m['type'] as String;
        final accuracy = (m['accuracy'] as num?)?.toDouble() ?? 0.0;
        final key = 'poem.$type.$poemId';
        if (sp.getString(key) == null) {
          sp.setString(key, jsonEncode({'accuracy': accuracy}));
        }
      }

      // 知识点进度
      // 后端 mode = "select"/"random"(背诵) 或 "dictation"(默写)
      // 前端 key = "knowledge.recite.{pointId}" 或 "knowledge.dictation.{pointId}"
      final knowledgePoints = data['knowledgePoints'] as List<dynamic>? ?? [];
      for (final item in knowledgePoints) {
        final m = item as Map<String, dynamic>;
        final pointId = m['pointId'] as String;
        final mode = m['mode'] as String;
        final accuracy = (m['accuracy'] as num?)?.toDouble() ?? 0.0;
        final type = mode == 'dictation' ? 'dictation' : 'recite';
        final key = 'knowledge.$type.$pointId';
        if (sp.getString(key) == null) {
          sp.setString(key, jsonEncode({'accuracy': accuracy}));
        }
      }
    } catch (_) {
      // 同步失败静默处理，不影响正常使用
    }
  }

  /// 上报古诗进度到后端
  Future<void> savePoemProgress(String poemId, String type, double accuracy) async {
    try {
      await ApiClient.I.dio.post('/progress/poem', data: {
        'poemId': poemId,
        'type': type,
        'accuracy': accuracy,
      });
    } catch (_) {}
  }
}
