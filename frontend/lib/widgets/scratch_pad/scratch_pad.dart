import 'package:flutter/material.dart';

import '../../config/app_colors.dart';

/// 草稿笔画：记录颜色、粗细与轨迹点（画布像素坐标）。
class ScratchStroke {
  final Color color;
  final double width;
  final List<Offset> points;

  ScratchStroke({
    required this.color,
    required this.width,
    required this.points,
  });
}

/// 草稿纸控制器。
///
/// 由答题页持有，笔迹按题目 key 隔离（每题一张草稿），
/// 草稿弹层关闭后数据仍保留，页面销毁时随控制器一起释放。
class ScratchPadController extends ChangeNotifier {
  final Map<String, List<ScratchStroke>> _drafts = {};
  String _activeKey = 'default';
  ScratchStroke? _currentStroke;

  /// 当前笔色与笔宽。
  Color penColor = AppColors.textDark;
  double penWidth = 2.2;

  /// 最小点间距（像素），低于此阈值的移动不计入，减少手指抖动噪声点。
  static const double _minPointDistance = 2.0;

  /// 当前题目已完成的笔画。
  List<ScratchStroke> get strokes => _drafts.putIfAbsent(_activeKey, () => []);

  /// 正在书写中的笔画。
  ScratchStroke? get currentStroke => _currentStroke;

  bool get canUndo => strokes.isNotEmpty || _currentStroke != null;
  bool get hasContent => canUndo;

  /// 切换到指定题目的草稿。
  void openFor(String key) {
    if (key == _activeKey) return;
    _currentStroke = null;
    _activeKey = key;
    notifyListeners();
  }

  void beginStroke(Offset point) {
    _currentStroke = ScratchStroke(
      color: penColor,
      width: penWidth,
      points: [point],
    );
    notifyListeners();
  }

  void extendStroke(Offset point) {
    final stroke = _currentStroke;
    if (stroke == null || stroke.points.isEmpty) return;
    if (!_isMeaningfulMove(stroke.points.last, point)) return;
    stroke.points.add(point);
    notifyListeners();
  }

  void endStroke(Offset point) {
    final stroke = _currentStroke;
    if (stroke == null || stroke.points.isEmpty) return;
    if (_isMeaningfulMove(stroke.points.last, point)) {
      stroke.points.add(point);
    }
    strokes.add(stroke);
    _currentStroke = null;
    notifyListeners();
  }

  bool _isMeaningfulMove(Offset last, Offset next) {
    final dx = next.dx - last.dx;
    final dy = next.dy - last.dy;
    return dx * dx + dy * dy >= _minPointDistance * _minPointDistance;
  }

  /// 撤销：优先丢弃书写中的一笔，否则移除最后一笔。
  void undo() {
    if (_currentStroke != null) {
      _currentStroke = null;
    } else if (strokes.isEmpty) {
      return;
    } else {
      strokes.removeLast();
    }
    notifyListeners();
  }

  /// 清空当前题目的草稿。
  void clearActive() {
    if (!hasContent) return;
    _currentStroke = null;
    strokes.clear();
    notifyListeners();
  }

  void setPenColor(Color color) {
    if (color == penColor) return;
    penColor = color;
    notifyListeners();
  }

  void setPenWidth(double width) {
    if (width == penWidth) return;
    penWidth = width;
    notifyListeners();
  }
}

/// 草稿纸入口按钮（胶囊样式，放在答题页底部工具栏）。
class ScratchPadButton extends StatelessWidget {
  final ScratchPadController controller;

  /// 点击时返回当前题目的草稿 key（每题独立草稿）。
  final String Function() questionKey;

  /// 打开弹层前的回调（如收起自定义键盘）。
  final VoidCallback? onOpen;

  const ScratchPadButton({
    super.key,
    required this.controller,
    required this.questionKey,
    this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => showScratchPadSheet(
        context,
        controller: controller,
        questionKey: questionKey(),
        onOpen: onOpen,
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.7),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: AppColors.greyBorder),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.edit_note, size: 20, color: AppColors.primary),
            SizedBox(width: 4),
            Text(
              '草稿',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 打开草稿纸弹层。
Future<void> showScratchPadSheet(
  BuildContext context, {
  required ScratchPadController controller,
  required String questionKey,
  VoidCallback? onOpen,
}) {
  onOpen?.call();
  controller.openFor(questionKey);
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    // 画布需要完整接收任意方向的笔迹。若开启 BottomSheet 的全区域
    // 下拉手势，向下书写时父级会把笔迹误判为关闭弹层。
    enableDrag: false,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _ScratchPadSheet(controller: controller),
  );
}

class _ScratchPadSheet extends StatefulWidget {
  final ScratchPadController controller;

  const _ScratchPadSheet({required this.controller});

  @override
  State<_ScratchPadSheet> createState() => _ScratchPadSheetState();
}

class _ScratchPadSheetState extends State<_ScratchPadSheet>
    with SingleTickerProviderStateMixin {
  bool _expanded = false;
  late final AnimationController _dragOffsetController;

  /// 可选笔色：铅笔深灰 / 蓝 / 红。
  static const List<Color> _penColors = [
    AppColors.textDark,
    Color(0xFF2F6BD1),
    AppColors.error,
  ];

  /// 可选笔宽（细 / 粗）。
  static const List<double> _penWidths = [2.2, 4.2];

  @override
  void initState() {
    super.initState();
    _dragOffsetController = AnimationController.unbounded(vsync: this);
  }

  @override
  void dispose() {
    _dragOffsetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final height =
        MediaQuery.of(context).size.height * (_expanded ? 0.95 : 0.68);
    return AnimatedBuilder(
      animation: _dragOffsetController,
      child: Container(
        key: const ValueKey('scratch-pad-sheet'),
        height: height,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            _buildDragHandle(height),
            _buildTopBar(),
            const Divider(height: 1, color: AppColors.divider),
            _buildToolBar(),
            Expanded(child: _ScratchCanvas(controller: widget.controller)),
          ],
        ),
      ),
      builder: (context, child) => Transform.translate(
        offset: Offset(0, _dragOffsetController.value),
        child: child,
      ),
    );
  }

  Widget _buildDragHandle(double sheetHeight) {
    return Semantics(
      label: '下拉关闭草稿纸',
      hint: '向下拖动并超过关闭距离后松手',
      child: GestureDetector(
        key: const ValueKey('scratch-pad-drag-handle'),
        behavior: HitTestBehavior.opaque,
        onVerticalDragStart: (_) => _dragOffsetController.stop(),
        onVerticalDragUpdate: (details) {
          final delta = details.primaryDelta ?? 0;
          _dragOffsetController.value =
              (_dragOffsetController.value + delta).clamp(0.0, sheetHeight);
        },
        onVerticalDragEnd: (_) => _finishHandleDrag(sheetHeight),
        onVerticalDragCancel: _restoreSheetPosition,
        child: SizedBox(
          width: double.infinity,
          height: 28,
          child: Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.greyBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _finishHandleDrag(double sheetHeight) {
    final dismissThreshold = (sheetHeight * 0.2).clamp(96.0, 160.0).toDouble();
    if (_dragOffsetController.value >= dismissThreshold) {
      Navigator.of(context).pop();
      return;
    }
    _restoreSheetPosition();
  }

  void _restoreSheetPosition() {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    _dragOffsetController.animateTo(
      0,
      duration:
          reduceMotion ? Duration.zero : const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 8, 6),
      child: Row(
        children: [
          const Text(
            '草稿纸',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
          const Spacer(),
          ListenableBuilder(
            listenable: widget.controller,
            builder: (context, _) => Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.undo, size: 20),
                  color: AppColors.textGrey,
                  onPressed:
                      widget.controller.canUndo ? widget.controller.undo : null,
                  tooltip: '撤销',
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, size: 20),
                  color: AppColors.textGrey,
                  onPressed: widget.controller.hasContent
                      ? widget.controller.clearActive
                      : null,
                  tooltip: '清空',
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(
              _expanded ? Icons.close_fullscreen : Icons.open_in_full,
              size: 18,
            ),
            color: AppColors.textGrey,
            onPressed: () => setState(() => _expanded = !_expanded),
            tooltip: _expanded ? '还原' : '全屏',
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 20),
            color: AppColors.textGrey,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildToolBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) => Row(
          children: [
            for (final color in _penColors)
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: _buildColorDot(color),
              ),
            Container(width: 1, height: 18, color: AppColors.greyBorder),
            const SizedBox(width: 12),
            for (final width in _penWidths)
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: _buildWidthDot(width),
              ),
            const Spacer(),
            const Text(
              '按题独立保留',
              style: TextStyle(fontSize: 11, color: AppColors.textGrey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildColorDot(Color color) {
    final selected = widget.controller.penColor == color;
    return GestureDetector(
      onTap: () => widget.controller.setPenColor(color),
      child: Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.greyBorder,
            width: selected ? 2 : 1,
          ),
        ),
        alignment: Alignment.center,
        child: Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
      ),
    );
  }

  Widget _buildWidthDot(double width) {
    final selected = widget.controller.penWidth == width;
    return GestureDetector(
      onTap: () => widget.controller.setPenWidth(width),
      child: Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.greyBorder,
            width: selected ? 2 : 1,
          ),
        ),
        alignment: Alignment.center,
        child: Container(
          width: width + 2,
          height: width + 2,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.textDark,
          ),
        ),
      ),
    );
  }
}

/// 草稿书写画布。
///
/// 用 Listener 捕获原始指针事件，避免 GestureDetector 手势竞争导致断笔。
class _ScratchCanvas extends StatelessWidget {
  final ScratchPadController controller;

  const _ScratchCanvas({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (event) => controller.beginStroke(event.localPosition),
      onPointerMove: (event) => controller.extendStroke(event.localPosition),
      onPointerUp: (event) => controller.endStroke(event.localPosition),
      onPointerCancel: (event) => controller.endStroke(event.localPosition),
      behavior: HitTestBehavior.opaque,
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) => ClipRect(
          child: CustomPaint(
            painter: ScratchPadPainter(controller: controller),
            size: Size.infinite,
          ),
        ),
      ),
    );
  }
}

/// 草稿纸绘制器：方格纸背景 + Catmull-Rom 平滑笔迹。
class ScratchPadPainter extends CustomPainter {
  final ScratchPadController controller;

  ScratchPadPainter({required this.controller});

  /// 方格间距。
  static const double _gridStep = 24.0;

  @override
  void paint(Canvas canvas, Size size) {
    _drawGrid(canvas, size);

    final strokes = [...controller.strokes];
    final current = controller.currentStroke;
    if (current != null) strokes.add(current);
    for (final stroke in strokes) {
      _drawSmoothStroke(canvas, stroke);
    }
  }

  void _drawGrid(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.divider
      ..strokeWidth = 1;
    for (double x = _gridStep; x < size.width; x += _gridStep) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = _gridStep; y < size.height; y += _gridStep) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  /// 使用 Catmull-Rom 样条绘制平滑笔迹。
  void _drawSmoothStroke(Canvas canvas, ScratchStroke stroke) {
    final paint = Paint()
      ..color = stroke.color
      ..strokeWidth = stroke.width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke
      ..isAntiAlias = true;

    final pts = stroke.points;
    if (pts.isEmpty) return;

    if (pts.length == 1) {
      // 单点画一个圆点
      canvas.drawCircle(
        pts[0],
        stroke.width / 2,
        paint..style = PaintingStyle.fill,
      );
      return;
    }

    final smoothed = _smoothPoints(pts);
    if (smoothed.length < 2) {
      canvas.drawLine(pts.first, pts.last, paint);
      return;
    }

    final path = Path()..moveTo(smoothed[0].dx, smoothed[0].dy);
    if (smoothed.length == 2) {
      path.lineTo(smoothed[1].dx, smoothed[1].dy);
    } else {
      // Catmull-Rom → cubic Bezier 控制点
      for (int i = 0; i < smoothed.length - 1; i++) {
        final p0 = i > 0 ? smoothed[i - 1] : smoothed[i];
        final p1 = smoothed[i];
        final p2 = smoothed[i + 1];
        final p3 = i + 2 < smoothed.length ? smoothed[i + 2] : p2;
        path.cubicTo(
          p1.dx + (p2.dx - p0.dx) / 6,
          p1.dy + (p2.dy - p0.dy) / 6,
          p2.dx - (p3.dx - p1.dx) / 6,
          p2.dy - (p3.dy - p1.dy) / 6,
          p2.dx,
          p2.dy,
        );
      }
    }
    canvas.drawPath(path, paint);
  }

  /// 对原始点进行平滑处理：移动平均 + 降采样。
  List<Offset> _smoothPoints(List<Offset> pts) {
    if (pts.length <= 4) return pts;

    final smoothed = <Offset>[pts[0]];
    for (int i = 1; i < pts.length - 1; i++) {
      smoothed.add(Offset(
        (pts[i - 1].dx + pts[i].dx + pts[i + 1].dx) / 3,
        (pts[i - 1].dy + pts[i].dy + pts[i + 1].dy) / 3,
      ));
    }
    smoothed.add(pts.last);

    if (smoothed.length > 100) {
      final step = smoothed.length ~/ 80;
      final downsampled = <Offset>[];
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
  bool shouldRepaint(ScratchPadPainter oldDelegate) => true;
}
