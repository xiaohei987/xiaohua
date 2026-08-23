import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xiaohua_class/services/anti_cheat_service.dart';
import 'package:xiaohua_class/services/api_client.dart';

class _AntiCheatEventAdapter implements HttpClientAdapter {
  int serverCount = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.path.endsWith('/events')) serverCount++;
    return ResponseBody.fromString(
      jsonEncode({
        'code': 200,
        'data': {
          'violationCount': serverCount,
          'terminated': false,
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
  TestWidgetsFlutterBinding.ensureInitialized();

  test('同一次分屏的状态回调和事件回调只记录一次', () async {
    SharedPreferences.setMockInitialValues({});
    final originalAdapter = ApiClient.I.dio.httpClientAdapter;
    ApiClient.I.dio.httpClientAdapter = _AntiCheatEventAdapter();
    final controller = AntiCheatController()
      ..sessionId = 'test-session'
      ..active = true
      ..maxViolations = 10;
    addTearDown(() async {
      if (controller.active) await controller.finish();
      controller.dispose();
      ApiClient.I.dio.httpClientAdapter = originalAdapter;
    });

    await controller.handleNativeCallForTest(
      const MethodCall('onMultiWindowChanged', {'inMultiWindow': true}),
    );
    await controller.handleNativeCallForTest(
      const MethodCall('onEvent', {
        'type': 'multi_window',
        'occurredAt': 1000,
      }),
    );

    expect(controller.inMultiWindow, isTrue);
    expect(controller.violationCount, 1);

    await controller.handleNativeCallForTest(
      const MethodCall('onMultiWindowChanged', {'inMultiWindow': false}),
    );
    await controller.handleNativeCallForTest(
      const MethodCall('onEvent', {
        'type': 'multi_window',
        'occurredAt': 2000,
      }),
    );

    expect(controller.inMultiWindow, isTrue);
    expect(controller.violationCount, 2);
  });
}
