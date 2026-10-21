import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xiaohua_class/widgets/scratch_pad/scratch_pad.dart';

void main() {
  testWidgets('向下书写时不会关闭草稿纸', (tester) async {
    final controller = await openScratchPad(tester);

    final canvas = find.byWidgetPredicate(
      (widget) => widget is CustomPaint && widget.painter is ScratchPadPainter,
    );
    expect(canvas, findsOneWidget);

    final canvasRect = tester.getRect(canvas);
    final start = Offset(canvasRect.center.dx, canvasRect.top + 30);
    final end = Offset(canvasRect.center.dx, canvasRect.bottom - 30);
    await tester.flingFrom(start, end - start, 1000);
    await tester.pumpAndSettle();

    expect(find.text('草稿纸'), findsOneWidget);
    expect(controller.strokes, isNotEmpty);
  });

  testWidgets('拖动灰色条后向上拉回会还原草稿纸位置', (tester) async {
    await openScratchPad(tester);

    final sheet = find.byKey(const ValueKey('scratch-pad-sheet'));
    final handle = find.byKey(const ValueKey('scratch-pad-drag-handle'));
    final initialTop = tester.getTopLeft(sheet).dy;
    final gesture = await tester.startGesture(tester.getCenter(handle));

    await gesture.moveBy(const Offset(0, 80));
    await tester.pump();
    expect(tester.getTopLeft(sheet).dy, closeTo(initialTop + 80, 0.1));

    await gesture.moveBy(const Offset(0, -60));
    await tester.pump();
    expect(tester.getTopLeft(sheet).dy, closeTo(initialTop + 20, 0.1));

    await gesture.up();
    await tester.pumpAndSettle();
    expect(find.text('草稿纸'), findsOneWidget);
    expect(tester.getTopLeft(sheet).dy, closeTo(initialTop, 0.1));
  });

  testWidgets('灰色条下拉超过阈值后关闭草稿纸', (tester) async {
    await openScratchPad(tester);

    final handle = find.byKey(const ValueKey('scratch-pad-drag-handle'));
    final gesture = await tester.startGesture(tester.getCenter(handle));
    await gesture.moveBy(const Offset(0, 180));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();

    expect(find.text('草稿纸'), findsNothing);
  });
}

Future<ScratchPadController> openScratchPad(WidgetTester tester) async {
  final controller = ScratchPadController();
  addTearDown(controller.dispose);

  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () => showScratchPadSheet(
                context,
                controller: controller,
                questionKey: 'question-1',
              ),
              child: const Text('打开草稿纸'),
            ),
          ),
        ),
      ),
    ),
  );

  await tester.tap(find.text('打开草稿纸'));
  await tester.pumpAndSettle();
  return controller;
}
