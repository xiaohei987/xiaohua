import 'politics_recite_point.dart';

class PoliticsReciteRecordInfo {
  final int stage;
  final int reviewCount;
  final String? dueDate;
  final String status;
  const PoliticsReciteRecordInfo({
    required this.stage,
    required this.reviewCount,
    required this.dueDate,
    required this.status,
  });

  factory PoliticsReciteRecordInfo.fromJson(Map<String, dynamic> json) {
    return PoliticsReciteRecordInfo(
      stage: (json['stage'] as num?)?.toInt() ?? 0,
      reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
      dueDate: json['dueDate'] as String?,
      status: (json['status'] as String?) ?? 'learning',
    );
  }
}

class PoliticsReciteTaskItem {
  final PoliticsRecitePoint point;
  final PoliticsReciteRecordInfo? record;
  const PoliticsReciteTaskItem({required this.point, this.record});

  factory PoliticsReciteTaskItem.fromJson(Map<String, dynamic> json) {
    return PoliticsReciteTaskItem(
      point: json['point'] is Map<String, dynamic>
          // reviewPoints 元素：{point: {...}, record: {...}} 包装结构
          ? PoliticsRecitePoint.fromJson(json['point'] as Map<String, dynamic>)
          // newPoints 元素：point 字段平铺（无 record）
          : PoliticsRecitePoint.fromJson(json),
      record: json['record'] == null
          ? null
          : PoliticsReciteRecordInfo.fromJson(json['record'] as Map<String, dynamic>),
    );
  }
}

class PoliticsReciteStats {
  final int total;
  final int learning;
  final int graduated;
  final int learnedToday;
  final int reviewedToday;
  const PoliticsReciteStats({
    required this.total,
    required this.learning,
    required this.graduated,
    required this.learnedToday,
    required this.reviewedToday,
  });

  factory PoliticsReciteStats.fromJson(Map<String, dynamic> json) {
    return PoliticsReciteStats(
      total: (json['total'] as num?)?.toInt() ?? 0,
      learning: (json['learning'] as num?)?.toInt() ?? 0,
      graduated: (json['graduated'] as num?)?.toInt() ?? 0,
      learnedToday: (json['learnedToday'] as num?)?.toInt() ?? 0,
      reviewedToday: (json['reviewedToday'] as num?)?.toInt() ?? 0,
    );
  }
}

class PoliticsReciteSettings {
  final int dailyNew;
  final int fillThreshold;
  final int reciteThreshold;
  final int dictationThreshold;
  final int displaySeconds;
  const PoliticsReciteSettings({
    required this.dailyNew,
    required this.fillThreshold,
    required this.reciteThreshold,
    required this.dictationThreshold,
    required this.displaySeconds,
  });

  factory PoliticsReciteSettings.fromJson(Map<String, dynamic> json) {
    return PoliticsReciteSettings(
      dailyNew: (json['dailyNew'] as num?)?.toInt() ?? 1,
      fillThreshold: (json['fillThreshold'] as num?)?.toInt() ?? 100,
      reciteThreshold: (json['reciteThreshold'] as num?)?.toInt() ?? 70,
      dictationThreshold: (json['dictationThreshold'] as num?)?.toInt() ?? 100,
      displaySeconds: (json['displaySeconds'] as num?)?.toInt() ?? 60,
    );
  }
}

class PoliticsReciteToday {
  final List<PoliticsReciteTaskItem> newPoints;
  final List<PoliticsReciteTaskItem> reviewPoints;
  final PoliticsReciteStats stats;
  final PoliticsReciteSettings settings;
  const PoliticsReciteToday({
    required this.newPoints,
    required this.reviewPoints,
    required this.stats,
    required this.settings,
  });

  factory PoliticsReciteToday.fromJson(Map<String, dynamic> json) {
    return PoliticsReciteToday(
      newPoints: (json['newPoints'] as List? ?? [])
          .map((e) => PoliticsReciteTaskItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      reviewPoints: (json['reviewPoints'] as List? ?? [])
          .map((e) => PoliticsReciteTaskItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      stats: PoliticsReciteStats.fromJson((json['stats'] as Map<String, dynamic>?) ?? {}),
      settings: PoliticsReciteSettings.fromJson((json['settings'] as Map<String, dynamic>?) ?? {}),
    );
  }
}
