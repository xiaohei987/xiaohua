import 'history_recite_point.dart';

class HistoryReciteRecordInfo {
  final int stage;
  final int reviewCount;
  final String? dueDate;
  final String status;
  const HistoryReciteRecordInfo({
    required this.stage,
    required this.reviewCount,
    required this.dueDate,
    required this.status,
  });

  factory HistoryReciteRecordInfo.fromJson(Map<String, dynamic> json) {
    return HistoryReciteRecordInfo(
      stage: (json['stage'] as num?)?.toInt() ?? 0,
      reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
      dueDate: json['dueDate'] as String?,
      status: (json['status'] as String?) ?? 'learning',
    );
  }
}

class HistoryReciteTaskItem {
  final HistoryRecitePoint point;
  final HistoryReciteRecordInfo? record;
  const HistoryReciteTaskItem({required this.point, this.record});

  factory HistoryReciteTaskItem.fromJson(Map<String, dynamic> json) {
    return HistoryReciteTaskItem(
      point: json['point'] is Map<String, dynamic>
          // reviewPoints 元素：{point: {...}, record: {...}} 包装结构
          ? HistoryRecitePoint.fromJson(json['point'] as Map<String, dynamic>)
          // newPoints 元素：point 字段平铺（无 record）
          : HistoryRecitePoint.fromJson(json),
      record: json['record'] == null
          ? null
          : HistoryReciteRecordInfo.fromJson(json['record'] as Map<String, dynamic>),
    );
  }
}

class HistoryReciteStats {
  final int total;
  final int learning;
  final int graduated;
  final int learnedToday;
  final int reviewedToday;
  const HistoryReciteStats({
    required this.total,
    required this.learning,
    required this.graduated,
    required this.learnedToday,
    required this.reviewedToday,
  });

  factory HistoryReciteStats.fromJson(Map<String, dynamic> json) {
    return HistoryReciteStats(
      total: (json['total'] as num?)?.toInt() ?? 0,
      learning: (json['learning'] as num?)?.toInt() ?? 0,
      graduated: (json['graduated'] as num?)?.toInt() ?? 0,
      learnedToday: (json['learnedToday'] as num?)?.toInt() ?? 0,
      reviewedToday: (json['reviewedToday'] as num?)?.toInt() ?? 0,
    );
  }
}

class HistoryReciteSettings {
  final int dailyNew;
  final int fillThreshold;
  final int reciteThreshold;
  final int dictationThreshold;
  final int displaySeconds;
  const HistoryReciteSettings({
    required this.dailyNew,
    required this.fillThreshold,
    required this.reciteThreshold,
    required this.dictationThreshold,
    required this.displaySeconds,
  });

  factory HistoryReciteSettings.fromJson(Map<String, dynamic> json) {
    return HistoryReciteSettings(
      dailyNew: (json['dailyNew'] as num?)?.toInt() ?? 1,
      fillThreshold: (json['fillThreshold'] as num?)?.toInt() ?? 100,
      reciteThreshold: (json['reciteThreshold'] as num?)?.toInt() ?? 70,
      dictationThreshold: (json['dictationThreshold'] as num?)?.toInt() ?? 100,
      displaySeconds: (json['displaySeconds'] as num?)?.toInt() ?? 60,
    );
  }
}

class HistoryReciteToday {
  final List<HistoryReciteTaskItem> newPoints;
  final List<HistoryReciteTaskItem> reviewPoints;
  final HistoryReciteStats stats;
  final HistoryReciteSettings settings;
  const HistoryReciteToday({
    required this.newPoints,
    required this.reviewPoints,
    required this.stats,
    required this.settings,
  });

  factory HistoryReciteToday.fromJson(Map<String, dynamic> json) {
    return HistoryReciteToday(
      newPoints: (json['newPoints'] as List? ?? [])
          .map((e) => HistoryReciteTaskItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      reviewPoints: (json['reviewPoints'] as List? ?? [])
          .map((e) => HistoryReciteTaskItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      stats: HistoryReciteStats.fromJson((json['stats'] as Map<String, dynamic>?) ?? {}),
      settings: HistoryReciteSettings.fromJson((json['settings'] as Map<String, dynamic>?) ?? {}),
    );
  }
}
