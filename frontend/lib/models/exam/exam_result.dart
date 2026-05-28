class ExamResult {
  final String resultId;
  final int userId;
  final String paperId;
  final String? subjectId;
  final String? paperTitle;
  final int score;
  final int totalScore;
  final int correctCount;
  final int totalQuestions;
  final double accuracy;
  final int timeSpent;
  final int status;
  final DateTime startedAt;
  final DateTime? completedAt;
  final int? coinReward;

  ExamResult({
    required this.resultId,
    required this.userId,
    required this.paperId,
    this.subjectId,
    this.paperTitle,
    this.score = 0,
    this.totalScore = 0,
    this.correctCount = 0,
    this.totalQuestions = 0,
    this.accuracy = 0,
    this.timeSpent = 0,
    this.status = 0,
    required this.startedAt,
    this.completedAt,
    this.coinReward,
  });

  factory ExamResult.fromJson(Map<String, dynamic> json) {
    return ExamResult(
      resultId: json['resultId'] as String,
      userId: (json['userId'] as num).toInt(),
      paperId: json['paperId'] as String,
      subjectId: json['subjectId'] as String?,
      paperTitle: json['paperTitle'] as String?,
      score: (json['score'] as num?)?.toInt() ?? 0,
      totalScore: (json['totalScore'] as num?)?.toInt() ?? 0,
      correctCount: (json['correctCount'] as num?)?.toInt() ?? 0,
      totalQuestions: (json['totalQuestions'] as num?)?.toInt() ?? 0,
      accuracy: (json['accuracy'] as num?)?.toDouble() ?? 0,
      timeSpent: (json['timeSpent'] as num?)?.toInt() ?? 0,
      status: (json['status'] as num?)?.toInt() ?? 0,
      startedAt: DateTime.parse(json['startedAt'] as String),
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String)
          : null,
      coinReward: (json['coinReward'] as num?)?.toInt(),
    );
  }

  String get formattedTimeSpent {
    final minutes = timeSpent ~/ 60;
    final seconds = timeSpent % 60;
    if (minutes > 0) {
      return '${minutes}分${seconds}秒';
    }
    return '${seconds}秒';
  }

  int get starCount {
    if (accuracy >= 90) return 3;
    if (accuracy >= 60) return 2;
    if (accuracy >= 30) return 1;
    return 0;
  }
}
