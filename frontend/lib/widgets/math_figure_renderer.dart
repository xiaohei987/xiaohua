import 'dart:math' as math;
import 'package:flutter/material.dart';

class MathFigureRenderer extends StatelessWidget {
  final Map<String, dynamic> figure;
  final double maxWidth;

  const MathFigureRenderer({
    super.key,
    required this.figure,
    this.maxWidth = 360,
  });

  @override
  Widget build(BuildContext context) {
    final w = (figure['width'] as num?)?.toDouble() ?? 300;
    final h = (figure['height'] as num?)?.toDouble() ?? 220;
    final scale = (maxWidth / w).clamp(0.6, 1.6);

    return Center(
      child: Container(
        width: w * scale,
        height: h * scale,
        margin: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFFAFAFA),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE0E0E0)),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: CustomPaint(
            size: Size(w * scale, h * scale),
            painter: _FigurePainter(
              figure: figure,
              scale: scale,
            ),
          ),
        ),
      ),
    );
  }
}

class _FigurePainter extends CustomPainter {
  final Map<String, dynamic> figure;
  final double scale;

  _FigurePainter({required this.figure, required this.scale});

  Offset _pt(List<dynamic>? coords, double w, double h) {
    if (coords == null || coords.length < 2) return Offset.zero;
    return Offset((coords[0] as num).toDouble() * w, (coords[1] as num).toDouble() * h);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 读取点坐标
    final pointsJson = figure['points'] as Map<String, dynamic>? ?? {};
    final Map<String, Offset> pts = {};
    pointsJson.forEach((key, val) {
      if (val is List) {
        pts[key] = _pt(val, w, h);
      }
    });

    // 画线
    final lines = figure['lines'] as List<dynamic>? ?? [];
    final linePaint = Paint()
      ..color = const Color(0xFF3D5C40)
      ..strokeWidth = 2.0 * scale
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    for (final line in lines) {
      final from = pts[line['from'] as String];
      final to = pts[line['to'] as String];
      if (from != null && to != null) {
        // 延长线略超出端点
        final dx = to.dx - from.dx;
        final dy = to.dy - from.dy;
        final len = math.sqrt(dx * dx + dy * dy);
        if (len > 0) {
          final ext = 12 * scale;
          final ux = dx / len;
          final uy = dy / len;
          canvas.drawLine(
            Offset(from.dx - ux * ext, from.dy - uy * ext),
            Offset(to.dx + ux * ext, to.dy + uy * ext),
            linePaint,
          );
        }
      }
    }

    // 画角度标记
    final angles = figure['angles'] as List<dynamic>? ?? [];
    final anglePaint = Paint()
      ..color = const Color(0xFFE89A3D)
      ..strokeWidth = 1.5 * scale
      ..style = PaintingStyle.stroke;

    for (final angle in angles) {
      final vertex = pts[angle['vertex'] as String];
      final from = pts[angle['from'] as String];
      final to = pts[angle['to'] as String];
      if (vertex == null || from == null || to == null) continue;

      final r = ((angle['radius'] as num?)?.toDouble() ?? 0.08) * w;
      final a1 = math.atan2(from.dy - vertex.dy, from.dx - vertex.dx);
      final a2 = math.atan2(to.dy - vertex.dy, to.dx - vertex.dx);

      canvas.drawArc(
        Rect.fromCircle(center: vertex, radius: r),
        a1 < a2 ? a1 : a2,
        (a1 - a2).abs(),
        false,
        anglePaint,
      );

      // 角度标签
      final label = angle['label'] as String?;
      if (label != null) {
        final midA = (a1 + a2) / 2;
        // 确保标签在角的外侧
        final labelR = r + 18 * scale;
        final labelPos = Offset(
          vertex.dx + math.cos(midA) * labelR,
          vertex.dy + math.sin(midA) * labelR,
        );
        final tp = TextPainter(
          text: TextSpan(
            text: label,
            style: TextStyle(
              color: const Color(0xFFE89A3D),
              fontSize: 12 * scale,
              fontWeight: FontWeight.w600,
            ),
          ),
          textDirection: TextDirection.ltr,
        );
        tp.layout();
        tp.paint(canvas, labelPos - Offset(tp.width / 2, tp.height / 2));
      }
    }

    // 画点
    final dotPaint = Paint()
      ..color = const Color(0xFF3D5C40)
      ..style = PaintingStyle.fill;

    for (final entry in pts.entries) {
      canvas.drawCircle(entry.value, 3.0 * scale, dotPaint);
    }

    // 画标签
    final labels = figure['labels'] as List<dynamic>? ?? [];
    for (final label in labels) {
      final pointKey = label['point'] as String?;
      if (pointKey == null) continue;
      final point = pts[pointKey];
      if (point == null) continue;

      final dx = (label['dx'] as num?)?.toDouble() ?? 0;
      final dy = (label['dy'] as num?)?.toDouble() ?? 0;
      final text = label['text'] as String? ?? '';
      final offsetX = dx * w;
      final offsetY = dy * h;

      final tp = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            color: const Color(0xFF2A2A2A),
            fontSize: 14 * scale,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      tp.layout();
      tp.paint(canvas, Offset(
        point.dx + offsetX - tp.width / 2,
        point.dy + offsetY - tp.height / 2,
      ));
    }

    // 画平行标记（如果 figure 中有 parallels 数组）
    final parallels = figure['parallels'] as List<dynamic>? ?? [];
    for (final par in parallels) {
      final lineIdx = par['line'] as int? ?? 0;
      final count = par['count'] as int? ?? 1;
      if (lineIdx < lines.length) {
        final line = lines[lineIdx];
        final from = pts[line['from'] as String];
        final to = pts[line['to'] as String];
        if (from == null || to == null) continue;

        final dx = to.dx - from.dx;
        final dy = to.dy - from.dy;
        final len = math.sqrt(dx * dx + dy * dy);
        if (len == 0) continue;
        final nx = -dy / len;
        final ny = dx / len;
        final offset = 10 * scale;

        for (int i = 0; i < count; i++) {
          final pos = 0.4 + i * 0.15;
          final cx = from.dx + dx * pos + nx * offset;
          final cy = from.dy + dy * pos + ny * offset;
          _drawArrowhead(canvas, Offset(cx, cy), math.atan2(dy, dx), scale);
        }
      }
    }
  }

  void _drawArrowhead(Canvas canvas, Offset pos, double angle, double scale) {
    final paint = Paint()
      ..color = const Color(0xFF3D5C40)
      ..strokeWidth = 1.2 * scale
      ..style = PaintingStyle.stroke;

    final s = 5 * scale;
    final a1 = angle + math.pi * 0.75;
    final a2 = angle - math.pi * 0.75;
    final p1 = Offset(pos.dx + math.cos(a1) * s, pos.dy + math.sin(a1) * s);
    final p2 = Offset(pos.dx + math.cos(a2) * s, pos.dy + math.sin(a2) * s);

    canvas.drawLine(p1, pos, paint);
    canvas.drawLine(p2, pos, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
