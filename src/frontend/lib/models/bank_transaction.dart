class BankTransaction {
  final int id;
  final String txType;
  final String accountType;
  final double amount;
  final double fee;
  final double interestEarned;
  final double balanceAfter;
  final String description;
  final String createdAt;

  BankTransaction({
    this.id = 0,
    this.txType = '',
    this.accountType = '',
    this.amount = 0,
    this.fee = 0,
    this.interestEarned = 0,
    this.balanceAfter = 0,
    this.description = '',
    this.createdAt = '',
  });

  factory BankTransaction.fromJson(Map<String, dynamic> json) {
    return BankTransaction(
      id: (json['id'] as num?)?.toInt() ?? 0,
      txType: json['txType'] as String? ?? '',
      accountType: json['accountType'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      fee: (json['fee'] as num?)?.toDouble() ?? 0,
      interestEarned: (json['interestEarned'] as num?)?.toDouble() ?? 0,
      balanceAfter: (json['balanceAfter'] as num?)?.toDouble() ?? 0,
      description: json['description'] as String? ?? '',
      createdAt: json['createdAt'] as String? ?? '',
    );
  }

  bool get isDeposit => txType == 'deposit';
  bool get isWithdraw => txType == 'withdraw';
  bool get isInterest => txType == 'interest_current' || txType == 'interest_fixed';

  String get typeLabel {
    switch (txType) {
      case 'deposit':
        return '存入';
      case 'withdraw':
        return '转出';
      case 'interest_current':
        return '活期结息';
      case 'interest_fixed':
        return '定期结息';
      default:
        return txType;
    }
  }

  String get accountLabel => accountType == 'current' ? '活期' : '定期';
}
