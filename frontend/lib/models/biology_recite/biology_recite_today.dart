import 'biology_recite_point.dart';

class BiologyReciteRecordInfo {
  final int stage;
  final int reviewCount;
  final String? dueDate;
  final String status;
  const BiologyReciteRecordInfo({
    required this.stage,
    required this.reviewCount,
    required this.dueDate,
    required this.status,
  });

  factory BiologyReciteRecordInfo.fromJson(Map<String, dynamic> json) {
    return BiologyReciteRecordInfo(
      stage: (json['stage'] as num?)?.toInt() ?? 0,
      reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
      dueDate: json['dueDate'] as String?,
      status: (json['status'] as String?) ?? 'learning',
    );
  }
}

class BiologyReciteTaskItem {
  final BiologyRecitePoint point;
  final BiologyReciteRecordInfo? record;
  const BiologyReciteTaskItem({required this.point, this.record});

  factory BiologyReciteTaskItem.fromJson(Map<String, dynamic> json) {
    return BiologyReciteTaskItem(
      point: json['point'] is Map<String, dynamic>
          ? BiologyRecitePoint.fromJson(json['point'] as Map<String, dynamic>)
          : BiologyRecitePoint.fromJson(json),
      record: json['record'] == null
          ? null
          : BiologyReciteRecordInfo.fromJson(json['record'] as Map<String, dynamic>),
    );
  }
}

class BiologyReciteStats {
  final int total;
  final int learning;
  final int graduated;
  final int learnedToday;
  final int reviewedToday;
  const BiologyReciteStats({
    required this.total,
    required this.learning,
    required this.graduated,
    required this.learnedToday,
    required this.reviewedToday,
  });

  factory BiologyReciteStats.fromJson(Map<String, dynamic> json) {
    return BiologyReciteStats(
      total: (json['total'] as num?)?.toInt() ?? 0,
      learning: (json['learning'] as num?)?.toInt() ?? 0,
      graduated: (json['graduated'] as num?)?.toInt() ?? 0,
      learnedToday: (json['learnedToday'] as num?)?.toInt() ?? 0,
      reviewedToday: (json['reviewedToday'] as num?)?.toInt() ?? 0,
    );
  }
}

class BiologyReciteSettings {
  final int dailyNew;
  final int fillThreshold;
  final int reciteThreshold;
  final int dictationThreshold;
  final int displaySeconds;
  const BiologyReciteSettings({
    required this.dailyNew,
    required this.fillThreshold,
    required this.reciteThreshold,
    required this.dictationThreshold,
    required this.displaySeconds,
  });

  factory BiologyReciteSettings.fromJson(Map<String, dynamic> json) {
    return BiologyReciteSettings(
      dailyNew: (json['dailyNew'] as num?)?.toInt() ?? 1,
      fillThreshold: (json['fillThreshold'] as num?)?.toInt() ?? 100,
      reciteThreshold: (json['reciteThreshold'] as num?)?.toInt() ?? 70,
      dictationThreshold: (json['dictationThreshold'] as num?)?.toInt() ?? 100,
      displaySeconds: (json['displaySeconds'] as num?)?.toInt() ?? 60,
    );
  }
}

/// 今日生物背诵计划（新学 + 复习）
class BiologyReciteToday {
  final List<BiologyReciteTaskItem> newPoints;
  final List<BiologyReciteTaskItem> reviewPoints;
  final BiologyReciteStats stats;
  final BiologyReciteSettings settings;
  const BiologyReciteToday({
    required this.newPoints,
    required this.reviewPoints,
    required this.stats,
    required this.settings,
  });

  factory BiologyReciteToday.fromJson(Map<String, dynamic> json) {
    return BiologyReciteToday(
      newPoints: (json['newPoints'] as List? ?? [])
          .map((e) => BiologyReciteTaskItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      reviewPoints: (json['reviewPoints'] as List? ?? [])
          .map((e) => BiologyReciteTaskItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      stats: BiologyReciteStats.fromJson((json['stats'] as Map<String, dynamic>?) ?? {}),
      settings: BiologyReciteSettings.fromJson((json['settings'] as Map<String, dynamic>?) ?? {}),
    );
  }
}
