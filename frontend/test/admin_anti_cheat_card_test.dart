import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xiaohua_class/pages/settings/admin_anti_cheat_card.dart';
import 'package:xiaohua_class/services/api_client.dart';

class _AdminAntiCheatAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final Object data;
    if (options.path.endsWith('/admin/anti-cheat/config')) {
      data = {'maxViolations': 3};
    } else if (options.path.endsWith('/admin/anti-cheat/proctors')) {
      data = [
        {
          'userId': 1,
          'username': 'admin',
          'realName': '测试管理员',
          'role': 'admin',
          'proctors': [],
        },
        {
          'userId': 2,
          'username': 'student',
          'realName': '测试学生',
          'role': 'student',
          'proctors': [],
        },
        {
          'userId': 3,
          'username': 'teacher',
          'realName': '测试老师',
          'role': 'teacher',
          'proctors': [],
        },
      ];
    } else {
      data = <Object>[];
    }
    return ResponseBody.fromString(
      jsonEncode({'code': 200, 'data': data}),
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
  testWidgets('防作弊配置同时显示学生和管理员测试账号', (tester) async {
    final originalAdapter = ApiClient.I.dio.httpClientAdapter;
    ApiClient.I.dio.httpClientAdapter = _AdminAntiCheatAdapter();
    addTearDown(() {
      ApiClient.I.dio.httpClientAdapter = originalAdapter;
    });
    await tester.binding.setSurfaceSize(const Size(1000, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: AdminAntiCheatCard()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('测试管理员'), findsOneWidget);
    expect(find.text('管理员 · 测试'), findsOneWidget);
    expect(find.text('测试学生'), findsOneWidget);
    expect(find.text('测试老师'), findsNothing);
  });
}
