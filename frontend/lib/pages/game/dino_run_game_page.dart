import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../config/app_colors.dart';

/// 恐龙快跑小游戏 — 仿 Chrome 离线小恐龙
///
/// 纯 Canvas 绘制，无图片资源。点击屏幕跳跃躲避仙人掌，
/// 碰撞后结束，最高分持久化在本地。
class DinoRunGamePage extends StatefulWidget {
  const DinoRunGamePage({super.key});

  @override
  State<DinoRunGamePage> createState() => _DinoRunGamePageState();
}

enum _GameStatus { idle, running, over }

// 世界参数（逻辑单位：dp）
const double _gravity = 2400; // px/s²
const double _jumpVelocity = -820;
const double _dinoX = 48;
const double _dinoW = 34;
const double _dinoH = 44;
const double _baseSpeed = 320;

class _DinoRunGamePageState extends State<DinoRunGamePage>
    with SingleTickerProviderStateMixin {
  static const _prefsKey = 'dino_run_high_score';

  late final Ticker _ticker;
  _GameStatus _status = _GameStatus.idle;

  double _dinoY = 0; // 距地面的高度，0 表示在地面
  double _dinoVy = 0;
  double _speed = _baseSpeed;
  int _score = 0;
  int _highScore = 0;
  double _runPhase = 0; // 跑动腿部动画相位

  final List<_Cactus> _cacti = [];
  double _spawnTimer = 0;

  Duration _lastTime = Duration.zero;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
    _loadHighScore();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  Future<void> _loadHighScore() async {
    try {
      final sp = await SharedPreferences.getInstance();
      if (mounted) {
        setState(() => _highScore = sp.getInt(_prefsKey) ?? 0);
      }
    } catch (_) {}
  }

  Future<void> _saveHighScore() async {
    try {
      final sp = await SharedPreferences.getInstance();
      await sp.setInt(_prefsKey, _highScore);
    } catch (_) {}
  }

  void _onTick(Duration elapsed) {
    final dt = _lastTime == Duration.zero
        ? 0.0
        : (elapsed - _lastTime).inMicroseconds / 1e6;
    _lastTime = elapsed;
    if (dt <= 0) return;

    // 物理与逻辑更新
    _dinoVy += _gravity * dt;
    _dinoY -= _dinoVy * dt;
    if (_dinoY < 0) {
      _dinoY = 0;
      _dinoVy = 0;
    }

    _runPhase += dt * 12;
    _speed = _baseSpeed + (_score / 100).clamp(0, 30) * 12;
    _score = (_score + dt * 10).round();

    // 障碍物生成与移动
    _spawnTimer -= dt;
    if (_spawnTimer <= 0) {
      _cacti.add(_Cactus.random());
      // 距离随速度拉长，保证可通过
      _spawnTimer = (0.9 + (_speed - _baseSpeed) / 900) * (0.7 + _rng.nextDouble() * 0.8);
    }
    for (final c in _cacti) {
      c.x -= _speed * dt;
    }
    _cacti.removeWhere((c) => c.x < -60);

    // 碰撞检测（AABB，稍微收缩判定框提升手感）
    final dinoRect = Rect.fromLTWH(
      _dinoX + 6,
      -_dinoY - _dinoH + 4,
      _dinoW - 12,
      _dinoH - 8,
    );
    for (final c in _cacti) {
      final cactusRect = Rect.fromLTWH(
        c.x + 2,
        -c.height + 3,
        c.width - 4,
        c.height - 6,
      );
      if (dinoRect.overlaps(cactusRect)) {
        _gameOver();
        return;
      }
    }

    if (mounted) setState(() {});
  }

  void _start() {
    _cacti.clear();
    _dinoY = 0;
    _dinoVy = 0;
    _speed = _baseSpeed;
    _score = 0;
    _spawnTimer = 1.2;
    _lastTime = Duration.zero;
    setState(() => _status = _GameStatus.running);
    _ticker.start();
  }

  void _gameOver() {
    _ticker.stop();
    _lastTime = Duration.zero;
    if (_score > _highScore) {
      _highScore = _score;
      _saveHighScore();
    }
    setState(() => _status = _GameStatus.over);
  }

  void _onTap() {
    switch (_status) {
      case _GameStatus.idle:
        _start();
        break;
      case _GameStatus.running:
        if (_dinoY == 0) _dinoVy = _jumpVelocity;
        break;
      case _GameStatus.over:
        _start();
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.readPageBg,
      appBar: AppBar(
        backgroundColor: AppColors.scaffoldBg,
        title: const Text('恐龙快跑'),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: AppColors.primarySoftBg,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                const Icon(Icons.auto_awesome, size: 16, color: AppColors.warning),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'AI 正在后台生成题目，完成后将自动进入答题',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textDark.withOpacity(0.7),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _onTap,
              child: CustomPaint(
                painter: _DinoRunPainter(this),
                size: Size.infinite,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

final _rng = math.Random();

class _Cactus {
  double x; // 由 painter 换算为屏幕坐标
  final double width;
  final double height;

  _Cactus({required this.x, required this.width, required this.height});

  factory _Cactus.random() {
    final roll = _rng.nextDouble();
    if (roll < 0.4) {
      return _Cactus(x: 2000, width: 14, height: 32);
    } else if (roll < 0.75) {
      return _Cactus(x: 2000, width: 18, height: 44);
    } else {
      return _Cactus(x: 2000, width: 38, height: 34);
    }
  }
}

class _DinoRunPainter extends CustomPainter {
  final _DinoRunGamePageState state;

  _DinoRunPainter(this.state);

  @override
  void paint(Canvas canvas, Size size) {
    final groundY = size.height * 0.78;
    const dinoX = _dinoX;
    final dinoScreenY = groundY - _dinoH - state._dinoY;
    // 背景
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = const Color(0xFFF7F3EA),
    );

    // 地面
    final groundPaint = Paint()
      ..color = AppColors.textDark
      ..strokeWidth = 2;
    canvas.drawLine(
      Offset(0, groundY),
      Offset(size.width, groundY),
      groundPaint,
    );
    // 地面虚线纹理，随速度滚动
    final dashPaint = Paint()
      ..color = AppColors.textGrey
      ..strokeWidth = 1;
    final offset = (state._score * state._speed / 10) % 40;
    for (double x = -offset; x < size.width; x += 40) {
      canvas.drawLine(
        Offset(x, groundY + 8),
        Offset(x + 16, groundY + 8),
        dashPaint,
      );
    }

    // 恐龙（像素风矩形组合）
    _drawDino(canvas, Offset(dinoX, dinoScreenY));

    // 仙人掌
    final cactusPaint = Paint()..color = AppColors.secondary;
    for (final c in state._cacti) {
      final rect = Rect.fromLTWH(
        c.x,
        groundY - c.height,
        c.width,
        c.height,
      );
      final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(3));
      canvas.drawRRect(rrect, cactusPaint);
      // 顶部小刺
      final armPaint = Paint()..color = AppColors.secondaryDark;
      if (c.width > 30) {
        canvas.drawRect(
          Rect.fromLTWH(c.x - 5, groundY - c.height * 0.65, 5, 4),
          armPaint,
        );
        canvas.drawRect(
          Rect.fromLTWH(c.x + c.width, groundY - c.height * 0.5, 5, 4),
          armPaint,
        );
      }
    }

    // 分数
    _drawScore(canvas, size);

    // 状态覆盖层
    if (state._status != _GameStatus.running) {
      _drawOverlay(canvas, size);
    }
  }

  void _drawDino(Canvas canvas, Offset topLeft) {
    final paint = Paint()..color = AppColors.textDark;
    // 身体
    canvas.drawRect(
      Rect.fromLTWH(topLeft.dx + 8, topLeft.dy + 10, _dinoW - 14, _dinoH - 18),
      paint,
    );
    // 头
    canvas.drawRect(
      Rect.fromLTWH(topLeft.dx + _dinoW - 16, topLeft.dy, 16, 14),
      paint,
    );
    // 嘴
    canvas.drawRect(
      Rect.fromLTWH(topLeft.dx + _dinoW - 4, topLeft.dy + 6, 6, 4),
      paint,
    );
    // 尾巴
    canvas.drawRect(
      Rect.fromLTWH(topLeft.dx, topLeft.dy + 12, 10, 6),
      paint,
    );
    // 腿部跑动动画
    final stepUp = (state._runPhase.floor() % 2) == 0;
    final legPaint = Paint()..color = AppColors.textDark;
    if (state._dinoY > 0) {
      // 跳跃时双腿收起
      canvas.drawRect(
        Rect.fromLTWH(topLeft.dx + 10, topLeft.dy + _dinoH - 10, 5, 10),
        legPaint,
      );
      canvas.drawRect(
        Rect.fromLTWH(topLeft.dx + 20, topLeft.dy + _dinoH - 10, 5, 10),
        legPaint,
      );
    } else if (stepUp) {
      canvas.drawRect(
        Rect.fromLTWH(topLeft.dx + 10, topLeft.dy + _dinoH - 8, 5, 8),
        legPaint,
      );
      canvas.drawRect(
        Rect.fromLTWH(topLeft.dx + 20, topLeft.dy + _dinoH - 12, 5, 12),
        legPaint,
      );
    } else {
      canvas.drawRect(
        Rect.fromLTWH(topLeft.dx + 10, topLeft.dy + _dinoH - 12, 5, 12),
        legPaint,
      );
      canvas.drawRect(
        Rect.fromLTWH(topLeft.dx + 20, topLeft.dy + _dinoH - 8, 5, 8),
        legPaint,
      );
    }
  }

  void _drawScore(Canvas canvas, Size size) {
    final tp = TextPainter(
      text: TextSpan(
        text: 'HI ${state._highScore.toString().padLeft(5, '0')}  '
            '${state._score.toString().padLeft(5, '0')}',
        style: const TextStyle(
          color: AppColors.textGrey,
          fontSize: 14,
          fontWeight: FontWeight.w700,
          fontFamily: 'monospace',
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    tp.layout();
    tp.paint(canvas, Offset(size.width - tp.width - 16, 16));
  }

  void _drawOverlay(Canvas canvas, Size size) {
    final overlay = Paint()..color = const Color(0x88FAF7F1);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), overlay);

    final String message;
    final String hint;
    switch (state._status) {
      case _GameStatus.idle:
        message = '恐龙快跑';
        hint = '点击屏幕开始，跳跃躲避仙人掌';
      case _GameStatus.over:
        message = '得分 ${state._score}';
        hint = state._score >= state._highScore && state._score > 0
            ? '新纪录！点击屏幕重新开始'
            : '点击屏幕重新开始';
      case _GameStatus.running:
        return;
    }
    final msgTp = TextPainter(
      text: TextSpan(
        text: message,
        style: const TextStyle(
          color: AppColors.textDark,
          fontSize: 28,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    msgTp.layout();
    msgTp.paint(
      canvas,
      Offset((size.width - msgTp.width) / 2, size.height * 0.35),
    );
    final hintTp = TextPainter(
      text: TextSpan(
        text: hint,
        style: const TextStyle(color: AppColors.textGrey, fontSize: 14),
      ),
      textDirection: TextDirection.ltr,
    );
    hintTp.layout();
    hintTp.paint(
      canvas,
      Offset((size.width - hintTp.width) / 2, size.height * 0.35 + 44),
    );
  }

  @override
  bool shouldRepaint(covariant _DinoRunPainter oldDelegate) => true;
}
