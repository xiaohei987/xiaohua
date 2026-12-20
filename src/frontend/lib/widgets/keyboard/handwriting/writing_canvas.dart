import 'dart:async';
import 'package:flutter/material.dart';
import '../../../config/app_colors.dart';

/// 笔画数据点。
class _StrokePoint {
  final double x;
  final double y;

  _StrokePoint(this.x, this.y);
}

/// 单笔画。
class _Stroke {
  final List<_StrokePoint> points;

  _Stroke() : points = [];
}

/// 手写画板 Widget。
///
/// 使用 Listener 捕获原始指针事件，提高采样频率减少断笔。
/// 多笔画输入，笔画间隔超过指定时间自动触发识别。
/// 提供清除和撤销功能。笔迹使用 Catmull-Rom 样条平滑。
class WritingCanvas extends StatefulWidget {
  /// 书写完成（超时自动触发）的回调。
  final VoidCallback? onStrokeComplete;

  /// 笔画间隔超时时间（毫秒），超时后触发识别。
  final int strokeTimeout;

  /// 画笔颜色。
  final Color strokeColor;

  /// 画笔宽度。
  final double strokeWidth;

  const WritingCanvas({
    super.key,
    this.onStrokeComplete,
    this.strokeTimeout = 1200,
    this.strokeColor = AppColors.textDark,
    this.strokeWidth = 3.5,
  });

  @override
  State<WritingCanvas> createState() => WritingCanvasState();
}

/// 暴露 State 以便外部调用 clear/undo。
class WritingCanvasState extends State<WritingCanvas> {
  final List<_Stroke> _strokes = [];
  _Stroke? _currentStroke;
  Timer? _strokeTimer;

  /// 最小点间距（像素），低于此阈值的移动不计入，减少手指抖动导致的断笔。
  static const double _minPointDistance = 2.0;

  /// 获取所有笔画数据（归一化坐标），供识别引擎使用。
  /// 每个笔画是一个 List<Offset>，坐标归一化到 [0, 1]。
  List<List<Offset>> getStrokeData() {
    if (_strokes.isEmpty) return [];
    if (_currentStroke != null && _currentStroke!.points.isNotEmpty) {
      return _normalizedStrokes([..._strokes, _currentStroke!]);
    }
    return _normalizedStrokes(_strokes);
  }

  List<List<Offset>> _normalizedStrokes(List<_Stroke> strokes) {
    // 找到边界
    double minX = double.infinity, minY = double.infinity;
    double maxX = double.negativeInfinity, maxY = double.negativeInfinity;

    for (final stroke in strokes) {
      for (final p in stroke.points) {
        if (p.x < minX) minX = p.x;
        if (p.y < minY) minY = p.y;
        if (p.x > maxX) maxX = p.x;
        if (p.y > maxY) maxY = p.y;
      }
    }

    if (minX == double.infinity) return [];

    final rangeX = maxX - minX;
    final rangeY = maxY - minY;
    // 避免除以零
    final scaleX = rangeX > 0 ? rangeX : 1.0;
    final scaleY = rangeY > 0 ? rangeY : 1.0;

    return strokes.map((stroke) {
      return stroke.points.map((p) {
        return Offset(
          (p.x - minX) / scaleX,
          (p.y - minY) / scaleY,
        );
      }).toList();
    }).toList();
  }

  /// 清空画板。
  void clear() {
    _strokeTimer?.cancel();
    setState(() {
      _strokes.clear();
      _currentStroke = null;
    });
  }

  /// 撤销最后一笔。
  void undo() {
    if (_strokes.isEmpty) return;
    _strokeTimer?.cancel();
    setState(() {
      _strokes.removeLast();
    });
    // 重新开始计时
    _restartTimer();
  }

  void _restartTimer() {
    _strokeTimer?.cancel();
    _strokeTimer = Timer(
      Duration(milliseconds: widget.strokeTimeout),
      () {
        if (_strokes.isNotEmpty) {
          widget.onStrokeComplete?.call();
        }
      },
    );
  }

  @override
  void dispose() {
    _strokeTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 使用 Listener 捕获原始指针事件，避免 GestureDetector 的手势竞争延迟
    return Listener(
      onPointerDown: _onPointerDown,
      onPointerMove: _onPointerMove,
      onPointerUp: _onPointerUp,
      onPointerCancel: _onPointerUp,
      behavior: HitTestBehavior.opaque,
      child: ClipRect(
        child: CustomPaint(
          painter: _HandwritingPainter(
            strokes: _strokes,
            currentStroke: _currentStroke,
            strokeColor: widget.strokeColor,
            strokeWidth: widget.strokeWidth,
          ),
          size: Size.infinite,
        ),
      ),
    );
  }

  void _onPointerDown(PointerDownEvent event) {
    _strokeTimer?.cancel();
    setState(() {
      _currentStroke = _Stroke();
      _currentStroke!.points.add(
        _StrokePoint(event.localPosition.dx, event.localPosition.dy),
      );
    });
  }

  void _onPointerMove(PointerMoveEvent event) {
    if (_currentStroke == null) return;
    final points = _currentStroke!.points;
    if (points.isEmpty) return;

    final lastP = points.last;
    final dx = event.localPosition.dx - lastP.x;
    final dy = event.localPosition.dy - lastP.y;

    // 距离阈值过滤：只有移动超过 _minPointDistance 才添加新点
    // 减少手指抖动导致的噪声点
    if (dx * dx + dy * dy >= _minPointDistance * _minPointDistance) {
      setState(() {
        points.add(
          _StrokePoint(event.localPosition.dx, event.localPosition.dy),
        );
      });
    }
  }

  void _onPointerUp(PointerEvent event) {
    if (_currentStroke == null) return;
    if (_currentStroke!.points.isEmpty) {
      setState(() => _currentStroke = null);
      return;
    }
    // 添加最终点（如有意义移动）
    final lastP = _currentStroke!.points.last;
    final dx = event.localPosition.dx - lastP.x;
    final dy = event.localPosition.dy - lastP.y;
    if (dx * dx + dy * dy >= _minPointDistance * _minPointDistance) {
      _currentStroke!.points.add(
        _StrokePoint(event.localPosition.dx, event.localPosition.dy),
      );
    }
    setState(() {
      _strokes.add(_currentStroke!);
      _currentStroke = null;
    });
    // 开始超时计时
    _restartTimer();
  }
}

/// 手写笔迹绘制器。
class _HandwritingPainter extends CustomPainter {
  final List<_Stroke> strokes;
  final _Stroke? currentStroke;
  final Color strokeColor;
  final double strokeWidth;

  _HandwritingPainter({
    required this.strokes,
    this.currentStroke,
    required this.strokeColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = strokeColor
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke
      ..isAntiAlias = true;

    // 绘制已完成的笔画
    for (final stroke in strokes) {
      _drawSmoothStroke(canvas, stroke, paint);
    }

    // 绘制当前正在写的笔画
    if (currentStroke != null) {
      _drawSmoothStroke(canvas, currentStroke!, paint);
    }
  }

  /// 使用 Catmull-Rom 样条绘制平滑笔迹。
  void _drawSmoothStroke(Canvas canvas, _Stroke stroke, Paint paint) {
    final pts = stroke.points;
    if (pts.isEmpty) return;

    if (pts.length == 1) {
      // 单点画一个圆点
      canvas.drawCircle(
        Offset(pts[0].x, pts[0].y),
        strokeWidth / 2,
        paint..style = PaintingStyle.fill,
      );
      paint.style = PaintingStyle.stroke;
      return;
    }

    // 先对点进行降采样/平滑，减少抖动
    final smoothed = _smoothPoints(pts);

    if (smoothed.length < 2) {
      canvas.drawLine(
        Offset(pts.first.x, pts.first.y),
        Offset(pts.last.x, pts.last.y),
        paint,
      );
      return;
    }

    final path = Path();
    path.moveTo(smoothed[0].x, smoothed[0].y);

    if (smoothed.length == 2) {
      path.lineTo(smoothed[1].x, smoothed[1].y);
    } else {
      // 使用 Catmull-Rom 转贝塞尔曲线
      for (int i = 0; i < smoothed.length - 1; i++) {
        final p0 = i > 0 ? smoothed[i - 1] : smoothed[i];
        final p1 = smoothed[i];
        final p2 = smoothed[i + 1];
        final p3 = i + 2 < smoothed.length ? smoothed[i + 2] : p2;

        // Catmull-Rom → cubic Bezier control points
        final cp1x = p1.x + (p2.x - p0.x) / 6;
        final cp1y = p1.y + (p2.y - p0.y) / 6;
        final cp2x = p2.x - (p3.x - p1.x) / 6;
        final cp2y = p2.y - (p3.y - p1.y) / 6;

        path.cubicTo(cp1x, cp1y, cp2x, cp2y, p2.x, p2.y);
      }
    }

    canvas.drawPath(path, paint);
  }

  /// 对原始点进行平滑处理：移动平均 + 降采样。
  List<_StrokePoint> _smoothPoints(List<_StrokePoint> pts) {
    if (pts.length <= 4) return pts;

    // 简单移动平均平滑（窗口大小 3）
    final smoothed = <_StrokePoint>[];
    smoothed.add(pts[0]); // 保留第一个点
    for (int i = 1; i < pts.length - 1; i++) {
      final avgX = (pts[i - 1].x + pts[i].x + pts[i + 1].x) / 3;
      final avgY = (pts[i - 1].y + pts[i].y + pts[i + 1].y) / 3;
      smoothed.add(_StrokePoint(avgX, avgY));
    }
    smoothed.add(pts.last); // 保留最后一个点

    // 如果点太多，降采样保留关键点
    if (smoothed.length > 100) {
      final step = smoothed.length ~/ 80;
      final downsampled = <_StrokePoint>[];
      for (int i = 0; i < smoothed.length; i += step) {
        downsampled.add(smoothed[i]);
      }
      if (downsampled.last != smoothed.last) {
        downsampled.add(smoothed.last);
      }
      return downsampled;
    }

    return smoothed;
  }

  @override
  bool shouldRepaint(_HandwritingPainter oldDelegate) {
    return oldDelegate.strokes != strokes ||
        oldDelegate.currentStroke != currentStroke;
  }
}
