import 'dart:async';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../config/app_colors.dart';
import '../../config/app_config.dart';
import '../../models/loan.dart';
import '../../services/api_client.dart';
import '../../services/loan_service.dart';
import '../../services/withdraw_service.dart';
import '../../services/payment_monitor_service.dart';
import '../../widgets/gradient_background.dart';

/// 借款页：申请借款（平台放款到收款码）→ 按周分期用金币偿还。
class LoanPage extends StatefulWidget {
  const LoanPage({super.key});

  @override
  State<LoanPage> createState() => _LoanPageState();
}

class _LoanPageState extends State<LoanPage> {
  Map<String, dynamic>? _info;
  List<Loan> _active = [];
  List<Loan> _history = [];
  bool _loading = true;
  bool _submitting = false;

  final _amountController = TextEditingController();
  int _termDays = 7;
  String _channel = 'wechat';
  final Map<String, String> _qrcodes = {}; // channel -> imageUrl
  bool _uploading = false;
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _loadData();
    _initPaymentMonitor();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && _active.any((l) => l.isPending)) setState(() {});
    });
  }

  Future<void> _initPaymentMonitor() async {
    try {
      await PaymentMonitorService.I.ensureConfigured(requestPermission: true);
    } catch (e) {
      if (mounted) _snack('到账监听自动初始化失败: ${describeError(e)}');
    }
  }

  @override
  void dispose() {
    _tick?.cancel();
    _amountController.dispose();
    super.dispose();
  }

  double get _available => (_info?['available'] as num?)?.toDouble() ?? 0;
  double get _creditLimit => (_info?['creditLimit'] as num?)?.toDouble() ?? 0;
  double get _usedLimit => (_info?['usedLimit'] as num?)?.toDouble() ?? 0;
  int get _level => (_info?['level'] as num?)?.toInt() ?? 0;
  double get _coinRate => (_info?['coinRate'] as num?)?.toDouble() ?? 10;
  double get _weeklyRate => (_info?['weeklyRate'] as num?)?.toDouble() ?? 0.02;
  bool get _canApply => (_info?['canApply'] as bool?) ?? false;

  List<int> get _terms {
    final t = _info?['terms'];
    if (t is List) return t.map((e) => (e as num).toInt()).toList();
    return const [7, 14, 30];
  }

  DateTime? get _banUntil {
    final s = _info?['withdrawBanUntil']?.toString();
    if (s == null || s.isEmpty) return null;
    try {
      return DateTime.parse(s);
    } catch (_) {
      return null;
    }
  }

  Future<void> _loadData() async {
    try {
      final info = await LoanService.I.getInfo();
      final activeRaw = info['activeLoans'] as List<dynamic>? ?? [];
      List<Loan> active =
          activeRaw.map((e) => Loan.fromJson(e as Map<String, dynamic>)).toList();
      // 为进行中贷款补充分期明细
      for (var i = 0; i < active.length; i++) {
        final id = active[i].id;
        if (id != null && (active[i].isActive || active[i].isOverdue)) {
          try {
            active[i] = await LoanService.I.getLoanDetail(id);
          } catch (_) {}
        }
      }
      List<Loan> history = [];
      try {
        final r = await LoanService.I.getLoans(size: 50);
        history = r['list'] as List<Loan>;
      } catch (_) {}
      if (mounted) {
        final qs = info['qrcodes'] as List<dynamic>? ?? [];
        setState(() {
          _info = info;
          _active = active;
          _history = history.where((l) => l.isRepaid || l.isCancelled).toList();
          _qrcodes
            ..clear()
            ..addEntries(qs.map((e) {
              final m = e as Map<String, dynamic>;
              return MapEntry(m['channel'] as String, m['imageUrl'] as String);
            }));
        });
      }
    } catch (e) {
      if (mounted) _snack('加载失败: ${describeError(e)}');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  double get _inputPrincipal => double.tryParse(_amountController.text) ?? 0;

  /// 预算：返回 [总利息, 每期金币列表, 期数]（前端展示用，后端以 BigDecimal 精确计算为准）
  List<dynamic> _preview() {
    final p = _inputPrincipal;
    int n = (_termDays / 7).ceil();
    if (n < 1) n = 1;
    double remaining = p, sumPrincipal = 0, totalInterest = 0;
    final List<int> coins = [];
    for (int i = 1; i <= n; i++) {
      double principalDue;
      if (i < n) {
        principalDue = (p / n * 100).roundToDouble() / 100;
        sumPrincipal += principalDue;
      } else {
        principalDue = p - sumPrincipal;
      }
      final double interestDue =
          (remaining * _weeklyRate * 100).roundToDouble() / 100;
      totalInterest += interestDue;
      final double rmbTotal = principalDue + interestDue;
      coins.add((rmbTotal * _coinRate).ceil());
      remaining -= principalDue;
    }
    return [totalInterest, coins, n];
  }

  Future<void> _apply() async {
    if (_channel == 'alipay') {
      _snack('支付宝转账暂未开放');
      return;
    }
    final p = _inputPrincipal;
    if (!_hasQrcode(_channel)) {
      return _snack('请先上传${_channel == 'alipay' ? '支付宝' : '微信'}收款码');
    }
    if (p < 1) return _snack('借款金额最低 1 元');
    if (p > _available) {
      return _snack('超出可用额度，最多可借 ${_available.toStringAsFixed(2)} 元');
    }
    final preview = _preview();
    final coins = preview[1] as List<int>;
    final totalCoins = coins.fold<int>(0, (a, b) => a + b);
    final interestCoins = totalCoins - (p * _coinRate).round();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('确认借款'),
        content: Text('借款 ${p.toStringAsFixed(2)} 元，分 $_termDays 天按周等额偿还。\n'
            '应还总额 $totalCoins 金币（含利息 $interestCoins 金币）。\n'
            '每期需还金币：${coins.join(' / ')}。\n\n'
            '放款后请按时还款，逾期将降低额度并暂停提现。'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('取消')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('确认借款', style: TextStyle(color: AppColors.primary)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _submitting = true);
    try {
      await LoanService.I.apply(p, _termDays, _channel);
      _amountController.clear();
      if (mounted) _snack('借款申请已提交，等待放款');
      await _loadData();
    } catch (e) {
      if (mounted) _snack('借款失败: ${describeError(e)}');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _repay(Loan loan, LoanInstallment inst) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('确认还款'),
        content: Text('偿还第 ${inst.installmentNo} 期，扣除 ${inst.coinAmount} 金币。'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('取消')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('确认还款', style: TextStyle(color: AppColors.primary)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      final res = await LoanService.I.repay(inst.id!);
      if (mounted) _snack('已还款 ${res['paidCoins']} 金币');
      await _loadData();
    } catch (e) {
      if (mounted) _snack('还款失败: ${describeError(e)}');
    }
  }

  Future<void> _cancel(Loan loan) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('取消借款'),
        content: const Text('取消后锁定的额度将立即释放，确定取消吗？'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('保留')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('确认取消', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await LoanService.I.cancel(loan.id!);
      if (mounted) _snack('已取消，额度已释放');
      await _loadData();
    } catch (e) {
      if (mounted) _snack('取消失败: ${describeError(e)}');
    }
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  Duration? _remainingOf(Loan loan) {
    final exp = loan.disburseExpireAt;
    if (exp == null) return null;
    final d = exp.difference(DateTime.now());
    return d.isNegative ? Duration.zero : d;
  }

  String _fmtDuration(Duration d) {
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  bool _hasQrcode(String c) => _qrcodes[c] != null && _qrcodes[c]!.isNotEmpty;

  String _imgUrl(String path) {
    final p = path.startsWith('/api/') ? path.substring(4) : path;
    return '${AppConfig.apiBase}$p';
  }

  Future<void> _pickAndUpload(String channel) async {
    if (channel == 'alipay') {
      _snack('支付宝转账暂未开放');
      return;
    }
    if (_uploading) return;
    try {
      final image = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 85);
      if (image == null) return;
      setState(() => _uploading = true);
      final bytes = await image.readAsBytes();
      final url = await WithdrawService.I.uploadImage(bytes, image.name);
      await WithdrawService.I.uploadQrcode(channel, url);
      if (mounted) _snack('${channel == 'alipay' ? '支付宝' : '微信'}收款码已上传');
      await _loadData();
    } catch (e) {
      if (mounted) _snack('上传失败: ${describeError(e)}');
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  /// 放款渠道选择器：只列出已上传收款码的渠道；都没传则提示先上传
  List<Widget> _buildChannelSelector() {
    final available = <String>['wechat'].where(_hasQrcode).toList();
    if (available.isEmpty) {
      return [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.red.withOpacity(0.08),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Text('请先在上方上传支付宝或微信收款码', style: TextStyle(fontSize: 12, color: Colors.red)),
        ),
      ];
    }
    final selected = available.contains(_channel) ? _channel : available.first;
    return [
      SegmentedButton<String>(
        segments: available
            .map((c) => ButtonSegment(value: c, label: Text(c == 'alipay' ? '支付宝' : '微信')))
            .toList(),
        selected: {selected},
        onSelectionChanged: (s) => setState(() => _channel = s.first),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('借款', style: TextStyle(fontWeight: FontWeight.w700)),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textDark,
        elevation: 0,
      ),
      body: GradientBackground(
        child: SafeArea(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _loadData,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    children: [
                      _buildCreditCard(),
                      const SizedBox(height: 12),
                      _buildQrcodeCard(),
                      const SizedBox(height: 12),
                      ..._active.where((l) => l.isPending).map(_buildPendingCard),
                      if (_active.any((l) => l.isPending)) const SizedBox(height: 12),
                      _buildApplyCard(),
                      const SizedBox(height: 12),
                      ..._active
                          .where((l) => l.isActive || l.isOverdue)
                          .map(_buildActiveLoanCard),
                      const SizedBox(height: 16),
                      _buildHistorySection(),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildCreditCard() {
    final ban = _banUntil;
    final banned = ban != null && ban.isAfter(DateTime.now());
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF7B5EA7), Color(0xFF9B7AC5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.credit_score_rounded, color: Colors.white, size: 22),
              const SizedBox(width: 6),
              const Text('信用额度', style: TextStyle(color: Colors.white70, fontSize: 13)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text('等级 $_level',
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text('可用 ${_available.toStringAsFixed(2)} 元',
              style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: _creditLimit <= 0 ? 0 : (_usedLimit / _creditLimit).clamp(0.0, 1.0),
              backgroundColor: Colors.white24,
              color: Colors.white,
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 6),
          Text('已用 ${_usedLimit.toStringAsFixed(2)} / 总额 ${_creditLimit.toStringAsFixed(2)} 元',
              style: const TextStyle(color: Colors.white70, fontSize: 12)),
          if (banned) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.25),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text('因逾期记录，提现暂停至 ${ban.year}-${ban.month}-${ban.day}',
                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildQrcodeCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('放款收款码', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          const Text('放款前必须上传，通知人将扫码向你放款', style: TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 4),
          const Text('支付宝转账暂未开放，目前仅支持微信', style: TextStyle(fontSize: 12, color: Colors.orange)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                  child: _qrcodeSlot('alipay', '支付宝', Icons.account_balance_wallet_outlined, Colors.blue)),
              const SizedBox(width: 12),
              Expanded(child: _qrcodeSlot('wechat', '微信', Icons.chat_rounded, Colors.green)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _qrcodeSlot(String channel, String label, IconData icon, Color color) {
    final has = _hasQrcode(channel);
    final disabled = channel == 'alipay';
    return Column(
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color.withOpacity(0.3)),
            ),
            child: disabled
                ? const Center(child: Text('暂未开放', style: TextStyle(color: Colors.grey)))
                : has
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(_imgUrl(_qrcodes[channel]!), fit: BoxFit.cover),
                  )
                : Center(child: Icon(icon, size: 36, color: Colors.grey.shade400)),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          ],
        ),
        const SizedBox(height: 6),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: disabled || _uploading ? null : () => _pickAndUpload(channel),
            style: ElevatedButton.styleFrom(
              backgroundColor: disabled ? Colors.grey.shade200 : (has ? Colors.grey.shade200 : color),
              foregroundColor: disabled || has ? Colors.grey.shade700 : Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 6),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: Text(disabled ? '暂未开放' : (_uploading ? '上传中' : (has ? '替换' : '上传')), style: const TextStyle(fontSize: 12)),
          ),
        ),
      ],
    );
  }

  Widget _buildPendingCard(Loan loan) {
    final r = _remainingOf(loan);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.warning.withOpacity(0.5), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.access_time_rounded, color: AppColors.warning, size: 20),
              const SizedBox(width: 6),
              const Text('借款待放款', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              const Spacer(),
              if (r != null)
                Text(_fmtDuration(r),
                    style: const TextStyle(
                        color: AppColors.warning,
                        fontWeight: FontWeight.w800,
                        fontFeatures: [FontFeature.tabularFigures()])),
            ],
          ),
          const SizedBox(height: 10),
          Text('借款 ${loan.principal.toStringAsFixed(2)} 元（${loan.channelLabel}），等待通知人扫码放款。',
              style: const TextStyle(fontSize: 13)),
          const SizedBox(height: 4),
          const Text('放款到账后自动开始计息、生成分期；超时未放款将自动取消并释放额度。',
              style: TextStyle(fontSize: 11, color: Colors.grey)),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => _cancel(loan),
              style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('取消借款'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildApplyCard() {
    if (!_canApply) {
      String reason = '暂不可借款';
      if (_info?['hasOverdue'] == true) {
        reason = '您有逾期贷款未还清，请先还款';
      } else if (_info?['hasPending'] == true) {
        reason = '您有一笔借款正在放款中';
      } else if (_available <= 0) {
        reason = '可用额度不足';
      }
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.92),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            const Icon(Icons.lock_outline, color: Colors.grey, size: 32),
            const SizedBox(height: 8),
            Text(reason, style: const TextStyle(fontSize: 14, color: Colors.grey)),
          ],
        ),
      );
    }
    final preview = _preview();
    final coins = preview[1] as List<int>;
    final n = preview[2] as int;
    final p = _inputPrincipal;
    final totalCoins = coins.fold<int>(0, (a, b) => a + b);
    final interestCoins = totalCoins - (p * _coinRate).round();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('申请借款', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          const Text('借款金额（元）', style: TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 6),
          Row(
            children: [
              _quickAdd(10),
              const SizedBox(width: 8),
              _quickAdd(50),
              const SizedBox(width: 8),
              _quickAdd(100),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              hintText: '最多 ${_available.toStringAsFixed(2)} 元',
              prefixIcon: const Icon(Icons.account_balance_wallet_outlined),
              suffixText: '元',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          const Text('借款期限', style: TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 6),
          SegmentedButton<int>(
            segments: _terms.map((t) => ButtonSegment(value: t, label: Text('$t天'))).toList(),
            selected: {_termDays},
            onSelectionChanged: (s) => setState(() => _termDays = s.first),
          ),
          const SizedBox(height: 12),
          const Text('放款渠道', style: TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 6),
          ..._buildChannelSelector(),
          if (p > 0) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primarySoftBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _previewRow('借款本金', '${p.toStringAsFixed(2)} 元'),
                  _previewRow('总利息(周利率${(_weeklyRate * 100).toStringAsFixed(1)}%)',
                      '$interestCoins 金币'),
                  _previewRow('应还总额', '$totalCoins 金币', highlight: true),
                  _previewRow('分期数', '$n 期（按周）'),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _submitting ? null : _apply,
              icon: const Icon(Icons.bolt_rounded),
              label: Text(_submitting ? '提交中...' : '提交借款申请'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _previewRow(String label, String value, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
          const Spacer(),
          Text(value,
              style: TextStyle(
                fontSize: highlight ? 14 : 12,
                fontWeight: highlight ? FontWeight.w800 : FontWeight.w600,
                color: highlight ? AppColors.primary : AppColors.textDark,
              )),
        ],
      ),
    );
  }

  Widget _quickAdd(double n) {
    return Expanded(
      child: OutlinedButton(
        onPressed: () {
          final cur = double.tryParse(_amountController.text) ?? 0;
          final next = (cur + n).clamp(0.0, _creditLimit);
          _amountController.text =
              next == next.roundToDouble() ? next.toInt().toString() : next.toStringAsFixed(2);
          setState(() {});
        },
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Text('+${n == n.roundToDouble() ? n.toInt() : n}', style: const TextStyle(fontSize: 12)),
      ),
    );
  }

  Widget _buildActiveLoanCard(Loan loan) {
    final overdue = loan.isOverdue;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(20),
        border: overdue ? Border.all(color: Colors.red.withOpacity(0.4), width: 1.5) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                  overdue ? Icons.warning_amber_rounded : Icons.south_west_rounded,
                  color: overdue ? Colors.red : AppColors.primary,
                  size: 20),
              const SizedBox(width: 6),
              Text('借款 ${loan.principal.toStringAsFixed(2)} 元',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: (overdue ? Colors.red : AppColors.primary).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(loan.statusLabel,
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: overdue ? Colors.red : AppColors.primary)),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text('应还总额 ${loan.installments.fold<int>(0, (a, i) => a + i.coinAmount)} 金币 · ${loan.channelLabel} · ${loan.termDays}天',
              style: const TextStyle(fontSize: 12, color: Colors.grey)),
          if (loan.dueDate != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text('到期 ${loan.dueDate!.year}-${loan.dueDate!.month}-${loan.dueDate!.day}',
                  style: const TextStyle(fontSize: 11, color: Colors.grey)),
            ),
          const SizedBox(height: 10),
          ...loan.installments.map((i) => _buildInstallmentRow(loan, i)),
        ],
      ),
    );
  }

  Widget _buildInstallmentRow(Loan loan, LoanInstallment i) {
    final payable = i.isPending || i.isOverdue;
    final Color statusColor = i.isPaid ? Colors.green : (i.isOverdue ? Colors.red : AppColors.warning);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('第${i.installmentNo}期',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    const SizedBox(width: 6),
                    Text(i.statusLabel,
                        style: TextStyle(
                            fontSize: 11, color: statusColor, fontWeight: FontWeight.w600)),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                    '${i.coinAmount} 金币${i.penaltyDue > 0 ? "（含罚息${i.penaltyDue.toStringAsFixed(2)}元）" : ""}',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
              ],
            ),
          ),
          SizedBox(
            height: 32,
            child: ElevatedButton(
              onPressed: payable ? () => _repay(loan, i) : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: i.isOverdue ? Colors.red : AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: Text(payable ? '还款' : '已还', style: const TextStyle(fontSize: 12)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistorySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 4, bottom: 8),
          child: Text('借款记录', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
        ),
        if (_history.isEmpty)
          const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: Text('暂无借款记录', style: TextStyle(color: Colors.grey)))),
        ..._history.map(_buildHistoryItem),
      ],
    );
  }

  Widget _buildHistoryItem(Loan l) {
    Color color;
    IconData icon;
    switch (l.status) {
      case 'repaid':
        color = Colors.green;
        icon = Icons.check_circle;
        break;
      case 'cancelled':
        color = Colors.grey;
        icon = Icons.remove_circle_outline;
        break;
      default:
        color = AppColors.warning;
        icon = Icons.access_time_rounded;
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('借款 ${l.principal.toStringAsFixed(2)} 元 · ${l.channelLabel}',
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(l.failReason ?? l.statusLabel,
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          Text(l.statusLabel,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: color)),
        ],
      ),
    );
  }
}
