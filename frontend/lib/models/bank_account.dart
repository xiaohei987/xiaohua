class BankAccount {
  final double currentBalance;
  final double fixedBalance;
  final double currentInterest;
  final double fixedInterest;
  final double totalAssets;
  final String currentUpdatedAt;
  final String fixedUpdatedAt;

  BankAccount({
    this.currentBalance = 0,
    this.fixedBalance = 0,
    this.currentInterest = 0,
    this.fixedInterest = 0,
    this.totalAssets = 0,
    this.currentUpdatedAt = '',
    this.fixedUpdatedAt = '',
  });

  factory BankAccount.fromJson(Map<String, dynamic> json) {
    return BankAccount(
      currentBalance: (json['currentBalance'] as num?)?.toDouble() ?? 0,
      fixedBalance: (json['fixedBalance'] as num?)?.toDouble() ?? 0,
      currentInterest: (json['currentInterest'] as num?)?.toDouble() ?? 0,
      fixedInterest: (json['fixedInterest'] as num?)?.toDouble() ?? 0,
      totalAssets: (json['totalAssets'] as num?)?.toDouble() ?? 0,
      currentUpdatedAt: json['currentUpdatedAt'] as String? ?? '',
      fixedUpdatedAt: json['fixedUpdatedAt'] as String? ?? '',
    );
  }
}
