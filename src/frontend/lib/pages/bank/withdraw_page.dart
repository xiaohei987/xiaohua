import 'dart:async';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../config/app_colors.dart';
import '../../config/app_config.dart';
import '../../models/withdraw_request.dart';
import '../../services/withdraw_service.dart';
import '../../widgets/gradient_background.dart';
import '../../services/api_client.dart';
import '../../services/payment_monitor_service.dart';

/// 提现页：上传个人收款码 → 发起提现（金币换人民币）→ 内置通知监听自动确认到账。
class WithdrawPage extends StatefulWidget {
  const WithdrawPage({super.key});

  @override
  State<WithdrawPage> createState() => _WithdrawPageState();
}

class _WithdrawPageState extends State<WithdrawPage> {
  int _coins = 0;
  double _coinRate = 10;
  final Map<String, String> _qrcodes = {}; // channel -> imageUrl
  WithdrawRequest? _pending;
  List<WithdrawRequest> _history = [];
  bool _loading = true;
  bool _submitting = false;
  bool _uploading = false;

  final _amountController = TextEditingController();
  String _channel = 'wechat';
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _loadData();
    _initPaymentMonitor();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && _pending != null) setState(() {});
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

  Future<void> _loadData() async {
    try {
      final info = await WithdrawService.I.getInfo();
      if (mounted) {
        setState(() {
          _coins = (info['coinBalance'] as num?)?.toInt() ?? 0;
          _coinRate = (info['coinRate'] as num?)?.toDouble() ?? 10;
          final qs = info['qrcodes'] as List<dynamic>? ?? [];
          _qrcodes
            ..clear()
            ..addEntries(qs.map((e) {
              final m = e as Map<String, dynamic>;
              return MapEntry(m['channel'] as String, m['imageUrl'] as String);
            }));
          final p = info['pendingRequest'];
          _pending = p == null ? null : WithdrawRequest.fromJson(p as Map<String, dynamic>);
        });
      }
      try {
        final result = await WithdrawService.I.getRequests(size: 50);
        if (mounted) setState(() => _history = result['list'] as List<WithdrawRequest>);
      } catch (_) {}
    } catch (e) {
      if (mounted) _snack('加载失败: ${describeError(e)}');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  bool _hasQrcode(String c) => _qrcodes[c] != null && _qrcodes[c]!.isNotEmpty;

  /// 后端图片路径 /api/file/download/xxx → 完整 URL（去重 baseUrl 的 /api）
  String _imgUrl(String path) {
    final p = path.startsWith('/api/') ? path.substring(4) : path;
    return '${AppConfig.apiBase}$p';
  }

  Duration? get _remaining {
    final exp = _pending?.expireAt;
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

  void _addAmount(int delta) {
    final cur = int.tryParse(_amountController.text) ?? 0;
    final next = (cur + delta).clamp(0, 1000000);
    _amountController.text = next.toString();
    setState(() {});
  }

  double get _inputYuan {
    final coins = int.tryParse(_amountController.text) ?? 0;
    return _coinRate == 0 ? 0 : coins / _coinRate;
  }

  Future<void> _apply() async {
    if (_channel == 'alipay') {
      _snack('支付宝转账暂未开放');
      return;
    }
    final coins = int.tryParse(_amountController.text) ?? 0;
    if (coins <= 0) return _snack('请输入有效的提现金币数');
    final step = _coinRate == 0 ? 1 : _coinRate.round();
    if (step > 0 && coins % step != 0) {
      return _snack('提现金币需为 $step 的倍数');
    }
    if (coins > _coins) return _snack('金币余额不足');
    if (!_hasQrcode(_channel)) {
      return _snack('请先上传${_channel == 'alipay' ? '支付宝' : '微信'}收款码');
    }
    if (_pending != null) return _snack('已有进行中的提现，请先完成或取消');

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('确认提现'),
        content: Text('提现 $coins 金币 = ${_inputYuan.toStringAsFixed(2)} 元\n'
            '通知人付款后将自动到账确认，12小时内未付款则自动退回金币。'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('取消')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('确认提现', style: TextStyle(color: AppColors.primary)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _submitting = true);
    try {
      await WithdrawService.I.apply(coins, _channel);
      _amountController.clear();
      if (mounted) _snack('提现申请已提交，等待通知人付款');
      await _loadData();
    } catch (e) {
      if (mounted) _snack('提现失败: ${describeError(e)}');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _cancel() async {
    final id = _pending?.id;
    if (id == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('取消提现'),
        content: const Text('取消后冻结的金币将立即退回，确定取消吗？'),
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
      await WithdrawService.I.cancel(id);
      if (mounted) _snack('已取消，金币已退回');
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('金币提现', style: TextStyle(fontWeight: FontWeight.w700)),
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
                      _buildBalanceCard(),
                      const SizedBox(height: 12),
                      if (_pending != null) ...[_buildPendingCard(), const SizedBox(height: 12)],
                      _buildQrcodeCard(),
                      const SizedBox(height: 12),
                      _buildApplyCard(),
                      const SizedBox(height: 16),
                      _buildHistorySection(),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildBalanceCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2E8B57), Color(0xFF3CB371)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('可提现金币', style: TextStyle(color: Colors.white70, fontSize: 13)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.monetization_on_rounded, color: Colors.white, size: 26),
                    const SizedBox(width: 6),
                    Text('$_coins', style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800)),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text('$_coinRate 金币 = 1 元',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  Widget _buildPendingCard() {
    final r = _remaining;
    return Container(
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
              const Text('提现进行中', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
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
          Text('提现 ${_pending!.coinAmount} 金币，应付 ${_pending!.payableAmount.toStringAsFixed(2)} 元（${_pending!.channelLabel}）',
              style: const TextStyle(fontSize: 13)),
          const SizedBox(height: 4),
          const Text('通知人付款后自动到账确认；12小时内未付款将自动失败并退回金币。',
              style: TextStyle(fontSize: 11, color: Colors.grey)),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: _cancel,
              style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('取消提现'),
            ),
          ),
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
          const Text('个人收款码', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          const Text('发起提现前必须上传，通知人将扫码向你付款', style: TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 4),
          const Text('支付宝转账暂未开放，目前仅支持微信', style: TextStyle(fontSize: 12, color: Colors.orange)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _qrcodeSlot('alipay', '支付宝', Icons.account_balance_wallet_outlined, Colors.blue)),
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
                : Center(
                    child: Icon(icon, size: 36, color: Colors.grey.shade400),
                  ),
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
            child: Text(disabled ? '暂未开放' : (has ? '替换' : '上传'), style: const TextStyle(fontSize: 12)),
          ),
        ),
      ],
    );
  }

  Widget _buildApplyCard() {
    final hasPending = _pending != null;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('申请提现', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'alipay', label: Text('支付宝')),
              ButtonSegment(value: 'wechat', label: Text('微信')),
            ],
            selected: {_channel},
            onSelectionChanged: (s) => setState(() => _channel = s.first),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _quickAdd(10), const SizedBox(width: 8),
              _quickAdd(50), const SizedBox(width: 8),
              _quickAdd(100), const SizedBox(width: 8),
              _quickAdd(500),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _amountController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: '提现金币数（${_coinRate.round()} 的倍数）',
              prefixIcon: const Icon(Icons.monetization_on_rounded),
              suffixText: '= ${_inputYuan.toStringAsFixed(2)} 元',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: (hasPending || _submitting) ? null : _apply,
              icon: const Icon(Icons.account_balance_wallet_outlined),
              label: Text(_submitting ? '提交中...' : '申请提现'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          if (hasPending)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text('已有进行中的提现，请先完成或取消', style: TextStyle(fontSize: 11, color: Colors.grey)),
            ),
        ],
      ),
    );
  }

  Widget _quickAdd(int n) {
    return Expanded(
      child: OutlinedButton(
        onPressed: () => _addAmount(n),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Text('+$n', style: const TextStyle(fontSize: 12)),
      ),
    );
  }

  Widget _buildHistorySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 4, bottom: 8),
          child: Text('提现记录', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
        ),
        if (_history.isEmpty)
          const Padding(padding: EdgeInsets.symmetric(vertical: 24), child: Center(child: Text('暂无提现记录', style: TextStyle(color: Colors.grey)))),
        ..._history.map(_buildHistoryItem),
      ],
    );
  }

  Widget _buildHistoryItem(WithdrawRequest r) {
    Color color;
    IconData icon;
    switch (r.status) {
      case 'paid':
        color = Colors.green;
        icon = Icons.check_circle;
        break;
      case 'failed':
        color = Colors.red;
        icon = Icons.cancel;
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
                Text('${r.coinAmount} 金币 → ${r.payableAmount.toStringAsFixed(2)} 元 · ${r.channelLabel}',
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(r.failReason ?? r.statusLabel,
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600), maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          Text(r.statusLabel, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: color)),
        ],
      ),
    );
  }
}
