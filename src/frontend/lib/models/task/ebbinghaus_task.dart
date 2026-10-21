class EbbinghausTask {
  final String subjectId;
  final String subjectName;
  final int newCount;
  final int reviewCount;
  final int doneCount;
  final int remainingCount;
  final int totalToday;
  final bool completed;
  final int graduated;
  final int knowledgeTotal;
  final int rewardCoins;

  const EbbinghausTask({
    required this.subjectId,
    required this.subjectName,
    required this.newCount,
    required this.reviewCount,
    required this.doneCount,
    required this.remainingCount,
    required this.totalToday,
    required this.completed,
    required this.graduated,
    required this.knowledgeTotal,
    this.rewardCoins = 2,
  });

  factory EbbinghausTask.fromJson(Map<String, dynamic> json) {
    int number(String key) => (json[key] as num?)?.toInt() ?? 0;

    return EbbinghausTask(
      subjectId: json['subjectId'] as String? ?? '',
      subjectName: json['subjectName'] as String? ?? '',
      newCount: number('newCount'),
      reviewCount: number('reviewCount'),
      doneCount: number('doneCount'),
      remainingCount: number('remainingCount'),
      totalToday: number('totalToday'),
      completed: json['completed'] as bool? ?? false,
      graduated: number('graduated'),
      knowledgeTotal: number('knowledgeTotal'),
      rewardCoins: (json['rewardCoins'] as num?)?.toInt() ?? 2,
    );
  }
}
