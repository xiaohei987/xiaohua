import 'geography_recite_point.dart';

class GeographyReciteRecordInfo {
  final int stage;
  final int reviewCount;
  final String? dueDate;
  final String status;
  const GeographyReciteRecordInfo({
    required this.stage,
    required this.reviewCount,
    required this.dueDate,
    required this.status,
  });

  factory GeographyReciteRecordInfo.fromJson(Map<String, dynamic> json) {
    return GeographyReciteRecordInfo(
      stage: (json['stage'] as num?)?.toInt() ?? 0,
      reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
      dueDate: json['dueDate'] as String?,
      status: (json['status'] as String?) ?? 'learning',
    );
  }
}

class GeographyReciteTaskItem {
  final GeographyRecitePoint point;
  final GeographyReciteRecordInfo? record;
  const GeographyReciteTaskItem({required this.point, this.record});

  factory GeographyReciteTaskItem.fromJson(Map<String, dynamic> json) {
    return GeographyReciteTaskItem(
      point: json['point'] is Map<String, dynamic>
          ? GeographyRecitePoint.fromJson(json['point'] as Map<String, dynamic>)
          : GeographyRecitePoint.fromJson(json),
      record: json['record'] == null
          ? null
          : GeographyReciteRecordInfo.fromJson(json['record'] as Map<String, dynamic>),
    );
  }
}

class GeographyReciteStats {
  final int total;
  final int learning;
  final int graduated;
  final int learnedToday;
  final int reviewedToday;
  const GeographyReciteStats({
    required this.total,
    required this.learning,
    required this.graduated,
    required this.learnedToday,
    required this.reviewedToday,
  });

  factory GeographyReciteStats.fromJson(Map<String, dynamic> json) {
    return GeographyReciteStats(
      total: (json['total'] as num?)?.toInt() ?? 0,
      learning: (json['learning'] as num?)?.toInt() ?? 0,
      graduated: (json['graduated'] as num?)?.toInt() ?? 0,
      learnedToday: (json['learnedToday'] as num?)?.toInt() ?? 0,
      reviewedToday: (json['reviewedToday'] as num?)?.toInt() ?? 0,
    );
  }
}

class GeographyReciteSettings {
  final int dailyNew;
  final int fillThreshold;
  final int reciteThreshold;
  final int dictationThreshold;
  final int displaySeconds;
  const GeographyReciteSettings({
    required this.dailyNew,
    required this.fillThreshold,
    required this.reciteThreshold,
    required this.dictationThreshold,
    required this.displaySeconds,
  });

  factory GeographyReciteSettings.fromJson(Map<String, dynamic> json) {
    return GeographyReciteSettings(
      dailyNew: (json['dailyNew'] as num?)?.toInt() ?? 1,
      fillThreshold: (json['fillThreshold'] as num?)?.toInt() ?? 100,
      reciteThreshold: (json['reciteThreshold'] as num?)?.toInt() ?? 70,
      dictationThreshold: (json['dictationThreshold'] as num?)?.toInt() ?? 100,
      displaySeconds: (json['displaySeconds'] as num?)?.toInt() ?? 60,
    );
  }
}

/// 今日地理背诵计划（新学 + 复习）
class GeographyReciteToday {
  final List<GeographyReciteTaskItem> newPoints;
  final List<GeographyReciteTaskItem> reviewPoints;
  final GeographyReciteStats stats;
  final GeographyReciteSettings settings;
  const GeographyReciteToday({
    required this.newPoints,
    required this.reviewPoints,
    required this.stats,
    required this.settings,
  });

  factory GeographyReciteToday.fromJson(Map<String, dynamic> json) {
    return GeographyReciteToday(
      newPoints: (json['newPoints'] as List? ?? [])
          .map((e) => GeographyReciteTaskItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      reviewPoints: (json['reviewPoints'] as List? ?? [])
          .map((e) => GeographyReciteTaskItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      stats: GeographyReciteStats.fromJson((json['stats'] as Map<String, dynamic>?) ?? {}),
      settings: GeographyReciteSettings.fromJson((json['settings'] as Map<String, dynamic>?) ?? {}),
    );
  }
}
