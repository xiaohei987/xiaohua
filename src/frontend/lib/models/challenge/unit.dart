import 'lesson.dart';

class Unit {
  final String id;
  final String name;
  final int order;
  final List<Lesson> lessons;

  const Unit({
    required this.id,
    required this.name,
    required this.order,
    required this.lessons,
  });

  factory Unit.fromJson(Map<String, dynamic> json) {
    final lessonsJson = json['lessons'] as List<dynamic>?;
    return Unit(
      id: json['unitId'] as String,
      name: json['name'] as String,
      order: json['unitOrder'] as int,
      lessons: lessonsJson != null
          ? lessonsJson
              .map((e) => Lesson.fromJson(e as Map<String, dynamic>))
              .toList()
          : [],
    );
  }
}
