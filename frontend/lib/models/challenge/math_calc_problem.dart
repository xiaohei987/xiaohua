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
      figure: json['figure'] as Map<String, dynamic>?,
      correctAnswer: json['correctAnswer'] as String,
      explanation: json['explanation'] as String?,
      difficulty: json['difficulty'] as int? ?? 1,
      source: json['source'] as String?,
    );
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
