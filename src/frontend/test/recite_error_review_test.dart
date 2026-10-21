import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';

import 'package:xiaohua_class/utils/text_matcher.dart';
import 'package:xiaohua_class/widgets/recite_error_review.dart';

void main() {
  test('错误核对项能区分部分匹配、漏写和多余内容', () {
    final result = TextMatcher.lineByLineCompare(
      ['床前明光', '疑是地上霜', '多余内容'],
      ['床前明月光', '疑是地上霜'],
    );

    final items = result.lineResults
        .asMap()
        .entries
        .where((entry) => !entry.value.isCorrect)
        .map((entry) => ReciteErrorItem.fromLine(entry.key + 1, entry.value))
        .toList();

    expect(items, hasLength(2));
    expect(items[0].kind, ReciteErrorKind.partial);
    expect(items[0].correctText, '床前明月光');
    expect(items[0].userText, '床前明光');
    expect(items[1].kind, ReciteErrorKind.extra);
    expect(items[1].userText, '多余内容');
  });

  testWidgets('全部正确时显示明确的空错误状态', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: ReciteErrorReviewCard(title: '默写错误核对', items: []),
      ),
    ));

    expect(find.text('全部正确'), findsOneWidget);
    expect(find.text('本部分全部正确'), findsOneWidget);
  });
}
