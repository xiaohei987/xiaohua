class KnowledgeBook {
  final String bookId;
  final String subjectId;
  final String gradeId;
  final String semester;
  final String title;
  final int totalPoints;

  KnowledgeBook({
    required this.bookId,
    required this.subjectId,
    required this.gradeId,
    required this.semester,
    required this.title,
    required this.totalPoints,
  });

  factory KnowledgeBook.fromJson(Map<String, dynamic> json) {
    return KnowledgeBook(
      bookId: json['bookId'] as String,
      subjectId: json['subjectId'] as String,
      gradeId: json['gradeId'] as String,
      semester: json['semester'] as String,
      title: json['title'] as String,
      totalPoints: (json['totalPoints'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bookId': bookId,
      'subjectId': subjectId,
      'gradeId': gradeId,
      'semester': semester,
      'title': title,
      'totalPoints': totalPoints,
    };
  }
}
