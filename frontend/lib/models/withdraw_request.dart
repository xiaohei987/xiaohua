class WithdrawRequest {
  final int? id;
  final int? userId;
  final String? username;
  final String? realName;
  final int coinAmount;
  final double baseAmount;
  final double payAmount;
  final double? vmqReallyPrice;
  final String? orderId;
  final String? qrcodeUrl;
  final String? channel;
  final String status;
  final int? vmqOrderCreated;
  final DateTime? createdAt;
  final DateTime? expireAt;
  final DateTime? paidAt;
  final String? failReason;

  const WithdrawRequest({
    this.id,
    this.userId,
    this.username,
    this.realName,
    required this.coinAmount,
    this.baseAmount = 0,
    this.payAmount = 0,
    this.vmqReallyPrice,
    this.orderId,
    this.qrcodeUrl,
    this.channel,
    this.status = 'pending',
    this.vmqOrderCreated,
    this.createdAt,
    this.expireAt,
    this.paidAt,
    this.failReason,
  });

  factory WithdrawRequest.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic v) {
      final s = v?.toString();
      if (s == null || s.isEmpty) return null;
      try {
        return DateTime.parse(s);
      } catch (_) {
        return null;
      }
    }

    return WithdrawRequest(
      id: json['id'] as int?,
      userId: json['userId'] as int?,
      username: json['username'] as String?,
      realName: json['realName'] as String?,
      coinAmount: (json['coinAmount'] as num?)?.toInt() ?? 0,
      baseAmount: (json['baseAmount'] as num?)?.toDouble() ?? 0,
      payAmount: (json['payAmount'] as num?)?.toDouble() ?? 0,
      vmqReallyPrice: (json['vmqReallyPrice'] as num?)?.toDouble(),
      orderId: json['orderId'] as String?,
      qrcodeUrl: json['qrcodeUrl'] as String?,
      channel: json['channel'] as String?,
      status: json['status'] as String? ?? 'pending',
      vmqOrderCreated: json['vmqOrderCreated'] as int?,
      createdAt: parseDate(json['createdAt']),
      expireAt: parseDate(json['expireAt']),
      paidAt: parseDate(json['paidAt']),
      failReason: json['failReason'] as String?,
    );
  }

  bool get isPending => status == 'pending';
  bool get isPaid => status == 'paid';
  bool get isFailed => status == 'failed';
  bool get isCancelled => status == 'cancelled';
  bool get isTerminal => isPaid || isFailed || isCancelled;

  /// 实际应付金额：Vmq 金额被占用时云端会偏移几分，付款以 vmqReallyPrice 为准
  double get payableAmount => vmqReallyPrice ?? payAmount;

  String get displayName {
    final r = realName?.trim() ?? '';
    if (r.isNotEmpty) return r;
    final u = username?.trim() ?? '';
    if (u.isNotEmpty) return u;
    return '用户${userId ?? ''}';
  }

  String get statusLabel {
    switch (status) {
      case 'pending':
        return '待付款';
      case 'paid':
        return '已到账';
      case 'failed':
        return '已失败';
      case 'cancelled':
        return '已取消';
      default:
        return status;
    }
  }

  String get channelLabel {
    switch (channel) {
      case 'alipay':
        return '支付宝';
      case 'wechat':
        return '微信';
      default:
        return channel ?? '';
    }
  }
}
