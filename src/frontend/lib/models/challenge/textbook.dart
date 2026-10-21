import 'unit.dart';

class Textbook {
  final String id;
  final String name;
  final String gradeId;
  final String subjectId;
  final String publisher;
  final String semester;
  final List<Unit> units;
  final int? _apiLessonCount;

  const Textbook({
    required this.id,
    required this.name,
    required this.gradeId,
    required this.subjectId,
    required this.publisher,
    required this.semester,
    required this.units,
    int? apiLessonCount,
  }) : _apiLessonCount = apiLessonCount;

  int get lessonCount {
    if (_apiLessonCount != null) return _apiLessonCount;
    int count = 0;
    for (final unit in units) {
      count += unit.lessons.length;
    }
    return count;
  }

  factory Textbook.fromJson(Map<String, dynamic> json) {
    final unitsJson = json['units'] as List<dynamic>?;
    return Textbook(
      id: json['bookId'] as String,
      name: json['name'] as String,
      gradeId: json['gradeId'] as String,
      subjectId: json['subjectId'] as String,
      publisher: json['publisher'] as String? ?? '',
      semester: json['semester'] as String? ?? '',
      units: unitsJson != null
          ? unitsJson
              .map((e) => Unit.fromJson(e as Map<String, dynamic>))
              .toList()
          : [],
      apiLessonCount: json['lessonCount'] as int?,
    );
  }

  Textbook copyWith({
    String? id,
    String? name,
    String? gradeId,
    String? subjectId,
    String? publisher,
    String? semester,
    List<Unit>? units,
  }) {
    return Textbook(
      id: id ?? this.id,
      name: name ?? this.name,
      gradeId: gradeId ?? this.gradeId,
      subjectId: subjectId ?? this.subjectId,
      publisher: publisher ?? this.publisher,
      semester: semester ?? this.semester,
      units: units ?? this.units,
      apiLessonCount: _apiLessonCount,
    );
  }
}
