import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xiaohua_class/models/challenge/quiz_result.dart';
import 'package:xiaohua_class/services/challenge/quiz_storage.dart';

QuizResult _result(String lessonId, double accuracy, {bool? passed}) {
  const total = 10;
  final correct = (accuracy * total).round();
  return QuizResult(
    lessonId: lessonId,
    totalQuestions: total,
    correctCount: correct,
    totalScore: total * 10,
    earnedScore: correct * 10,
    completedAt: DateTime(2026, 8, 1),
    answers: {},
    questionCorrect: List.filled(total, false),
    passed: passed,
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('passed=true 的记录进入通关集合', () async {
    await QuizStorage.I.saveResult(_result('mv001', 0.7, passed: true));
    final passed = await QuizStorage.I.getPassedLessonIds();
    expect(passed, contains('mv001'));
  });

  test('passed=false 的记录不进入通关集合', () async {
    await QuizStorage.I.saveResult(_result('mv001', 0.6, passed: false));
    final passed = await QuizStorage.I.getPassedLessonIds();
    expect(passed, isNot(contains('mv001')));
  });

  test('旧记录（无 passed 字段）按 accuracy>=0.5 兼容', () async {
    await QuizStorage.I.saveResult(_result('mv002', 0.6));
    final passed = await QuizStorage.I.getPassedLessonIds();
    expect(passed, contains('mv002'));
  });
}
