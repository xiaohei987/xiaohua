import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../config/app_colors.dart';
import '../../models/bank_account.dart';
import '../../models/bank_transaction.dart';
import '../../services/bank_service.dart';
import '../../services/coin_service.dart';
import '../../services/store_service.dart';
import '../../widgets/app_bottom_nav_bar.dart';
import '../../widgets/gradient_background.dart';

class BankPage extends StatefulWidget {
  const BankPage({super.key});

  @override
  State<BankPage> createState() => _BankPageState();
}

class _BankPageState extends State<BankPage> with SingleTickerProviderStateMixin {
  int _coins = 0;
  BankAccount _account = BankAccount();
  List<BankTransaction> _transactions = [];
  List<Map<String, dynamic>> _inventory = [];
  bool _loading = true;
  bool _purchasing = false;
  bool _transacting = false;
  late TabController _tabController;
  Timer? _effectTimer;
  List<Map<String, dynamic>> _activeEffects = [];
  int _doubleCoinsRemaining = 0; // seconds

  final _depositController = TextEditingController();
  final _withdrawController = TextEditingController();
  String _depositType = 'current';
  String _withdrawType = 'current';

  final List<_StoreItem> _storeItems = [
    const _StoreItem(
      id: 'double_coins_1h',
      name: '双倍金币卡',
      description: '购买后立即激活，1小时内金币收益翻倍',
      price: 50,
      icon: Icons.local_offer_rounded,
      color: AppColors.primary,
      enabled: true,
    ),
    const _StoreItem(
      id: 'hint_pack',
      name: '提示道具包',
      description: '购买得5张提示卡，用于古诗/知识点练习',
      price: 20,
      icon: Icons.lightbulb_rounded,
      color: AppColors.warning,
      enabled: true,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _depositController.dispose();
    _withdrawController.dispose();
    _effectTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadData() async {
    // 金币余额必须优先加载，独立于银行 API
    try {
      final balance = await CoinService.I.getBalance();
      if (mounted) setState(() => _coins = balance);
    } catch (e) {
      // 金币加载失败不影响页面展示
    }

    try {
      final account = await BankService.I.getAccount();
      if (mounted) setState(() => _account = account);
    } catch (e) {
      // 银行账户可能尚未创建
    }

    try {
      final result = await BankService.I.getTransactions(size: 50);
      if (mounted) setState(() => _transactions = result['list'] as List<BankTransaction>);
    } catch (e) {
      // 交易记录可能为空
    }

    try {
      final inventory = await StoreService.I.getInventory();
      if (mounted) setState(() => _inventory = inventory);
    } catch (e) {
      // 背包可能为空
    }

    _loadActiveEffects();

    if (mounted) setState(() => _loading = false);
  }

  Future<void> _loadActiveEffects() async {
    try {
      final effects = await StoreService.I.getActiveEffects();
      if (mounted) {
        setState(() {
          _activeEffects = effects;
          _updateDoubleCoinsRemaining();
        });
        _startEffectTimer();
      }
    } catch (e) {
      // 激活效果加载失败不影响页面
    }
  }

  void _updateDoubleCoinsRemaining() {
    final doubleCoinsEffect = _activeEffects.where(
      (e) => e['effectType'] == 'double_coins',
    );
    int maxRemaining = 0;
    for (final e in doubleCoinsEffect) {
      final seconds = (e['remainingSeconds'] as num?)?.toInt() ?? 0;
      if (seconds > maxRemaining) maxRemaining = seconds;
    }
    _doubleCoinsRemaining = maxRemaining;
  }

  void _startEffectTimer() {
    _effectTimer?.cancel();
    if (_doubleCoinsRemaining <= 0) return;
    _effectTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) { timer.cancel(); return; }
      setState(() {
        _doubleCoinsRemaining--;
      });
      if (_doubleCoinsRemaining <= 0) {
        timer.cancel();
        _loadActiveEffects();
      }
    });
  }

  Future<void> _deposit() async {
    // 请求在途时忽略重复点击：客户端余额校验用的是尚未更新的 _coins，
    // 双击会连发两个请求，只能依赖后端拦截
    if (_transacting) return;
    final amount = int.tryParse(_depositController.text) ?? 0;
    if (amount <= 0) {
      _showSnackBar('请输入有效的存入金额');
      return;
    }
    if (amount > _coins) {
      _showSnackBar('金币余额不足');
      return;
    }
    _transacting = true;
    try {
      final account = await BankService.I.deposit(_depositType, amount);
      _depositController.clear();
      if (mounted) {
        setState(() {
          _account = account;
          _coins -= amount;
        });
        _showSnackBar('成功存入 $amount 金币到${_depositType == 'current' ? '活期' : '定期'}！');
        _refreshTransactions();
      }
    } catch (e) {
      _showSnackBar('存入失败: $e');
    } finally {
      if (mounted) setState(() => _transacting = false);
    }
  }

  Future<void> _withdraw() async {
    if (_transacting) return;
    final amount = int.tryParse(_withdrawController.text) ?? 0;
    if (amount <= 0) {
      _showSnackBar('请输入有效的转出金额');
      return;
    }
    final balance = _withdrawType == 'current'
        ? _account.currentBalance
        : _account.fixedBalance;
    if (amount > balance) {
      _showSnackBar('存款余额不足');
      return;
    }

    // 定期转出需要确认手续费
    if (_withdrawType == 'fixed') {
      final fee = (amount * 0.20).round();
      final actual = amount - fee;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('确认转出'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('转出金额: $amount 金币'),
              Text('手续费 (20%): $fee 金币', style: const TextStyle(color: Colors.red)),
              const Divider(),
              Text('实际到账: $actual 金币', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 8),
              const Text('定期存款转出将收取 20% 手续费，确认继续吗？',
                  style: TextStyle(fontSize: 12, color: Colors.grey)),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('取消')),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('确认转出', style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }

    _transacting = true;
    try {
      final account = await BankService.I.withdraw(_withdrawType, amount);
      _withdrawController.clear();
      if (mounted) {
        final fee = _withdrawType == 'fixed' ? (amount * 0.20).round() : 0;
        final actual = amount - fee;
        setState(() {
          _account = account;
          _coins += actual;
        });
        _showSnackBar('成功转出 $amount 金币${_withdrawType == 'fixed' ? '，扣除手续费 $fee 金币，实际到账 $actual 金币' : ''}！');
        _refreshTransactions();
      }
    } catch (e) {
      _showSnackBar('转出失败: $e');
    } finally {
      if (mounted) setState(() => _transacting = false);
    }
  }

  Future<void> _refreshTransactions() async {
    try {
      final result = await BankService.I.getTransactions(size: 50);
      if (mounted) {
        setState(() => _transactions = result['list'] as List<BankTransaction>);
      }
    } catch (_) {}
  }

  void _showSnackBar(String message) {
    // 页面可能在 await 期间被退出，ScaffoldMessenger.of(context) 会抛错
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('小银行', style: TextStyle(fontWeight: FontWeight.w700)),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textDark,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textGrey,
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          labelStyle: const TextStyle(fontWeight: FontWeight.w700),
          tabs: const [
            Tab(text: '我的资产'),
            Tab(text: '操作'),
            Tab(text: '记录'),
            Tab(text: '兑换'),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 4),
      body: GradientBackground(
        child: SafeArea(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  children: [
                    if (_doubleCoinsRemaining > 0) _buildDoubleCoinsBanner(),
                    Expanded(
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          _buildAssetsTab(),
                          _buildOperationTab(),
                          _buildRecordsTab(),
                          _buildStoreTab(),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  // ── 双倍金币倒计时条 ─────────────────────────────────
  Widget _buildDoubleCoinsBanner() {
    final minutes = _doubleCoinsRemaining ~/ 60;
    final seconds = _doubleCoinsRemaining % 60;
    final timeStr = '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFF9800), Color(0xFFF57C00)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFF57C00).withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.bolt_rounded, size: 20, color: Colors.white),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              '双倍金币生效中',
              style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              timeStr,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w800,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── 我的资产 Tab ───────────────────────────────────
  Widget _buildAssetsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildTotalAssetsCard(),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildAccountCard(
                title: '活期存款',
                balance: _account.currentBalance,
                interest: _account.currentInterest,
                rate: '0.1%',
                color: AppColors.primary,
                icon: Icons.water_drop_outlined,
              )),
              const SizedBox(width: 12),
              Expanded(child: _buildAccountCard(
                title: '定期存款',
                balance: _account.fixedBalance,
                interest: _account.fixedInterest,
                rate: '1%',
                color: const Color(0xFFE67E22),
                icon: Icons.lock_clock_outlined,
              )),
            ],
          ),
          const SizedBox(height: 16),
          _buildNextInterestCard(),
          const SizedBox(height: 16),
          _buildInfoCard(),
        ],
      ),
    );
  }

  Widget _buildTotalAssetsCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2E8B57), Color(0xFF3CB371)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2E8B57).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text(
            '总资产',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.monetization_on_rounded, size: 32, color: Colors.white),
              const SizedBox(width: 8),
              Text(
                _account.totalAssets.toStringAsFixed(2),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '持有金币: $_coins  |  银行存款: ${(_account.currentBalance + _account.fixedBalance).toStringAsFixed(2)}',
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountCard({
    required String title,
    required double balance,
    required double interest,
    required String rate,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 6),
              Text(title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color)),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            balance.toStringAsFixed(2),
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.textDark),
          ),
          const SizedBox(height: 4),
          Text('预计下次利息 +${interest.toStringAsFixed(2)}', style: TextStyle(fontSize: 11, color: Colors.green.shade600)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text('周利率 $rate', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
          ),
        ],
      ),
    );
  }

  Widget _buildNextInterestCard() {
    final nextAt = _account.nextInterestAt;
    final expectedInterest = _account.expectedTotalInterest;
    final hasPayout = nextAt != null && expectedInterest > 0;

    String dateText;
    if (nextAt != null) {
      dateText = '${nextAt.month}月${nextAt.day}日';
    } else {
      dateText = '暂未设置';
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF8E44AD), Color(0xFF9B59B6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF8E44AD).withOpacity(0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.calendar_today_rounded, size: 18, color: Colors.white),
              SizedBox(width: 8),
              Text(
                '下次结息',
                style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dateText,
                    style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    hasPayout ? '每周日结息，整数发金币，零头转存款' : '暂无可发放利息',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
              if (expectedInterest > 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.monetization_on_rounded, size: 16, color: Colors.white),
                      const SizedBox(width: 4),
                      Text(
                        '+${expectedInterest.toStringAsFixed(2)}',
                        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.amber.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.amber.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, size: 16, color: Colors.amber.shade700),
              const SizedBox(width: 6),
              Text('理财说明', style: TextStyle(fontWeight: FontWeight.w700, color: Colors.amber.shade800)),
            ],
          ),
          const SizedBox(height: 8),
          _infoRow('活期存款', '周利率 0.1%，转出免手续费'),
          _infoRow('定期存款', '周利率 1%，转出收取 20% 手续费'),
          _infoRow('利息发放', '每周日结息，整数部分发到金币账户，零头自动转入存款继续计息'),
          _infoRow('转出规则', '转出仅支持整数金额，存款中的零头会继续计息，攒够 1 个即可转出'),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String desc) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$label：', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          Expanded(child: Text(desc, style: TextStyle(fontSize: 12, color: Colors.grey.shade700))),
        ],
      ),
    );
  }

  // ── 操作 Tab ──────────────────────────────────────
  Widget _buildOperationTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildActionCard(
            title: '存入金币',
            subtitle: '将金币存入银行赚取利息',
            controller: _depositController,
            typeValue: _depositType,
            onTypeChanged: (v) => setState(() => _depositType = v!),
            onSubmit: _deposit,
            submitLabel: '存入',
            submitColor: AppColors.primary,
          ),
          const SizedBox(height: 16),
          _buildActionCard(
            title: '转出金币',
            subtitle: _withdrawType == 'current'
                ? '活期转出免手续费'
                : '定期转出收取 20% 手续费',
            controller: _withdrawController,
            typeValue: _withdrawType,
            onTypeChanged: (v) => setState(() => _withdrawType = v!),
            onSubmit: _withdraw,
            submitLabel: '转出',
            submitColor: const Color(0xFFE67E22),
            warningText: _withdrawType == 'fixed' ? '注意：定期转出将收取 20% 手续费' : null,
          ),
          const SizedBox(height: 16),
          _buildWithdrawButton(),
          const SizedBox(height: 16),
          _buildLoanButton(),
        ],
      ),
    );
  }

  Widget _buildActionCard({
    required String title,
    required String subtitle,
    required TextEditingController controller,
    required String typeValue,
    required ValueChanged<String?> onTypeChanged,
    required VoidCallback onSubmit,
    required String submitLabel,
    required Color submitColor,
    String? warningText,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textDark)),
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.textGrey)),
          if (warningText != null) ...[
            const SizedBox(height: 6),
            Text(warningText, style: const TextStyle(fontSize: 12, color: Colors.red, fontWeight: FontWeight.w600)),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'current', label: Text('活期')),
                    ButtonSegment(value: 'fixed', label: Text('定期')),
                  ],
                  selected: {typeValue},
                  onSelectionChanged: (set) => onTypeChanged(set.first),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: '请输入金额',
              prefixIcon: const Icon(Icons.monetization_on_rounded),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onSubmit,
              style: ElevatedButton.styleFrom(
                backgroundColor: submitColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(submitLabel, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWithdrawButton() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('提现', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textDark)),
          const SizedBox(height: 4),
          const Text('将金币提现到支付宝/微信', style: TextStyle(fontSize: 12, color: AppColors.textGrey)),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => context.push('/withdraw'),
              icon: const Icon(Icons.account_balance_wallet_outlined),
              label: const Text('申请提现'),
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

  Widget _buildLoanButton() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('借款', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textDark)),
          const SizedBox(height: 4),
          const Text('凭信用额度借款，按周分期用金币偿还', style: TextStyle(fontSize: 12, color: AppColors.textGrey)),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => context.push('/loan'),
              icon: const Icon(Icons.credit_score_rounded),
              label: const Text('申请借款'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7B5EA7),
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

  // ── 记录 Tab ──────────────────────────────────────
  Widget _buildRecordsTab() {
    if (_transactions.isEmpty) {
      return const Center(child: Text('暂无交易记录', style: TextStyle(color: Colors.grey)));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _transactions.length,
      itemBuilder: (context, index) {
        final tx = _transactions[index];
        return _buildTransactionItem(tx);
      },
    );
  }

  Widget _buildTransactionItem(BankTransaction tx) {
    Color iconColor;
    IconData icon;
    String amountText;

    switch (tx.txType) {
      case 'deposit':
        iconColor = Colors.green;
        icon = Icons.arrow_downward;
        amountText = '+${tx.amount.toStringAsFixed(0)}';
        break;
      case 'withdraw':
        iconColor = Colors.orange;
        icon = Icons.arrow_upward;
        amountText = '-${tx.amount.toStringAsFixed(0)}';
        break;
      case 'interest_current':
      case 'interest_fixed':
        iconColor = AppColors.primary;
        icon = Icons.trending_up;
        amountText = '+${tx.interestEarned.toStringAsFixed(2)}';
        break;
      default:
        iconColor = Colors.grey;
        icon = Icons.swap_horiz;
        amountText = tx.amount.toStringAsFixed(0);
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
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 20, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${tx.typeLabel} · ${tx.accountLabel}',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  tx.description,
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                amountText,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: iconColor,
                ),
              ),
              if (tx.fee > 0)
                Text(
                  '手续费 ${tx.fee.toStringAsFixed(0)}',
                  style: const TextStyle(fontSize: 10, color: Colors.red),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // ── 兑换 Tab ──────────────────────────────────────
  Widget _buildStoreTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.primaryDark],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                const Text('我的金币', style: TextStyle(color: Colors.white70, fontSize: 14)),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.monetization_on_rounded, size: 28, color: Colors.white),
                    const SizedBox(width: 8),
                    Text('$_coins', style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w800)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          if (_inventory.isNotEmpty) ...[
            _buildInventorySection(),
            const SizedBox(height: 20),
          ],
          ..._storeItems.map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _StoreItemCard(
              item: item,
              canAfford: _coins >= item.price && !_purchasing,
              onTap: _purchasing ? null : () => _onPurchase(item),
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildInventorySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 4,
              height: 16,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              '我的背包',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textDark),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ..._inventory.map((item) {
          final name = item['name'] as String? ?? '未知道具';
          final quantity = (item['quantity'] as num?)?.toInt() ?? 0;
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.92),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(Icons.inventory_2_outlined, size: 20, color: AppColors.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    name,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'x$quantity',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Future<void> _onPurchase(_StoreItem item) async {
    if (!item.enabled) {
      _showSnackBar('该商品暂不支持兑换，敬请期待~');
      return;
    }
    if (_coins < item.price) {
      _showSnackBar('金币不足，快去完成任务赚取金币吧！');
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('确认兑换'),
        content: Text('确定花费 ${item.price} 金币兑换「${item.name}」吗？'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('取消')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('确认', style: TextStyle(color: AppColors.primary)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _purchasing = true);
    try {
      final result = await StoreService.I.purchase(item.id);
      final itemName = result['itemName'] as String? ?? item.name;
      final totalCost = (result['totalCost'] as num?)?.toInt() ?? item.price;

      // 刷新金币和背包
      final newBalance = await CoinService.I.getBalance();
      final inventory = await StoreService.I.getInventory();

      if (mounted) {
        setState(() {
          _coins = newBalance;
          _inventory = inventory;
        });
        _loadActiveEffects();
        _showSnackBar('成功兑换「$itemName」，花费 $totalCost 金币！');
      }
    } catch (e) {
      if (mounted) _showSnackBar('兑换失败: $e');
    } finally {
      if (mounted) setState(() => _purchasing = false);
    }
  }
}

class _StoreItem {
  final String id;
  final String name;
  final String description;
  final int price;
  final IconData icon;
  final Color color;
  final bool enabled;
  const _StoreItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.icon,
    required this.color,
    this.enabled = true,
  });
}

class _StoreItemCard extends StatelessWidget {
  final _StoreItem item;
  final bool canAfford;
  final VoidCallback? onTap;

  const _StoreItemCard({
    required this.item,
    required this.canAfford,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.92),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: item.color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              alignment: Alignment.center,
              child: Icon(item.icon, size: 26, color: item.color),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textDark),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.description,
                    style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: item.enabled
                    ? (canAfford ? AppColors.warning.withOpacity(0.12) : Colors.grey.shade100)
                    : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: item.enabled
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.monetization_on_rounded, size: 14, color: canAfford ? AppColors.warning : Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          '${item.price}',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: canAfford ? AppColors.warning : Colors.grey),
                        ),
                      ],
                    )
                  : const Text(
                      '暂不支持',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
