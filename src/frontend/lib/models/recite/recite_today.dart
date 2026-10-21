import 'recite_point.dart';

class ReciteRecordInfo {
  final int stage;
  final int reviewCount;
  final String? dueDate;
  final String status;
  const ReciteRecordInfo({
    required this.stage,
    required this.reviewCount,
    required this.dueDate,
    required this.status,
  });

  factory ReciteRecordInfo.fromJson(Map<String, dynamic> json) {
    return ReciteRecordInfo(
      stage: (json['stage'] as num?)?.toInt() ?? 0,
      reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
      dueDate: json['dueDate'] as String?,
      status: (json['status'] as String?) ?? 'learning',
    );
  }
}

class ReciteTaskItem {
  final RecitePoint point;
  final ReciteRecordInfo? record;
  const ReciteTaskItem({required this.point, this.record});

  factory ReciteTaskItem.fromJson(Map<String, dynamic> json) {
    return ReciteTaskItem(
      point: json['point'] is Map<String, dynamic>
          // reviewPoints 元素：{point: {...}, record: {...}} 包装结构
          ? RecitePoint.fromJson(json['point'] as Map<String, dynamic>)
          // newPoints 元素：point 字段平铺（无 record）
          : RecitePoint.fromJson(json),
      record: json['record'] == null
          ? null
          : ReciteRecordInfo.fromJson(json['record'] as Map<String, dynamic>),
    );
  }
}

class ReciteStats {
  final int total;
  final int learning;
  final int graduated;
  final int learnedToday;
  final int reviewedToday;
  const ReciteStats({
    required this.total,
    required this.learning,
    required this.graduated,
    required this.learnedToday,
    required this.reviewedToday,
  });

  factory ReciteStats.fromJson(Map<String, dynamic> json) {
    return ReciteStats(
      total: (json['total'] as num?)?.toInt() ?? 0,
      learning: (json['learning'] as num?)?.toInt() ?? 0,
      graduated: (json['graduated'] as num?)?.toInt() ?? 0,
      learnedToday: (json['learnedToday'] as num?)?.toInt() ?? 0,
      reviewedToday: (json['reviewedToday'] as num?)?.toInt() ?? 0,
    );
  }
}

class ReciteSettings {
  final int dailyNew;
  final int fillThreshold;
  final int reciteThreshold;
  final int dictationThreshold;
  final int displaySeconds;
  const ReciteSettings({
    required this.dailyNew,
    required this.fillThreshold,
    required this.reciteThreshold,
    required this.dictationThreshold,
    required this.displaySeconds,
  });

  factory ReciteSettings.fromJson(Map<String, dynamic> json) {
    return ReciteSettings(
      dailyNew: (json['dailyNew'] as num?)?.toInt() ?? 1,
      fillThreshold: (json['fillThreshold'] as num?)?.toInt() ?? 100,
      reciteThreshold: (json['reciteThreshold'] as num?)?.toInt() ?? 70,
      dictationThreshold: (json['dictationThreshold'] as num?)?.toInt() ?? 100,
      displaySeconds: (json['displaySeconds'] as num?)?.toInt() ?? 60,
    );
  }
}

class ReciteToday {
  final List<ReciteTaskItem> newPoints;
  final List<ReciteTaskItem> reviewPoints;
  final ReciteStats stats;
  final ReciteSettings settings;
  const ReciteToday({
    required this.newPoints,
    required this.reviewPoints,
    required this.stats,
    required this.settings,
  });

  factory ReciteToday.fromJson(Map<String, dynamic> json) {
    return ReciteToday(
      newPoints: (json['newPoints'] as List? ?? [])
          .map((e) => ReciteTaskItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      reviewPoints: (json['reviewPoints'] as List? ?? [])
          .map((e) => ReciteTaskItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      stats: ReciteStats.fromJson((json['stats'] as Map<String, dynamic>?) ?? {}),
      settings: ReciteSettings.fromJson((json['settings'] as Map<String, dynamic>?) ?? {}),
    );
  }
}
