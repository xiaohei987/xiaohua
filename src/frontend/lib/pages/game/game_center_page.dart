import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../config/app_colors.dart';

/// 小游戏中心 — AI 生成题目等待期间可来此玩小游戏
///
/// 目前只有一款"恐龙快跑"，后续新增游戏在 _games 中追加即可。
class GameCenterPage extends StatefulWidget {
  const GameCenterPage({super.key});

  @override
  State<GameCenterPage> createState() => _GameCenterPageState();
}

class _GameEntry {
  final String emoji;
  final String name;
  final String description;
  final String route;
  final String highScoreKey;

  const _GameEntry({
    required this.emoji,
    required this.name,
    required this.description,
    required this.route,
    required this.highScoreKey,
  });
}

const _games = [
  _GameEntry(
    emoji: '🦖',
    name: '恐龙快跑',
    description: '点击屏幕跳跃，躲避仙人掌，坚持得更远',
    route: '/game/dino-run',
    highScoreKey: 'dino_run_high_score',
  ),
];

class _GameCenterPageState extends State<GameCenterPage> {
  final Map<String, int> _highScores = {};

  @override
  void initState() {
    super.initState();
    _loadHighScores();
  }

  Future<void> _loadHighScores() async {
    try {
      final sp = await SharedPreferences.getInstance();
      if (!mounted) return;
      setState(() {
        for (final g in _games) {
          _highScores[g.highScoreKey] = sp.getInt(g.highScoreKey) ?? 0;
        }
      });
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: AppColors.scaffoldBg,
        title: const Text('小游戏'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primarySoftBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.auto_awesome,
                    size: 18, color: AppColors.warning),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'AI 正在后台生成题目，生成完成后将自动进入答题',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textDark.withOpacity(0.75),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ..._games.map(_buildGameCard),
          const SizedBox(height: 24),
          const Center(
            child: Text(
              '更多小游戏敬请期待',
              style: TextStyle(fontSize: 12, color: AppColors.textGrey),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameCard(_GameEntry game) {
    final highScore = _highScores[game.highScoreKey] ?? 0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => context.push(game.route),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.secondarySoftBg,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    game.emoji,
                    style: const TextStyle(fontSize: 28),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        game.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        game.description,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textGrey,
                        ),
                      ),
                      if (highScore > 0) ...[
                        const SizedBox(height: 4),
                        Text(
                          '最高分 $highScore',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textLink,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  color: AppColors.textGrey,
                  size: 22,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
