import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xiaohua_class/services/anti_cheat_service.dart';
import 'package:xiaohua_class/widgets/anti_cheat_widgets.dart';

void main() {
  testWidgets('status badge exposes monitoring count and terminated state',
      (tester) async {
    final controller = AntiCheatController()
      ..active = true
      ..violationCount = 1
      ..maxViolations = 3;
    addTearDown(controller.dispose);

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: AntiCheatStatusBadge(controller: controller)),
    ));
    expect(find.text('监考中 · 1/3'), findsOneWidget);

    controller
      ..active = false
      ..terminated = true
      ..notifyListeners();
    await tester.pump();
    expect(find.text('已终止'), findsOneWidget);
  });

  testWidgets('multi-window blocker prevents access and explains violation',
      (tester) async {
    final controller = AntiCheatController()
      ..active = true
      ..inMultiWindow = true
      ..violationCount = 1
      ..maxViolations = 3;
    addTearDown(controller.dispose);

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Stack(children: [
          const Text('答题内容'),
          AntiCheatMultiWindowBlocker(controller: controller),
        ]),
      ),
    ));

    expect(find.text('请退出分屏模式'), findsOneWidget);
    expect(find.textContaining('当前 1/3 次'), findsOneWidget);
  });
}
