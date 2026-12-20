class BankAccount {
  final double currentBalance;
  final double fixedBalance;
  final double currentInterest;
  final double fixedInterest;
  final double totalAssets;
  final String currentUpdatedAt;
  final String fixedUpdatedAt;
  final DateTime? nextCurrentInterestAt;
  final DateTime? nextFixedInterestAt;

  BankAccount({
    this.currentBalance = 0,
    this.fixedBalance = 0,
    this.currentInterest = 0,
    this.fixedInterest = 0,
    this.totalAssets = 0,
    this.currentUpdatedAt = '',
    this.fixedUpdatedAt = '',
    this.nextCurrentInterestAt,
    this.nextFixedInterestAt,
  });

  factory BankAccount.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(String? value) {
      if (value == null || value.isEmpty) return null;
      try {
        return DateTime.parse(value);
      } catch (_) {
        return null;
      }
    }

    return BankAccount(
      currentBalance: (json['currentBalance'] as num?)?.toDouble() ?? 0,
      fixedBalance: (json['fixedBalance'] as num?)?.toDouble() ?? 0,
      currentInterest: (json['currentInterest'] as num?)?.toDouble() ?? 0,
      fixedInterest: (json['fixedInterest'] as num?)?.toDouble() ?? 0,
      totalAssets: (json['totalAssets'] as num?)?.toDouble() ?? 0,
      currentUpdatedAt: json['currentUpdatedAt'] as String? ?? '',
      fixedUpdatedAt: json['fixedUpdatedAt'] as String? ?? '',
      nextCurrentInterestAt: parseDate(json['nextCurrentInterestAt'] as String?),
      nextFixedInterestAt: parseDate(json['nextFixedInterestAt'] as String?),
    );
  }

  /// 距离更近的下次结息时间
  DateTime? get nextInterestAt {
    if (nextCurrentInterestAt == null) return nextFixedInterestAt;
    if (nextFixedInterestAt == null) return nextCurrentInterestAt;
    return nextCurrentInterestAt!.isBefore(nextFixedInterestAt!)
        ? nextCurrentInterestAt
        : nextFixedInterestAt;
  }

  /// 预计下次总利息
  double get expectedTotalInterest => currentInterest + fixedInterest;
}
