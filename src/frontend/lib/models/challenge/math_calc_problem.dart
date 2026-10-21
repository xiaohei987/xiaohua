import 'dart:convert';

class MathCalcProblem {
  final String problemId;
  final String gradeSemester;
  final String problemType;
  final String content;
  final Map<String, dynamic>? figure;
  final String correctAnswer;
  final String? explanation;
  final int difficulty;
  final String? source;

  const MathCalcProblem({
    required this.problemId,
    required this.gradeSemester,
    required this.problemType,
    required this.content,
    this.figure,
    required this.correctAnswer,
    this.explanation,
    this.difficulty = 1,
    this.source,
  });

  factory MathCalcProblem.fromJson(Map<String, dynamic> json) {
    return MathCalcProblem(
      problemId: json['problemId'] as String,
      gradeSemester: json['gradeSemester'] as String? ?? '',
      problemType: json['problemType'] as String? ?? 'calculation',
      content: json['content'] as String,
      figure: _parseFigure(json['figure']),
      correctAnswer: json['correctAnswer'] as String,
      explanation: json['explanation'] as String?,
      difficulty: json['difficulty'] as int? ?? 1,
      source: json['source'] as String?,
    );
  }

  /// The backend stores `figure` as JSON text, while tests and cached payloads
  /// may already contain a decoded map. Invalid optional figure data must not
  /// prevent the question itself from being displayed.
  static Map<String, dynamic>? _parseFigure(dynamic rawFigure) {
    if (rawFigure == null) return null;
    if (rawFigure is Map<String, dynamic>) return rawFigure;
    if (rawFigure is Map) {
      return rawFigure.map((key, value) => MapEntry(key.toString(), value));
    }
    if (rawFigure is! String || rawFigure.trim().isEmpty) return null;

    try {
      final decoded = jsonDecode(rawFigure);
      if (decoded is Map) {
        return decoded.map(
          (key, value) => MapEntry(key.toString(), value),
        );
      }
    } on FormatException {
      // Keep rendering the question when its optional figure is malformed.
    }
    return null;
  }

  Map<String, dynamic> toJson() => {
        'problemId': problemId,
        'gradeSemester': gradeSemester,
        'problemType': problemType,
        'content': content,
        'figure': figure,
        'correctAnswer': correctAnswer,
        'explanation': explanation,
        'difficulty': difficulty,
        'source': source,
      };
}
