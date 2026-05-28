import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../config/app_colors.dart';
import '../widgets/gradient_background.dart';

import '../models/user.dart';
import '../services/api_client.dart';
import '../services/coin_service.dart';
import '../services/task/task_tracker.dart';
import '../services/token_storage.dart';
import '../widgets/app_bottom_nav_bar.dart';
import '../widgets/coin_display.dart';

/// 首页：个人问候横幅 + 数据概览 + 功能入口网格。
class HomePlaceholderPage extends StatefulWidget {
  const HomePlaceholderPage({super.key});

  @override
  State<HomePlaceholderPage> createState() => _HomePlaceholderPageState();
}

class _HomePlaceholderPageState extends State<HomePlaceholderPage>
    with WidgetsBindingObserver {
  User? _user;
  int _coins = 0;
  DateTime? _pageEnterTime;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _pageEnterTime = DateTime.now();
    _loadUser();
    _loadCoins();
  }

  Future<void> _loadCoins() async {
    try {
      final balance = await CoinService.I.getBalance();
      if (mounted) setState(() => _coins = balance);
    } catch (_) {}
  }

  @override
  void dispose() {
    _reportStudyTime();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _reportStudyTime();
    } else if (state == AppLifecycleState.resumed) {
      _pageEnterTime = DateTime.now();
    }
  }

  void _reportStudyTime() {
    if (_pageEnterTime != null) {
      final seconds = DateTime.now().difference(_pageEnterTime!).inSeconds;
      TaskTracker.I.onStudyTime(seconds);
      _pageEnterTime = DateTime.now();
    }
  }

  Future<void> _loadUser() async {
    final m = await TokenStorage.I.readUser();
    if (m != null && mounted) {
      final user = User.fromJson(m);
      setState(() => _user = user);
      if (user.realName == null || user.realName!.isEmpty) {
        _showNameSetupDialog();
      }
    }
  }

  Future<void> _showNameSetupDialog() async {
    final controller = TextEditingController();
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('设置你的名字'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('为了更好地展示你的信息，请先设置你的名字。'),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              autofocus: true,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                hintText: '请输入名字',
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              onSubmitted: (_) => _submitName(controller.text.trim(), ctx),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => _submitName(controller.text.trim(), ctx),
            child: const Text('确定'),
          ),
        ],
      ),
    );
    controller.dispose();
  }

  Future<void> _submitName(String name, BuildContext dialogCtx) async {
    if (name.isEmpty) {
      ScaffoldMessenger.of(dialogCtx).showSnackBar(
        const SnackBar(content: Text('名字不能为空')),
      );
      return;
    }
    try {
      final res = await ApiClient.I.dio.put('/auth/profile', data: {
        'realName': name,
      });
      final user = User.fromJson(res.data['data'] as Map<String, dynamic>);
      await TokenStorage.I.writeUser(user.toJson());
      if (mounted) {
        setState(() => _user = user);
      }
      if (dialogCtx.mounted) {
        Navigator.of(dialogCtx).pop();
      }
    } catch (e) {
      if (dialogCtx.mounted) {
        ScaffoldMessenger.of(dialogCtx).showSnackBar(
          SnackBar(content: Text('设置失败: $e')),
        );
      }
    }
  }

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 6) return '夜深了';
    if (h < 11) return '早上好';
    if (h < 13) return '中午好';
    if (h < 18) return '下午好';
    if (h < 22) return '晚上好';
    return '夜深了';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: GradientBackground(
        child: SafeArea(
          child: Column(
            children: [
              _buildTopBar(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    children: [
                      _buildHeroBanner(),
                      const SizedBox(height: 20),
                      _buildStatsRow(),
                      const SizedBox(height: 16),
                      _buildSectionTitle(),
                      const SizedBox(height: 10),
                      _buildFeatureGrid(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 0),
    );
  }

  // ── 顶部栏：问候 + 金币 ─────────────────────────
  Widget _buildTopBar() {
    final name = _user?.displayName ?? '同学';
    final initial = name.substring(0, 1);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
      child: Row(
        children: [
          // 头像
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.primaryDark],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.25),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Center(
              child: Text(
                initial,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // 问候
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _greeting,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textGrey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
              ],
            ),
          ),
          // 金币
          CoinDisplay(
            coins: _coins,
            iconSize: 16,
            fontSize: 13,
          ),
        ],
      ),
    );
  }

  // ── 主横幅卡片（紧凑横向布局）──────────────────────
  Widget _buildHeroBanner() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4A7C59), Color(0xFF3D6B4A)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3D6B4A).withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // 左侧文字区
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.local_fire_department_rounded,
                              size: 12, color: Color(0xFFFFB74D)),
                          SizedBox(width: 3),
                          Text(
                            '今日学习',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  '日积月累，方能厚积薄发。',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '每天进步一点点，未来的自己会感谢现在的努力✨',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // 右侧图标 + 按钮
          Column(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.auto_stories_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () => context.push('/challenge/grade'),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '马上开始',
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF3D6B4A),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(width: 2),
                      Icon(Icons.arrow_forward_rounded,
                          size: 12, color: Color(0xFF3D6B4A)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── 统计卡片行 ──────────────────────────────────
  Widget _buildStatsRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          _StatItem(
            icon: Icons.menu_book_rounded,
            value: '49',
            label: '课文',
            iconBgColor: const Color(0xFFE8F5E9),
            iconColor: const Color(0xFF4CAF50),
          ),
          const SizedBox(width: 12),
          _StatItem(
            icon: Icons.help_outline_rounded,
            value: '225+',
            label: '题目',
            iconBgColor: const Color(0xFFE3F2FD),
            iconColor: const Color(0xFF42A5F5),
          ),
          const SizedBox(width: 12),
          _StatItem(
            icon: Icons.auto_stories_rounded,
            value: '40+',
            label: '诗词',
            iconBgColor: const Color(0xFFF3E5F5),
            iconColor: const Color(0xFFAB47BC),
          ),
        ],
      ),
    );
  }

  // ── 区块标题 ──────────────────────────────────────
  Widget _buildSectionTitle() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          const Text(
            '学习功能',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '挑选一个开始今天的旅程',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textGrey.withOpacity(0.7),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── 2×2 功能卡片 ────────────────────────────────
  Widget _buildFeatureGrid() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _FeatureCard(
                  title: '学习闯关',
                  subtitle: '按课文练习 巩固知识',
                  icon: Icons.school_rounded,
                  cardColor: const Color(0xFF4CAF50),
                  onTap: () => context.push('/challenge/grade'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _FeatureCard(
                  title: '针对练习',
                  subtitle: '古诗巩固·数学计算 专项巩固',
                  icon: Icons.fact_check_rounded,
                  cardColor: const Color(0xFF42A5F5),
                  onTap: () => context.push('/practice'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _FeatureCard(
                  title: '错题训练',
                  subtitle: '智能错题·AI强化训练 巩固薄弱知识',
                  icon: Icons.psychology_alt_rounded,
                  cardColor: const Color(0xFFF39C12),
                  onTap: () => context.push('/wrong-questions'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _FeatureCard(
                  title: '考试试炼',
                  subtitle: '模拟考试·真题练习 检验学习成果',
                  icon: Icons.assignment_turned_in_rounded,
                  cardColor: const Color(0xFFCD853F),
                  onTap: () => context.push('/exam'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────
// 统计小卡片
// ─────────────────────────────────────────────────────

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color iconBgColor;
  final Color iconColor;

  const _StatItem({
    required this.icon,
    required this.value,
    required this.label,
    required this.iconBgColor,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: iconBgColor,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, size: 16, color: iconColor),
            ),
            const SizedBox(height: 5),
            Text(
              value,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: iconColor,
              ),
            ),
            const SizedBox(height: 1),
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                color: AppColors.textGrey,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────
// 功能卡片（白色卡片 + 彩色图标 + 箭头指示）
// ─────────────────────────────────────────────────────

class _FeatureCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color cardColor;
  final VoidCallback onTap;

  const _FeatureCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.cardColor,
    required this.onTap,
  });

  @override
  State<_FeatureCard> createState() => _FeatureCardState();
}

class _FeatureCardState extends State<_FeatureCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        duration: const Duration(milliseconds: 120),
        scale: _pressed ? 0.97 : 1.0,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: widget.cardColor,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: widget.cardColor.withOpacity(_pressed ? 0.15 : 0.3),
                blurRadius: _pressed ? 4 : 12,
                offset: Offset(0, _pressed ? 1 : 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 图标
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  widget.icon,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(height: 10),
              // 标题
              Text(
                widget.title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 2),
              // 副标题
              Text(
                widget.subtitle,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.white.withOpacity(0.75),
                  height: 1.3,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 10),
              // 进入按钮
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '进入',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.9),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 14,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
