import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xiaohua_class/pages/biology_recite/biology_recite_task_page.dart';
import 'package:xiaohua_class/pages/geography_recite/geography_recite_task_page.dart';
import 'package:xiaohua_class/pages/history_recite/history_recite_task_page.dart';
import 'package:xiaohua_class/pages/politics_recite/politics_recite_task_page.dart';
import 'package:xiaohua_class/services/api_client.dart';

class _ReciteTodayAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final point = <String, dynamic>{
      'id': 1,
      'seq': 1,
      'chapter': '第一章',
      'title': '测试知识点',
      'content': '这是一个{测试答案}。',
      'isTable': 0,
    };
    return ResponseBody.fromString(
      jsonEncode({
        'code': 200,
        'data': {
          'newPoints': [point],
          'reviewPoints': [],
          'stats': {},
          'settings': {},
        },
      }),
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json; charset=utf-8'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  final pages = <String, Widget>{
    '历史': const HistoryReciteTaskPage(pointId: 1),
    '地理': const GeographyReciteTaskPage(pointId: 1),
    '政治': const PoliticsReciteTaskPage(pointId: 1),
    '生物': const BiologyReciteTaskPage(pointId: 1),
  };

  for (final entry in pages.entries) {
    testWidgets('${entry.key}知识点页面显示学习内容和下一步按钮', (tester) async {
      final originalAdapter = ApiClient.I.dio.httpClientAdapter;
      ApiClient.I.dio.httpClientAdapter = _ReciteTodayAdapter();
      addTearDown(() {
        ApiClient.I.dio.httpClientAdapter = originalAdapter;
      });

      await tester.pumpWidget(MaterialApp(home: entry.value));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('开始填空'), findsOneWidget);
    });
  }
}
