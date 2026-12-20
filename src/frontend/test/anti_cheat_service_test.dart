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

/// /events 一律返回业务 404（会话不存在），其余请求成功。
/// 模拟服务端会话已过期/被清理的场景。
class _DeadSessionAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final bool isEvent = options.path.endsWith('/events');
    final body = isEvent
        ? {'code': 404, 'msg': '监考会话不存在', 'data': null}
        : {
            'code': 200,
            'data': {'sessionId': 'fresh-session', 'maxViolations': 3, 'violationCount': 0},
          };
    return ResponseBody.fromString(
      jsonEncode(body),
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

  test('会话已失效(404)的事件在 flush 时被丢弃，不再阻塞后续同步', () async {
    SharedPreferences.setMockInitialValues({});
    final originalAdapter = ApiClient.I.dio.httpClientAdapter;
    ApiClient.I.dio.httpClientAdapter = _DeadSessionAdapter();
    final controller = AntiCheatController()
      ..sessionId = 'gone-session'
      ..active = true
      ..maxViolations = 10;
    addTearDown(() async {
      if (controller.active) await controller.finish();
      controller.dispose();
      ApiClient.I.dio.httpClientAdapter = originalAdapter;
    });

    // 触发一次违规：事件入队后 flushPending 收到 404，应被丢弃而不是留在队首
    await controller.handleNativeCallForTest(
      const MethodCall('onEvent', {
        'type': 'app_switch',
        'occurredAt': 1000,
      }),
    );

    final prefs = await SharedPreferences.getInstance();
    List<String>? pending;
    for (var i = 0; i < 100; i++) {
      pending = prefs.getStringList('anti_cheat.pending_events');
      if (pending == null || pending.isEmpty) break;
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    expect(pending == null || pending.isEmpty, isTrue,
        reason: '失效事件应被丢弃并从持久化队列移除');
  });

  test('残留的失效事件不再阻塞 start（背诵功能不被毒消息卡死）', () async {
    // 预置一条"近期"的失效会话事件（24h 内，恢复过滤不会清掉，只能靠 404 丢弃）
    final recent = DateTime.now().toIso8601String();
    SharedPreferences.setMockInitialValues({
      'anti_cheat.pending_events': ['dead-session|evt-1|app_switch|$recent'],
    });
    const channel = MethodChannel('com.example.frontend/anti_cheat');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'setEnabled') {
        return {'enabled': true, 'inMultiWindow': false};
      }
      return null;
    });
    final originalAdapter = ApiClient.I.dio.httpClientAdapter;
    ApiClient.I.dio.httpClientAdapter = _DeadSessionAdapter();
    final controller = AntiCheatController();
    addTearDown(() async {
      if (controller.active) await controller.finish();
      controller.dispose();
      ApiClient.I.dio.httpClientAdapter = originalAdapter;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    // 修复前：残留事件 flush(requireSuccess) 必然 404 抛错，start 整体失败
    await controller.start(subject: 'history', pointId: 1);

    expect(controller.sessionId, 'fresh-session');
    expect(controller.active, isTrue);
  });
}
