import 'dart:async';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_client.dart';

class AntiCheatController extends ChangeNotifier with WidgetsBindingObserver {
  static const _channel = MethodChannel('com.example.frontend/anti_cheat');
  static const _pendingStorageKey = 'anti_cheat.pending_events';
  static final _random = Random.secure();

  String? sessionId;
  int violationCount = 0;
  int maxViolations = 3;
  bool active = false;
  bool terminated = false;
  bool inMultiWindow = false;
  bool starting = false;
  bool syncing = false;
  bool _attentionPending = false;
  bool _multiWindowViolationReported = false;
  bool _disposed = false;
  VoidCallback? onAttentionNeeded;
  final List<Map<String, dynamic>> _pendingEvents = [];

  bool get canSubmit => active && !terminated && _pendingEvents.isEmpty;
  int get remainingViolations => max(0, maxViolations - violationCount);

  Future<void> start({required String subject, required int pointId}) async {
    if (starting) return;
    starting = true;
    if (!_disposed) notifyListeners();
    try {
      await _restorePending();
      await flushPending(requireSuccess: true);
      final response =
          await ApiClient.I.dio.post('/anti-cheat/sessions', data: {
        'subject': subject,
        'pointId': pointId,
      });
      final data = Map<String, dynamic>.from(response.data['data'] as Map);
      sessionId = data['sessionId']?.toString();
      maxViolations = (data['maxViolations'] as num?)?.toInt() ?? 3;
      violationCount = (data['violationCount'] as num?)?.toInt() ?? 0;
      active = true;
      terminated = false;
      _attentionPending = false;
      WidgetsBinding.instance.addObserver(this);
      _channel.setMethodCallHandler(_handleNativeCall);
      if (!kIsWeb) {
        final result = await _channel.invokeMapMethod<String, dynamic>(
          'setEnabled',
          {'enabled': true},
        );
        inMultiWindow = result?['inMultiWindow'] == true;
        _multiWindowViolationReported = inMultiWindow;
        if (inMultiWindow) {
          await _registerViolation('multi_window', DateTime.now());
        }
      }
    } finally {
      starting = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> _handleNativeCall(MethodCall call) async {
    if (!active || sessionId == null) return;
    if (call.method == 'onEvent') {
      final args = Map<String, dynamic>.from(call.arguments as Map);
      final type = args['type']?.toString();
      if (type == 'app_switch' || type == 'multi_window') {
        if (type == 'multi_window') {
          inMultiWindow = true;
          if (_multiWindowViolationReported) {
            notifyListeners();
            return;
          }
          _multiWindowViolationReported = true;
        }
        final millis = (args['occurredAt'] as num?)?.toInt();
        await _registerViolation(
          type!,
          millis == null
              ? DateTime.now()
              : DateTime.fromMillisecondsSinceEpoch(millis),
        );
      }
    } else if (call.method == 'onMultiWindowChanged') {
      final args = Map<String, dynamic>.from(call.arguments as Map);
      final nextInMultiWindow = args['inMultiWindow'] == true;
      final enteredMultiWindow = nextInMultiWindow && !inMultiWindow;
      inMultiWindow = nextInMultiWindow;
      if (!nextInMultiWindow) {
        _multiWindowViolationReported = false;
      } else if (enteredMultiWindow && !_multiWindowViolationReported) {
        _multiWindowViolationReported = true;
        await _registerViolation('multi_window', DateTime.now());
      }
      _requestAttention();
      notifyListeners();
    }
  }

  @visibleForTesting
  Future<void> handleNativeCallForTest(MethodCall call) =>
      _handleNativeCall(call);

  Future<void> _registerViolation(String type, DateTime occurredAt) async {
    if (!active || terminated || sessionId == null) return;
    violationCount++;
    if (violationCount >= maxViolations) {
      terminated = true;
      active = false;
      unawaited(_setNativeEnabled(false));
    }
    final event = <String, dynamic>{
      'sessionId': sessionId,
      'eventId': _newEventId(),
      'eventType': type,
      'clientOccurredAt': occurredAt.toIso8601String(),
    };
    _pendingEvents.add(event);
    await _persistPending();
    _requestAttention();
    notifyListeners();
    unawaited(flushPending());
  }

  Future<void> flushPending({bool requireSuccess = false}) async {
    if (syncing || _pendingEvents.isEmpty) return;
    syncing = true;
    notifyListeners();
    Object? lastError;
    try {
      while (_pendingEvents.isNotEmpty) {
        final event = _pendingEvents.first;
        try {
          final response = await ApiClient.I.dio.post(
            '/anti-cheat/sessions/${event['sessionId']}/events',
            data: {
              'eventId': event['eventId'],
              'eventType': event['eventType'],
              'clientOccurredAt': event['clientOccurredAt'],
            },
          );
          final data = Map<String, dynamic>.from(response.data['data'] as Map);
          violationCount = max(
            violationCount,
            (data['violationCount'] as num?)?.toInt() ?? violationCount,
          );
          if (data['terminated'] == true) {
            terminated = true;
            active = false;
            unawaited(_setNativeEnabled(false));
          }
          _pendingEvents.removeAt(0);
          await _persistPending();
        } catch (e) {
          // 毒消息处理：会话不存在(404)/已过期或已结束(409)时事件永远无法被服务端接受，
          // 若一直保留会让 start() 每次都抛错，把整个背诵功能卡死。直接丢弃该事件。
          if (e is DioException && e.error is ApiException) {
            final code = (e.error as ApiException).code;
            if (code == 404 || code == 409) {
              _pendingEvents.removeAt(0);
              await _persistPending();
              continue;
            }
          }
          lastError = e;
          break;
        }
      }
    } finally {
      syncing = false;
      if (!_disposed) notifyListeners();
    }
    if (requireSuccess && _pendingEvents.isNotEmpty) {
      throw lastError ?? StateError('违规记录尚未同步，请检查网络后重试');
    }
  }

  Future<void> finish() async {
    active = false;
    terminated = false;
    inMultiWindow = false;
    _multiWindowViolationReported = false;
    _pendingEvents.clear();
    await _persistPending();
    await _setNativeEnabled(false);
    WidgetsBinding.instance.removeObserver(this);
    notifyListeners();
  }

  Future<void> abandon() async {
    final id = sessionId;
    active = false;
    inMultiWindow = false;
    _multiWindowViolationReported = false;
    await _setNativeEnabled(false);
    WidgetsBinding.instance.removeObserver(this);
    if (id != null && !terminated) {
      try {
        await ApiClient.I.dio.post('/anti-cheat/sessions/$id/abandon');
      } catch (_) {
        // 主动退出不阻塞返回；服务端新会话会自动废弃旧会话。
      }
    }
    if (!_disposed) notifyListeners();
  }

  void resetForRetry() {
    sessionId = null;
    violationCount = 0;
    maxViolations = 3;
    active = false;
    terminated = false;
    inMultiWindow = false;
    _multiWindowViolationReported = false;
    _attentionPending = false;
    if (!_disposed) notifyListeners();
  }

  void _requestAttention() {
    _attentionPending = true;
    if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
      onAttentionNeeded?.call();
    }
  }

  bool consumeAttention() {
    final value = _attentionPending;
    _attentionPending = false;
    return value;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(flushPending());
      if (_attentionPending) onAttentionNeeded?.call();
    }
  }

  Future<void> _setNativeEnabled(bool enabled) async {
    if (kIsWeb) return;
    try {
      await _channel.invokeMethod('setEnabled', {'enabled': enabled});
    } on MissingPluginException {
      // 非 Android 平台只保留服务端会话校验。
    }
  }

  Future<void> _persistPending() async {
    final preferences = await SharedPreferences.getInstance();
    if (_pendingEvents.isEmpty) {
      await preferences.remove(_pendingStorageKey);
      return;
    }
    await preferences.setStringList(
      _pendingStorageKey,
      _pendingEvents
          .map((event) => [
                event['sessionId'],
                event['eventId'],
                event['eventType'],
                event['clientOccurredAt'],
              ].join('|'))
          .toList(),
    );
  }

  Future<void> _restorePending() async {
    if (_pendingEvents.isNotEmpty) return;
    final preferences = await SharedPreferences.getInstance();
    final encoded = preferences.getStringList(_pendingStorageKey) ?? const [];
    // 服务端会话 24 小时后过期：恢复时丢弃更老的事件，避免过期事件把 flush 卡死
    final expireBefore =
        DateTime.now().subtract(const Duration(hours: 24)).toIso8601String();
    for (final value in encoded) {
      final fields = value.split('|');
      if (fields.length != 4 || fields.any((field) => field.isEmpty)) continue;
      if (fields[3].compareTo(expireBefore) < 0) continue;
      _pendingEvents.add({
        'sessionId': fields[0],
        'eventId': fields[1],
        'eventType': fields[2],
        'clientOccurredAt': fields[3],
      });
    }
  }

  String _newEventId() {
    final time = DateTime.now().microsecondsSinceEpoch.toRadixString(16);
    final random = List.generate(4,
            (_) => _random.nextInt(1 << 32).toRadixString(16).padLeft(8, '0'))
        .join();
    return '$time-${random.substring(0, 8)}-${random.substring(8, 16)}';
  }

  @override
  void dispose() {
    final shouldAbandon = active && sessionId != null;
    _disposed = true;
    WidgetsBinding.instance.removeObserver(this);
    _channel.setMethodCallHandler(null);
    if (shouldAbandon) {
      unawaited(abandon());
    } else {
      unawaited(_setNativeEnabled(false));
    }
    super.dispose();
  }
}
