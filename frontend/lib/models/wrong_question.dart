class WrongQuestion {
  final int id;
  final int userId;
  final String subjectId;
  final String sourceType;
  final String? sourceId;
  final String? questionContent;
  final String? correctAnswer;
  final String? userAnswer;
  final String? knowledgePoint;
  final DateTime createdAt;

  WrongQuestion({
    required this.id,
    required this.userId,
    required this.subjectId,
    required this.sourceType,
    this.sourceId,
    this.questionContent,
    this.correctAnswer,
    this.userAnswer,
    this.knowledgePoint,
    required this.createdAt,
  });

  factory WrongQuestion.fromJson(Map<String, dynamic> json) {
    return WrongQuestion(
      id: (json['id'] as num).toInt(),
      userId: (json['userId'] as num).toInt(),
      subjectId: json['subjectId'] as String,
      sourceType: json['sourceType'] as String,
      sourceId: json['sourceId'] as String?,
      questionContent: json['questionContent'] as String?,
      correctAnswer: json['correctAnswer'] as String?,
      userAnswer: json['userAnswer'] as String?,
      knowledgePoint: json['knowledgePoint'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
