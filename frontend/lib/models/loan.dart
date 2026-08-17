class LoanInstallment {
  final int? id;
  final int? loanId;
  final int? userId;
  final int installmentNo;
  final DateTime? dueAt;
  final double principalDue;
  final double interestDue;
  final double penaltyDue;
  final double rmbTotalDue;
  final int coinAmount;
  final int paidCoinAmount;
  final String status;
  final DateTime? paidAt;

  const LoanInstallment({
    this.id,
    this.loanId,
    this.userId,
    required this.installmentNo,
    this.dueAt,
    this.principalDue = 0,
    this.interestDue = 0,
    this.penaltyDue = 0,
    this.rmbTotalDue = 0,
    this.coinAmount = 0,
    this.paidCoinAmount = 0,
    this.status = 'pending',
    this.paidAt,
  });

  factory LoanInstallment.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic v) {
      final s = v?.toString();
      if (s == null || s.isEmpty) return null;
      try {
        return DateTime.parse(s);
      } catch (_) {
        return null;
      }
    }

    return LoanInstallment(
      id: json['id'] as int?,
      loanId: json['loanId'] as int?,
      userId: json['userId'] as int?,
      installmentNo: (json['installmentNo'] as num?)?.toInt() ?? 1,
      dueAt: parseDate(json['dueAt']),
      principalDue: (json['principalDue'] as num?)?.toDouble() ?? 0,
      interestDue: (json['interestDue'] as num?)?.toDouble() ?? 0,
      penaltyDue: (json['penaltyDue'] as num?)?.toDouble() ?? 0,
      rmbTotalDue: (json['rmbTotalDue'] as num?)?.toDouble() ?? 0,
      coinAmount: (json['coinAmount'] as num?)?.toInt() ?? 0,
      paidCoinAmount: (json['paidCoinAmount'] as num?)?.toInt() ?? 0,
      status: json['status'] as String? ?? 'pending',
      paidAt: parseDate(json['paidAt']),
    );
  }

  bool get isPending => status == 'pending';
  bool get isPaid => status == 'paid';
  bool get isOverdue => status == 'overdue';

  String get statusLabel =>
      const {'pending': '待还', 'paid': '已还', 'overdue': '逾期'}[status] ?? status;
}

class Loan {
  final int? id;
  final String? loanNo;
  final int? userId;
  final String? username;
  final String? realName;
  final double principal;
  final double weeklyRate;
  final int termDays;
  final double totalInterest;
  final double totalRepayable;
  final double? payAmount;
  final double? vmqReallyPrice;
  final String? channel;
  final String? qrcodeUrl;
  final String status;
  final DateTime? appliedAt;
  final DateTime? disburseExpireAt;
  final DateTime? disbursedAt;
  final DateTime? dueDate;
  final DateTime? firstOverdueAt;
  final DateTime? repaidAt;
  final DateTime? cancelledAt;
  final String? failReason;
  final List<LoanInstallment> installments;

  const Loan({
    this.id,
    this.loanNo,
    this.userId,
    this.username,
    this.realName,
    required this.principal,
    this.weeklyRate = 0,
    required this.termDays,
    this.totalInterest = 0,
    this.totalRepayable = 0,
    this.payAmount,
    this.vmqReallyPrice,
    this.channel,
    this.qrcodeUrl,
    this.status = 'pending',
    this.appliedAt,
    this.disburseExpireAt,
    this.disbursedAt,
    this.dueDate,
    this.firstOverdueAt,
    this.repaidAt,
    this.cancelledAt,
    this.failReason,
    this.installments = const [],
  });

  factory Loan.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic v) {
      final s = v?.toString();
      if (s == null || s.isEmpty) return null;
      try {
        return DateTime.parse(s);
      } catch (_) {
        return null;
      }
    }

    final inst = json['installments'];
    return Loan(
      id: json['id'] as int?,
      loanNo: json['loanNo'] as String?,
      userId: json['userId'] as int?,
      username: json['username'] as String?,
      realName: json['realName'] as String?,
      principal: (json['principal'] as num?)?.toDouble() ?? 0,
      weeklyRate: (json['weeklyRate'] as num?)?.toDouble() ?? 0,
      termDays: (json['termDays'] as num?)?.toInt() ?? 7,
      totalInterest: (json['totalInterest'] as num?)?.toDouble() ?? 0,
      totalRepayable: (json['totalRepayable'] as num?)?.toDouble() ?? 0,
      payAmount: (json['payAmount'] as num?)?.toDouble(),
      vmqReallyPrice: (json['vmqReallyPrice'] as num?)?.toDouble(),
      channel: json['channel'] as String?,
      qrcodeUrl: json['qrcodeUrl'] as String?,
      status: json['status'] as String? ?? 'pending',
      appliedAt: parseDate(json['appliedAt']),
      disburseExpireAt: parseDate(json['disburseExpireAt']),
      disbursedAt: parseDate(json['disbursedAt']),
      dueDate: parseDate(json['dueDate']),
      firstOverdueAt: parseDate(json['firstOverdueAt']),
      repaidAt: parseDate(json['repaidAt']),
      cancelledAt: parseDate(json['cancelledAt']),
      failReason: json['failReason'] as String?,
      installments: inst is List
          ? inst.map((e) => LoanInstallment.fromJson(e as Map<String, dynamic>)).toList()
          : const [],
    );
  }

  bool get isPending => status == 'pending';
  bool get isActive => status == 'active';
  bool get isOverdue => status == 'overdue';
  bool get isRepaid => status == 'repaid';
  bool get isCancelled => status == 'cancelled';

  /// 实际放款金额：Vmq 金额被占用时云端会偏移几分，付款以 vmqReallyPrice 为准
  double? get payableAmount => vmqReallyPrice ?? payAmount;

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
        return '待放款';
      case 'active':
        return '还款中';
      case 'overdue':
        return '已逾期';
      case 'repaid':
        return '已结清';
      case 'cancelled':
        return '已取消';
      default:
        return status;
    }
  }

  String get channelLabel =>
      channel == 'alipay' ? '支付宝' : (channel == 'wechat' ? '微信' : (channel ?? ''));
}
