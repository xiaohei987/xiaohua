class ExamPaper {
  final String paperId;
  final String subjectId;
  final String gradeId;
  final String semester;
  final int paperType;
  final String title;
  final String sourcePdf;
  final String? description;
  final int totalQuestions;
  final int totalScore;
  final int timeLimit;
  final int difficulty;
  final int status;
  final String? region;
  final String? year;

  const ExamPaper({
    required this.paperId,
    required this.subjectId,
    required this.gradeId,
    required this.semester,
    this.paperType = 1,
    required this.title,
    required this.sourcePdf,
    this.description,
    this.totalQuestions = 0,
    this.totalScore = 100,
    this.timeLimit = 60,
    this.difficulty = 2,
    this.status = 1,
    this.region,
    this.year,
  });

  factory ExamPaper.fromJson(Map<String, dynamic> json) {
    return ExamPaper(
      paperId: json['paperId'] as String,
      subjectId: json['subjectId'] as String,
      gradeId: json['gradeId'] as String,
      semester: json['semester'] as String,
      paperType: json['paperType'] as int? ?? 1,
      title: json['title'] as String,
      sourcePdf: json['sourcePdf'] as String,
      description: json['description'] as String?,
      totalQuestions: json['totalQuestions'] as int? ?? 0,
      totalScore: json['totalScore'] as int? ?? 100,
      timeLimit: json['timeLimit'] as int? ?? 60,
      difficulty: json['difficulty'] as int? ?? 2,
      status: json['status'] as int? ?? 1,
      region: json['region'] as String?,
      year: json['year'] as String?,
    );
  }

  String get difficultyLabel {
    switch (difficulty) {
      case 1: return '简单';
      case 2: return '中等';
      case 3: return '较难';
      case 4: return '困难';
      case 5: return '极难';
      default: return '中等';
    }
  }

  String get gradeLabel {
    switch (gradeId) {
      case '7': return '七年级';
      case '8': return '八年级';
      case '9': return '九年级';
      default: return gradeId;
    }
  }

  String get paperTypeLabel {
    switch (paperType) {
      case 1: return '固定试卷';
      case 2: return 'AI题库';
      case 3: return '网络真题';
      default: return '试卷';
    }
  }

  /// 从标题中解析年份（如 "2024年北京中考语文试卷" → "2024"）
  String? get parsedYear {
    if (year != null && year!.isNotEmpty) return year;
    final match = RegExp(r'(20\d{2})').firstMatch(title);
    return match?.group(1);
  }

  /// 从标题中解析地区（如 "2024年北京中考语文试卷" → "北京"）
  String? get parsedRegion {
    if (region != null && region!.isNotEmpty) return region;
    final regions = ['北京', '上海', '广东', '江苏', '浙江', '山东', '人教版', '部编版', '全国'];
    for (final r in regions) {
      if (title.contains(r)) return r;
    }
    return null;
  }
}
