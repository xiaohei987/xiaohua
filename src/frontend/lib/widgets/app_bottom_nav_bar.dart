import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../config/app_colors.dart';
import '../services/chat_service.dart';

/// 全局底部导航栏（Claymorphism 风格）
///
/// 在首页、学情分析等主页面共用，保持导航一致性。
class AppBottomNavBar extends StatelessWidget {
  final int currentIndex;
  const AppBottomNavBar({super.key, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    final items = [
      const _NavItemData(
        label: '首页',
        activeIcon: Icons.home_rounded,
        inactiveIcon: Icons.home_outlined,
      ),
      const _NavItemData(
        label: '任务',
        activeIcon: Icons.check_circle_rounded,
        inactiveIcon: Icons.check_circle_outlined,
      ),
      const _NavItemData(
        label: '学情分析',
        activeIcon: Icons.bar_chart_rounded,
        inactiveIcon: Icons.bar_chart_outlined,
      ),
      const _NavItemData(
        label: 'AI老师',
        activeIcon: Icons.smart_toy_rounded,
        inactiveIcon: Icons.smart_toy_outlined,
      ),
      const _NavItemData(
        label: '小银行',
        activeIcon: Icons.account_balance_rounded,
        inactiveIcon: Icons.account_balance_outlined,
      ),
      const _NavItemData(
        label: '设置',
        activeIcon: Icons.settings_rounded,
        inactiveIcon: Icons.settings_outlined,
      ),
    ];

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFDFBF7),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withOpacity(0.9), width: 2),
        boxShadow: [
          const BoxShadow(
            color: Color(0x3D2D1F0A),
            blurRadius: 20,
            spreadRadius: -2,
            offset: Offset(0, 8),
          ),
          BoxShadow(
            color: AppColors.primary.withOpacity(0.10),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
          const BoxShadow(
            color: Color(0x99FFFFFF),
            blurRadius: 4,
            spreadRadius: -1,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 2),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 4),
          child: Row(
            children: List.generate(items.length, (index) {
              final item = items[index];
              final isActive = currentIndex == index;
              return Expanded(
                child: _NavItem(
                  data: item,
                  isActive: isActive,
                  onTap: () => _onTap(context, index),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  void _onTap(BuildContext context, int index) {
    if (index == currentIndex) return;

    switch (index) {
      case 0:
        context.go('/home');
        break;
      case 1:
        context.go('/tasks');
        break;
      case 2:
        context.push('/analytics');
        break;
      case 3:
        _startAiChat(context);
        break;
      case 4:
        context.go('/bank');
        break;
      case 5:
        context.go('/settings');
        break;
      default:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('该功能即将开放，敬请期待~'),
            duration: Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
        break;
    }
  }

  Future<void> _startAiChat(BuildContext context) async {
    try {
      final conv = await ChatService.I.createConversation();
      if (context.mounted) {
        context.push('/chat/${conv.conversationId}');
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('创建对话失败: $e')),
        );
      }
    }
  }
}

class _NavItemData {
  final String label;
  final IconData activeIcon;
  final IconData inactiveIcon;

  const _NavItemData({
    required this.label,
    required this.activeIcon,
    required this.inactiveIcon,
  });
}

class _NavItem extends StatelessWidget {
  final _NavItemData data;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({
    required this.data,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isActive ? AppColors.primary : AppColors.textGrey;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutBack,
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
        decoration: BoxDecoration(
          color: isActive
              ? AppColors.primarySoftBg.withOpacity(0.5)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.15),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                  const BoxShadow(
                    color: Color(0x66FFFFFF),
                    blurRadius: 2,
                    offset: Offset(0, -1),
                  ),
                ]
              : [],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSlide(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutBack,
              offset: isActive ? const Offset(0, -0.15) : Offset.zero,
              child: AnimatedScale(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutBack,
                scale: isActive ? 1.15 : 1.0,
                child: Icon(
                  isActive ? data.activeIcon : data.inactiveIcon,
                  color: color,
                  size: 22,
                ),
              ),
            ),
            const SizedBox(height: 3),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: TextStyle(
                fontSize: 10,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: color,
                letterSpacing: 0.2,
              ),
              child: Text(data.label),
            ),
            const SizedBox(height: 2),
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutBack,
              width: isActive ? 14 : 0,
              height: isActive ? 2.5 : 0,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(1.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
