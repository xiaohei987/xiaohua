import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../config/app_colors.dart';

/// 恐龙快跑小游戏 — 仿 Chrome 离线小恐龙
///
/// 进入时锁定横屏并隐藏系统栏，退出（含生成完成后自动关闭）时恢复。
/// 点屏幕左侧跳跃、按住右侧下蹲；速度随分数加快，200 分后出现翼龙。
class DinoRunGamePage extends StatefulWidget {
  const DinoRunGamePage({super.key});

  @override
  State<DinoRunGamePage> createState() => _DinoRunGamePageState();
}

enum _GameStatus { idle, running, over }

// 世界参数（逻辑单位：dp）
const double _gravity = 2600; // px/s²
const double _jumpVelocity = -880;
const double _dinoW = 36;
const double _dinoH = 46;
const double _duckH = 26;
const double _baseSpeed = 340;
const double _maxSpeed = 760;
const double _birdW = 38;
const double _birdH = 24;

class _DinoRunGamePageState extends State<DinoRunGamePage>
    with SingleTickerProviderStateMixin {
  static const _prefsKey = 'dino_run_high_score';

  late final Ticker _ticker;
  _GameStatus _status = _GameStatus.idle;

  double _dinoY = 0; // 距地面的高度，0 表示在地面
  double _dinoVy = 0;
  bool _ducking = false;
  double _speed = _baseSpeed;
  double _scoreF = 0; // 分数累加值（每帧增量小于 1，不能过早取整）
  int _score = 0;
  int _nextMilestone = 100;
  int _highScore = 0;
  bool _newRecord = false;
  double _runPhase = 0; // 跑动腿部动画相位
  double _flashTimer = 0; // 每 100 分的提示闪烁剩余时间

  final List<_Cactus> _cacti = [];
  final List<_Bird> _birds = [];
  final List<_Cloud> _clouds = [];
  double _spawnTimer = 0;
  double _cloudTimer = 0;

  Duration _lastTime = Duration.zero;
  double _areaWidth = 0; // 游戏区域宽度，绘制与碰撞共用同一恐龙横坐标

  /// 恐龙屏幕横坐标（绘制与碰撞判定保持一致）
  double get _dinoScreenX =>
      _areaWidth <= 0 ? 30 : math.max(30.0, _areaWidth * 0.08);

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _loadHighScore();
  }

  @override
  void dispose() {
    _ticker.dispose();
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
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
    var dt = _lastTime == Duration.zero
        ? 0.0
        : (elapsed - _lastTime).inMicroseconds / 1e6;
    _lastTime = elapsed;
    if (dt <= 0) return;
    dt = math.min(dt, 1 / 30); // 切后台回来时避免大步长穿模

    // 物理与逻辑更新
    if (!_ducking || _dinoY > 0) {
      _dinoVy += _gravity * dt;
      _dinoY -= _dinoVy * dt;
      if (_dinoY < 0) {
        _dinoY = 0;
        _dinoVy = 0;
      }
    }

    _runPhase += dt * 12;
    _speed = math.min(_maxSpeed, _baseSpeed + _scoreF * 0.55);
    _scoreF += dt * 10;
    _score = _scoreF.round();
    if (_score >= _nextMilestone) {
      _flashTimer = 1.0;
      _nextMilestone += 100;
      HapticFeedback.selectionClick();
    }
    if (_flashTimer > 0) _flashTimer -= dt;

    // 云（慢速视差）
    _cloudTimer -= dt;
    if (_cloudTimer <= 0) {
      _clouds.add(_Cloud(math.max(2000.0, _areaWidth + 100)));
      _cloudTimer = 2 + _rng.nextDouble() * 3;
    }
    for (final c in _clouds) {
      c.x -= _speed * 0.18 * dt;
    }
    _clouds.removeWhere((c) => c.x < -120);

    // 障碍物生成与移动（按距离控制间隔，保证可通过）
    _spawnTimer -= dt;
    if (_spawnTimer <= 0) {
      final gapDist = 400 + _rng.nextDouble() * 460;
      _spawnTimer = gapDist / _speed;
      final spawnX = math.max(2000.0, _areaWidth + 100);
      if (_score > 200 && _rng.nextDouble() < 0.3) {
        _birds.add(_Bird.random(spawnX));
      } else {
        _cacti.add(_Cactus.random(spawnX));
      }
    }
    for (final c in _cacti) {
      c.x -= _speed * dt;
    }
    for (final b in _birds) {
      b.x -= _speed * 1.12 * dt;
      b.phase += dt * 9;
    }
    _cacti.removeWhere((c) => c.x < -80);
    _birds.removeWhere((b) => b.x < -80);

    // 碰撞检测（AABB，稍微收缩判定框提升手感）
    final dinoH = _ducking && _dinoY == 0 ? _duckH : _dinoH;
    final dinoRect = Rect.fromLTWH(
      _dinoScreenX + 6,
      -_dinoY - dinoH + 4,
      _dinoW - 12,
      dinoH - 8,
    );
    for (final c in _cacti) {
      final cactusRect = Rect.fromLTWH(
        c.x + 3,
        -c.height + 3,
        c.width - 6,
        c.height - 6,
      );
      if (dinoRect.overlaps(cactusRect)) {
        _gameOver();
        return;
      }
    }
    for (final b in _birds) {
      final birdRect = Rect.fromLTWH(
        b.x + 5,
        -b.dy - _birdH / 2 + 4,
        _birdW - 10,
        _birdH - 8,
      );
      if (dinoRect.overlaps(birdRect)) {
        _gameOver();
        return;
      }
    }

    if (mounted) setState(() {});
  }

  void _start() {
    _cacti.clear();
    _birds.clear();
    _dinoY = 0;
    _dinoVy = 0;
    _ducking = false;
    _speed = _baseSpeed;
    _scoreF = 0;
    _score = 0;
    _nextMilestone = 100;
    _newRecord = false;
    _flashTimer = 0;
    _spawnTimer = 1.4;
    _lastTime = Duration.zero;
    setState(() => _status = _GameStatus.running);
    _ticker.start();
  }

  void _gameOver() {
    _ticker.stop();
    _lastTime = Duration.zero;
    _ducking = false;
    if (_score > _highScore) {
      _highScore = _score;
      _newRecord = true;
      _saveHighScore();
    }
    HapticFeedback.heavyImpact();
    setState(() => _status = _GameStatus.over);
  }

  void _onLeftTap() {
    switch (_status) {
      case _GameStatus.idle:
      case _GameStatus.over:
        _start();
        break;
      case _GameStatus.running:
        if (_dinoY == 0 && !_ducking) {
          _dinoVy = _jumpVelocity;
          HapticFeedback.selectionClick();
        }
        break;
    }
  }

  void _setDuck(bool duck) {
    if (_status == _GameStatus.running && _ducking != duck) {
      setState(() => _ducking = duck && _dinoY == 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.readPageBg,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              color: AppColors.primarySoftBg,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Row(
                children: [
                  const Icon(Icons.auto_awesome,
                      size: 13, color: AppColors.warning),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      'AI 正在后台生成题目，完成后将自动进入答题',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textDark.withOpacity(0.7),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.pop(),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(44, 28),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text('退出游戏', style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
            ),
            Expanded(child: _buildGameArea()),
          ],
        ),
      ),
    );
  }

  Widget _buildGameArea() {
    return LayoutBuilder(
      builder: (boxCtx, constraints) {
        final width = constraints.maxWidth;
        if (_areaWidth != width) _areaWidth = width;
        return Listener(
          onPointerDown: (e) {
            final box = boxCtx.findRenderObject() as RenderBox;
            final dx = box.globalToLocal(e.position).dx;
            if (dx > width * 0.66) {
              _setDuck(true);
            } else {
              _onLeftTap();
            }
          },
          onPointerUp: (_) => _setDuck(false),
          onPointerCancel: (_) => _setDuck(false),
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _DinoRunPainter(this),
                  size: Size.infinite,
                ),
              ),
              if (_status != _GameStatus.running)
                Positioned.fill(child: _buildOverlay()),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOverlay() {
    final bool idle = _status == _GameStatus.idle;
    return Container(
      color: const Color(0x66FAF7F1),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (idle) ...[
              Text(
                '🦖 恐龙快跑',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                  shadows: [
                    Shadow(color: Colors.white.withOpacity(0.8), blurRadius: 12),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ] else ...[
              Text(
                '得分 $_score',
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 6),
              if (_newRecord)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoftBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    '🎉 新纪录！',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textLink,
                    ),
                  ),
                ),
              const SizedBox(height: 10),
            ],
            const Text(
              '点左侧跳跃 · 按住右侧下蹲躲避翼龙',
              style: TextStyle(fontSize: 13, color: AppColors.textGrey),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: _start,
              icon: const Icon(Icons.play_arrow, size: 20),
              label: Text(idle ? '开始游戏' : '重新开始'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.secondary,
                foregroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 6),
            TextButton(
              onPressed: () => context.pop(),
              child: const Text('返回小游戏',
                  style: TextStyle(fontSize: 13, color: AppColors.textGrey)),
            ),
          ],
        ),
      ),
    );
  }
}

// 恐龙横坐标由 _dinoScreenX 依据游戏区域宽度计算

final _rng = math.Random();

class _Cactus {
  double x;
  final double width;
  final double height;

  _Cactus({required this.x, required this.width, required this.height});

  factory _Cactus.random(double spawnX) {
    final roll = _rng.nextDouble();
    if (roll < 0.4) {
      return _Cactus(x: spawnX, width: 14, height: 34);
    } else if (roll < 0.75) {
      return _Cactus(x: spawnX, width: 20, height: 48);
    } else {
      return _Cactus(x: spawnX, width: 42, height: 36);
    }
  }
}

class _Bird {
  double x;
  /// 鸟中心距地面的高度：低位需跳过，中位需下蹲钻过
  final double dy;
  double phase = 0;

  _Bird({required this.x, required this.dy});

  factory _Bird.random(double spawnX) {
    return _Bird(
      x: spawnX,
      dy: _rng.nextBool() ? 12 : 46,
    );
  }
}

class _Cloud {
  double x;
  final double y = 30 + _rng.nextDouble() * 90;
  final double scale = 0.7 + _rng.nextDouble() * 0.6;

  _Cloud(this.x);
}

class _DinoRunPainter extends CustomPainter {
  final _DinoRunGamePageState state;

  _DinoRunPainter(this.state);

  @override
  void paint(Canvas canvas, Size size) {
    final groundY = size.height * 0.8;
    final dinoX = state._dinoScreenX;
    final dinoH =
        state._ducking && state._dinoY == 0 ? _duckH : _dinoH;
    final dinoScreenY = groundY - dinoH - state._dinoY;

    // 天空
    final skyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFEAF4EF), Color(0xFFF7F3EA)],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, skyPaint);

    // 太阳
    canvas.drawCircle(
      Offset(size.width - 70, 40),
      22,
      Paint()..color = const Color(0x33E89A3D),
    );
    canvas.drawCircle(
      Offset(size.width - 70, 40),
      14,
      Paint()..color = const Color(0x66E89A3D),
    );

    // 远山
    final hillPaint = Paint()..color = const Color(0xFFDCE8DC);
    final hillShift = (state._score * 0.6) % 200;
    for (double hx = -hillShift; hx < size.width + 200; hx += 200) {
      final path = Path()
        ..moveTo(hx, groundY)
        ..lineTo(hx + 70, groundY - 42)
        ..lineTo(hx + 140, groundY)
        ..close();
      canvas.drawPath(path, hillPaint);
    }

    // 云
    final cloudPaint = Paint()..color = Colors.white.withOpacity(0.9);
    for (final c in state._clouds) {
      final cy = c.y;
      canvas.drawCircle(Offset(c.x, cy), 12 * c.scale, cloudPaint);
      canvas.drawCircle(Offset(c.x + 14 * c.scale, cy + 3), 9 * c.scale,
          cloudPaint);
      canvas.drawCircle(Offset(c.x - 13 * c.scale, cy + 4), 8 * c.scale,
          cloudPaint);
    }

    // 地面
    canvas.drawLine(
      Offset(0, groundY),
      Offset(size.width, groundY),
      Paint()
        ..color = AppColors.textDark
        ..strokeWidth = 2,
    );
    // 地面虚线与石子，随速度滚动
    final dashPaint = Paint()
      ..color = AppColors.textGrey
      ..strokeWidth = 1;
    final offset = (state._score * state._speed / 10) % 44;
    for (double x = -offset; x < size.width; x += 44) {
      canvas.drawLine(
        Offset(x, groundY + 9),
        Offset(x + 18, groundY + 9),
        dashPaint,
      );
      canvas.drawCircle(
        Offset(x + 30, groundY + 16),
        1.6,
        dashPaint,
      );
    }

    // 仙人掌
    final cactusPaint = Paint()..color = AppColors.secondary;
    final armPaint = Paint()..color = AppColors.secondaryDark;
    for (final c in state._cacti) {
      final rect = Rect.fromLTWH(c.x, groundY - c.height, c.width, c.height);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(3)),
        cactusPaint,
      );
      if (c.width > 30) {
        canvas.drawRect(
          Rect.fromLTWH(c.x - 6, groundY - c.height * 0.68, 6, 5),
          armPaint,
        );
        canvas.drawRect(
          Rect.fromLTWH(c.x + c.width, groundY - c.height * 0.52, 6, 5),
          armPaint,
        );
      } else {
        canvas.drawRect(
          Rect.fromLTWH(c.x - 4, groundY - c.height * 0.62, 4, 4),
          armPaint,
        );
        canvas.drawRect(
          Rect.fromLTWH(c.x + c.width, groundY - c.height * 0.48, 4, 4),
          armPaint,
        );
      }
    }

    // 翼龙（翅膀扇动）
    final birdPaint = Paint()..color = AppColors.subjectHistory;
    for (final b in state._birds) {
      final cy = groundY - b.dy;
      final flap = math.sin(b.phase) * 9;
      // 身体
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(b.x + 6, cy - 7, _birdW - 12, 14),
          const Radius.circular(6),
        ),
        birdPaint,
      );
      // 头与喙
      canvas.drawRect(
        Rect.fromLTWH(b.x, cy - 5, 8, 7),
        birdPaint,
      );
      canvas.drawRect(
        Rect.fromLTWH(b.x - 5, cy - 2, 6, 3),
        birdPaint,
      );
      // 翅膀
      final wing = Path()
        ..moveTo(b.x + _birdW / 2 - 4, cy)
        ..lineTo(b.x + _birdW / 2 + 8, cy - 10 - flap)
        ..lineTo(b.x + _birdW / 2 + 16, cy - 2 - flap / 2)
        ..close();
      canvas.drawPath(wing, birdPaint);
    }

    // 恐龙
    _drawDino(canvas, Offset(dinoX, dinoScreenY), dinoH);

    // 分数
    _drawScore(canvas, size);
  }

  void _drawDino(Canvas canvas, Offset topLeft, double dinoH) {
    final paint = Paint()..color = AppColors.textDark;
    final ducking = dinoH == _duckH;

    if (ducking) {
      // 下蹲姿态：贴地扁长
      canvas.drawRect(
        Rect.fromLTWH(topLeft.dx, topLeft.dy + 4, _dinoW + 14, dinoH - 8),
        paint,
      );
      // 头在右前
      canvas.drawRect(
        Rect.fromLTWH(
            topLeft.dx + _dinoW + 4, topLeft.dy + 2, 16, 13),
        paint,
      );
      canvas.drawRect(
        Rect.fromLTWH(
            topLeft.dx + _dinoW + 18, topLeft.dy + 8, 7, 4),
        paint,
      );
      _drawEye(canvas, topLeft.dx + _dinoW + 14, topLeft.dy + 4);
      // 后腿
      canvas.drawRect(
        Rect.fromLTWH(topLeft.dx + 8, topLeft.dy + dinoH - 6, 5, 6),
        paint,
      );
      canvas.drawRect(
        Rect.fromLTWH(topLeft.dx + 22, topLeft.dy + dinoH - 6, 5, 6),
        paint,
      );
      return;
    }

    // 身体
    canvas.drawRect(
      Rect.fromLTWH(topLeft.dx + 8, topLeft.dy + 12, _dinoW - 14, dinoH - 20),
      paint,
    );
    // 脖子
    canvas.drawRect(
      Rect.fromLTWH(topLeft.dx + _dinoW - 14, topLeft.dy + 6, 8, 10),
      paint,
    );
    // 头与嘴
    canvas.drawRect(
      Rect.fromLTWH(topLeft.dx + _dinoW - 16, topLeft.dy, 16, 13),
      paint,
    );
    canvas.drawRect(
      Rect.fromLTWH(topLeft.dx + _dinoW - 2, topLeft.dy + 6, 8, 4),
      paint,
    );
    _drawEye(canvas, topLeft.dx + _dinoW - 8, topLeft.dy + 3);
    // 尾巴
    canvas.drawRect(
      Rect.fromLTWH(topLeft.dx, topLeft.dy + 14, 10, 6),
      paint,
    );
    // 腿部跑动动画
    final stepUp = (state._runPhase.floor() % 2) == 0;
    final legPaint = paint;
    if (state._dinoY > 0) {
      // 跳跃时双腿收起
      canvas.drawRect(
        Rect.fromLTWH(topLeft.dx + 10, topLeft.dy + dinoH - 10, 6, 10),
        legPaint,
      );
      canvas.drawRect(
        Rect.fromLTWH(topLeft.dx + 21, topLeft.dy + dinoH - 10, 6, 10),
        legPaint,
      );
    } else if (stepUp) {
      canvas.drawRect(
        Rect.fromLTWH(topLeft.dx + 10, topLeft.dy + dinoH - 8, 6, 8),
        legPaint,
      );
      canvas.drawRect(
        Rect.fromLTWH(topLeft.dx + 21, topLeft.dy + dinoH - 13, 6, 13),
        legPaint,
      );
    } else {
      canvas.drawRect(
        Rect.fromLTWH(topLeft.dx + 10, topLeft.dy + dinoH - 13, 6, 13),
        legPaint,
      );
      canvas.drawRect(
        Rect.fromLTWH(topLeft.dx + 21, topLeft.dy + dinoH - 8, 6, 8),
        legPaint,
      );
    }
  }

  void _drawEye(Canvas canvas, double x, double y) {
    canvas.drawRect(
      Rect.fromLTWH(x, y, 5, 5),
      Paint()..color = Colors.white,
    );
    canvas.drawRect(
      Rect.fromLTWH(x + 2.5, y + 1, 2.5, 2.5),
      Paint()..color = AppColors.textDark,
    );
  }

  void _drawScore(Canvas canvas, Size size) {
    final blink = state._flashTimer > 0 &&
        (state._flashTimer * 6).floor() % 2 == 0;
    final color = blink ? Colors.transparent : AppColors.textGrey;
    final tp = TextPainter(
      text: TextSpan(
        text: 'HI ${state._highScore.toString().padLeft(5, '0')}  '
            '${state._score.toString().padLeft(5, '0')}',
        style: TextStyle(
          color: color,
          fontSize: 15,
          fontWeight: FontWeight.w700,
          fontFamily: 'monospace',
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    tp.layout();
    tp.paint(canvas, Offset(size.width - tp.width - 16, 14));
  }

  @override
  bool shouldRepaint(covariant _DinoRunPainter oldDelegate) => true;
}
