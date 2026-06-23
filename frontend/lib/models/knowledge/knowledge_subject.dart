class KnowledgeSubject {
  final String subjectId;
  final String subjectName;
  final String? subjectColor;
  final bool isAvailable;
  final int sortOrder;

  KnowledgeSubject({
    required this.subjectId,
    required this.subjectName,
    this.subjectColor,
    required this.isAvailable,
    required this.sortOrder,
  });

  factory KnowledgeSubject.fromJson(Map<String, dynamic> json) {
    return KnowledgeSubject(
      subjectId: json['subjectId'] as String,
      subjectName: json['subjectName'] as String,
      subjectColor: json['subjectColor'] as String?,
      isAvailable: json['isAvailable'] == true || json['isAvailable'] == 1 || json['isAvailable'] == '1',
      sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'subjectId': subjectId,
      'subjectName': subjectName,
      'subjectColor': subjectColor,
      'isAvailable': isAvailable,
      'sortOrder': sortOrder,
    };
  }
}
