enum QuestionType {
  choice,
  fillBlank,
  shortAnswer,
  recitation,
  calculation,
  trueFalse,
}

class Question {
  final String id;
  final QuestionType type;
  final String content;
  final List<String>? options;
  final String correctAnswer;
  final String? hint;
  final int score;
  final String? explanation;
  final String? previousLine;
  final String? nextLine;
  final bool aiGrading;
  final String? imageUrl;

  const Question({
    required this.id,
    required this.type,
    required this.content,
    this.options,
    required this.correctAnswer,
    this.hint,
    this.score = 10,
    this.explanation,
    this.previousLine,
    this.nextLine,
    this.aiGrading = false,
    this.imageUrl,
  });

  String get typeLabel {
    switch (type) {
      case QuestionType.choice:
        return '选择题';
      case QuestionType.fillBlank:
        return '填空题';
      case QuestionType.shortAnswer:
        return '简答题';
      case QuestionType.recitation:
        return '默写题';
      case QuestionType.calculation:
        return '计算题';
      case QuestionType.trueFalse:
        return '判断题';
    }
  }

  factory Question.fromJson(Map<String, dynamic> json) {
    final typeIndex = (json['questionType'] as int? ?? 1) - 1;
    final qType = (typeIndex >= 0 && typeIndex < QuestionType.values.length)
        ? QuestionType.values[typeIndex]
        : QuestionType.choice;
    return Question(
      id: json['questionId'] as String,
      type: qType,
      content: json['content'] as String,
      options: () {
        if (qType == QuestionType.trueFalse) {
          return ['正确', '错误'];
        }
        List<String>? raw;
        if (json['optionsList'] != null) {
          raw = List<String>.from(json['optionsList'] as List);
        } else if (json['options'] != null) {
          raw = List<String>.from(json['options'] as List);
        }
        if (raw == null) return null;
        final filtered = raw.where((o) => o.trim().isNotEmpty).toList();
        return filtered.isEmpty ? null : filtered;
      }(),
      correctAnswer: () {
        String answer = json['correctAnswer'] as String;
        if (qType == QuestionType.trueFalse) {
          final match = RegExp(r'^[A-Za-z][.．]').firstMatch(answer);
          if (match != null) answer = answer.substring(match.end);
        }
        return answer;
      }(),
      hint: json['hint'] as String?,
      score: json['score'] as int? ?? 10,
      explanation: json['explanation'] as String?,
      previousLine: json['previousLine'] as String?,
      nextLine: json['nextLine'] as String?,
      imageUrl: json['imageUrl'] as String?,
    );
  }
}
