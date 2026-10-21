import 'question.dart';

/// 由 AI 出题接口预生成的闯关题目，直接注入答题页
class QuizPreset {
  final String title;
  final List<Question> questions;

  /// 真实学科（'math' / 'chinese' / 'english'）。preset 模式下答题页构造的 Lesson.type
  /// 是兜底值（恒为 math），草稿纸显示与错题上报必须以该字段为准，
  /// 否则语文闯关会误显示数学草稿纸、错题误报进数学错题本。
  final String subject;

  const QuizPreset(
      {required this.title, required this.questions, this.subject = 'math'});
}
