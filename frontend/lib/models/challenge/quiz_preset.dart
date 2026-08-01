import 'question.dart';

/// 由 AI 出题接口预生成的闯关题目，直接注入答题页
class QuizPreset {
  final String title;
  final List<Question> questions;

  const QuizPreset({required this.title, required this.questions});
}
