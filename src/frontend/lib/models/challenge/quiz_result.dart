class QuizResult {
  final String lessonId;
  final int totalQuestions;
  final int correctCount;
  final int totalScore;
  final int earnedScore;
  final DateTime completedAt;
  final Map<String, String> answers;
  final List<bool> questionCorrect;
  final bool? passed;

  QuizResult({
    required this.lessonId,
    required this.totalQuestions,
    required this.correctCount,
    required this.totalScore,
    required this.earnedScore,
    required this.completedAt,
    required this.answers,
    required this.questionCorrect,
    this.passed,
  });

  double get accuracy => totalQuestions > 0 ? correctCount / totalQuestions : 0;

  bool get isPerfect => correctCount == totalQuestions;

  int get starCount {
    if (accuracy >= 1.0) return 3;
    if (accuracy >= 0.6) return 2;
    if (accuracy >= 0.3) return 1;
    return 0;
  }

  Map<String, dynamic> toJson() {
    return {
      'lessonId': lessonId,
      'totalQuestions': totalQuestions,
      'correctCount': correctCount,
      'totalScore': totalScore,
      'earnedScore': earnedScore,
      'completedAt': completedAt.toIso8601String(),
      'answers': answers,
      'questionCorrect': questionCorrect,
      'passed': passed,
    };
  }

  factory QuizResult.fromJson(Map<String, dynamic> json) {
    return QuizResult(
      lessonId: json['lessonId'] as String,
      totalQuestions: json['totalQuestions'] as int,
      correctCount: json['correctCount'] as int,
      totalScore: json['totalScore'] as int,
      earnedScore: json['earnedScore'] as int,
      completedAt: DateTime.parse(json['completedAt'] as String),
      answers: (json['answers'] as Map?)?.cast<String, String>() ?? {},
      questionCorrect: List<bool>.from(json['questionCorrect'] as List),
      passed: json['passed'] as bool?,
    );
  }
}
