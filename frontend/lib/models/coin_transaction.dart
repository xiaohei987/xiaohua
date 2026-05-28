class CoinTransaction {
  final int id;
  final int userId;
  final int changeAmount;
  final int balanceAfter;
  final String sourceType;
  final String? sourceId;
  final String description;
  final DateTime createdAt;

  CoinTransaction({
    required this.id,
    required this.userId,
    required this.changeAmount,
    required this.balanceAfter,
    required this.sourceType,
    this.sourceId,
    required this.description,
    required this.createdAt,
  });

  factory CoinTransaction.fromJson(Map<String, dynamic> json) {
    return CoinTransaction(
      id: (json['id'] as num).toInt(),
      userId: (json['userId'] as num).toInt(),
      changeAmount: (json['changeAmount'] as num).toInt(),
      balanceAfter: (json['balanceAfter'] as num).toInt(),
      sourceType: json['sourceType'] as String,
      sourceId: json['sourceId'] as String?,
      description: json['description'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  bool get isIncome => changeAmount > 0;
}
