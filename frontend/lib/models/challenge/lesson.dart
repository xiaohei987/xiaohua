import 'question.dart';

enum LessonType {
  modern,
  classical,
  math,
  history,
  politics,
  biology,
  geography,
}

class Lesson {
  final String id;
  final String title;
  final String author;
  final LessonType type;
  final String unitId;
  final String bookId;
  final String? description;
  final String? content;
  final List<Question> questions;

  const Lesson({
    required this.id,
    required this.title,
    required this.author,
    required this.type,
    required this.unitId,
    required this.bookId,
    this.description,
    this.content,
    required this.questions,
  });

  String get typeLabel {
    switch (type) {
      case LessonType.modern:
        return '现代文';
      case LessonType.classical:
        return '古诗文';
      case LessonType.math:
        return '数学';
      case LessonType.history:
        return '历史';
      case LessonType.politics:
        return '政治';
      case LessonType.biology:
        return '生物';
      case LessonType.geography:
        return '地理';
    }
  }

  factory Lesson.fromJson(Map<String, dynamic> json) {
    final lessonType = json['lessonType'] as int;
    LessonType type;
    if (lessonType == 1) {
      type = LessonType.modern;
    } else if (lessonType == 3) {
      type = LessonType.math;
    } else if (lessonType == 4) {
      type = LessonType.history;
    } else if (lessonType == 5) {
      type = LessonType.politics;
    } else if (lessonType == 6) {
      type = LessonType.biology;
    } else if (lessonType == 7) {
      type = LessonType.geography;
    } else {
      type = LessonType.classical;
    }
    return Lesson(
      id: json['lessonId'] as String,
      title: json['title'] as String,
      author: json['author'] as String? ?? '',
      type: type,
      unitId: json['unitId'] as String,
      bookId: json['bookId'] as String,
      description: json['description'] as String?,
      content: json['content'] as String?,
      questions: [],
    );
  }
}
