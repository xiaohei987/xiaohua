enum ExamQuestionType {
  choice,
  fillBlank,
  shortAnswer,
  trueFalse,
  calculation,
  material,
  match,
  comprehensive,
}

class ExamQuestion {
  final String questionId;
  final String paperId;
  final ExamQuestionType type;
  final int questionOrder;
  final String content;
  final List<String>? options;
  final String correctAnswer;
  final String? explanation;
  final int score;
  final String? knowledgePoint;
  final bool hasImage;
  final List<String>? imageUrls;
  final String? figureJson;
  final String? svgContent;
  final String? parentId;
  final String? category;
  final String? previousLine;

  const ExamQuestion({
    required this.questionId,
    required this.paperId,
    required this.type,
    required this.questionOrder,
    required this.content,
    this.options,
    required this.correctAnswer,
    this.explanation,
    this.score = 1,
    this.knowledgePoint,
    this.hasImage = false,
    this.imageUrls,
    this.figureJson,
    this.svgContent,
    this.parentId,
    this.category,
    this.previousLine,
  });

  int get questionType {
    switch (type) {
      case ExamQuestionType.choice: return 1;
      case ExamQuestionType.fillBlank: return 2;
      case ExamQuestionType.shortAnswer: return 3;
      case ExamQuestionType.trueFalse: return 4;
      case ExamQuestionType.calculation: return 5;
      case ExamQuestionType.material: return 6;
      case ExamQuestionType.match: return 7;
      case ExamQuestionType.comprehensive: return 8;
    }
  }

  String get typeLabel {
    switch (type) {
      case ExamQuestionType.choice: return '选择题';
      case ExamQuestionType.fillBlank: return '填空题';
      case ExamQuestionType.shortAnswer: return '简答题';
      case ExamQuestionType.trueFalse: return '判断题';
      case ExamQuestionType.calculation: return '计算题';
      case ExamQuestionType.material: return '材料题';
      case ExamQuestionType.match: return '连线题';
      case ExamQuestionType.comprehensive: return '综合题';
    }
  }

  factory ExamQuestion.fromJson(Map<String, dynamic> json) {
    final qType = json['questionType'] as int;
    ExamQuestionType type;
    switch (qType) {
      case 2: type = ExamQuestionType.fillBlank; break;
      case 3: type = ExamQuestionType.shortAnswer; break;
      case 4: type = ExamQuestionType.trueFalse; break;
      case 5: type = ExamQuestionType.calculation; break;
      case 6: type = ExamQuestionType.material; break;
      case 7: type = ExamQuestionType.match; break;
      case 8: type = ExamQuestionType.comprehensive; break;
      default: type = ExamQuestionType.choice;
    }

    List<String>? opts;
    if (json['optionsList'] != null) {
      opts = List<String>.from(json['optionsList'] as List);
    } else if (json['options'] != null && json['options'] is List) {
      opts = List<String>.from(json['options'] as List);
    }
    if (type == ExamQuestionType.trueFalse) {
      opts = ['正确', '错误'];
    }

    List<String>? imgs;
    if (json['imageList'] != null) {
      imgs = List<String>.from(json['imageList'] as List);
    } else if (json['imageUrls'] != null && json['imageUrls'] is List) {
      imgs = List<String>.from(json['imageUrls'] as List);
    }

    return ExamQuestion(
      questionId: json['questionId'] as String,
      paperId: json['paperId'] as String,
      type: type,
      questionOrder: json['questionOrder'] as int? ?? 1,
      content: json['content'] as String,
      options: opts,
      correctAnswer: () {
        String answer = json['correctAnswer'] as String;
        if (type == ExamQuestionType.trueFalse) {
          final match = RegExp(r'^[A-Za-z][.．]').firstMatch(answer);
          if (match != null) answer = answer.substring(match.end);
        }
        return answer;
      }(),
      explanation: json['explanation'] as String?,
      score: json['score'] as int? ?? 1,
      knowledgePoint: json['knowledgePoint'] as String?,
      hasImage: (json['hasImage'] as int? ?? 0) == 1,
      imageUrls: imgs,
      figureJson: json['figure'] as String?,
      svgContent: json['svgContent'] as String?,
      parentId: json['parentId'] as String?,
      category: json['category'] as String?,
      previousLine: json['previousLine'] as String?,
    );
  }
}
