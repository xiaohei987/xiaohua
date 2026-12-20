import 'package:flutter/material.dart';
import '../../config/app_colors.dart';
import '../../services/coin_service.dart';
import '../../services/store_service.dart';
import '../../widgets/app_bottom_nav_bar.dart';
import '../../widgets/coin_display.dart';
import '../../widgets/gradient_background.dart';

class StorePage extends StatefulWidget {
  const StorePage({super.key});

  @override
  State<StorePage> createState() => _StorePageState();
}

class _StorePageState extends State<StorePage> {
  int _coins = 0;
  bool _loading = true;
  bool _purchasing = false;

  final List<_StoreItem> _items = [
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
    _loadCoins();
  }

  Future<void> _loadCoins() async {
    try {
      final balance = await CoinService.I.getBalance();
      if (mounted) setState(() { _coins = balance; _loading = false; });
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _onPurchase(_StoreItem item) async {
    if (!item.enabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('该商品暂不支持兑换，敬请期待~')),
      );
      return;
    }
    if (_coins < item.price) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('金币不足，快去完成任务赚取金币吧！')),
      );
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

      final newBalance = await CoinService.I.getBalance();
      if (mounted) {
        setState(() => _coins = newBalance);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('成功兑换「$itemName」，花费 $totalCost 金币！')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('兑换失败: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _purchasing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('兑换中心', style: TextStyle(fontWeight: FontWeight.w700)),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textDark,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(child: CoinDisplay(coins: _coins, fontSize: 16)),
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 3),
      body: GradientBackground(
        child: SafeArea(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 24),
                      ..._items.map((item) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _StoreItemCard(
                              item: item,
                              canAfford: _coins >= item.price && !_purchasing,
                              onTap: _purchasing ? null : () => _onPurchase(item),
                            ),
                          )),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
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
          const Text(
            '我的金币',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.monetization_on_rounded, size: 32, color: Colors.white),
              const SizedBox(width: 8),
              Text(
                '$_coins',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            '完成任务、闯关练习赚取金币',
            style: TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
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
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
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
                        Icon(
                          Icons.monetization_on_rounded,
                          size: 14,
                          color: canAfford ? AppColors.warning : Colors.grey,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${item.price}',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: canAfford ? AppColors.warning : Colors.grey,
                          ),
                        ),
                      ],
                    )
                  : const Text(
                      '暂不支持',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
