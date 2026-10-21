import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:xiaohua_class/main.dart';

void main() {
  testWidgets('App renders login page when not authenticated',
      (WidgetTester tester) async {
    await tester.pumpWidget(const XiaohuaApp());
    await tester.pumpAndSettle();

    // Should show login page fields (not authenticated)
    expect(find.byType(TextField), findsWidgets);
  });
}
