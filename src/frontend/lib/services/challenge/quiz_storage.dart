import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../models/challenge/quiz_result.dart';

class QuizStorage {
  QuizStorage._();
  static final QuizStorage I = QuizStorage._();

  static const String _keyPrefix = 'quiz.result.';

  Future<void> saveResult(QuizResult result) async {
    final sp = await SharedPreferences.getInstance();
    final key = '$_keyPrefix${result.lessonId}';
    await sp.setString(key, jsonEncode(result.toJson()));
  }

  Future<QuizResult?> getResult(String lessonId) async {
    final sp = await SharedPreferences.getInstance();
    final key = '$_keyPrefix$lessonId';
    final json = sp.getString(key);
    if (json == null) return null;
    try {
      return QuizResult.fromJson(jsonDecode(json) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, QuizResult>> getAllResults() async {
    final sp = await SharedPreferences.getInstance();
    final keys = sp.getKeys().where((k) => k.startsWith(_keyPrefix));
    final results = <String, QuizResult>{};
    for (final key in keys) {
      final json = sp.getString(key);
      if (json == null) continue;
      try {
        final result = QuizResult.fromJson(jsonDecode(json) as Map<String, dynamic>);
        results[result.lessonId] = result;
      } catch (_) {
        // ignore invalid data
      }
    }
    return results;
  }

  Future<Set<String>> getCompletedLessonIds() async {
    final results = await getAllResults();
    return results.keys.toSet();
  }

  Future<Set<String>> getPassedLessonIds() async {
    final results = await getAllResults();
    return results.values
        .where((r) => r.passed ?? r.accuracy >= 0.5)
        .map((r) => r.lessonId)
        .toSet();
  }

  Future<void> clearResult(String lessonId) async {
    final sp = await SharedPreferences.getInstance();
    await sp.remove('$_keyPrefix$lessonId');
  }
}
