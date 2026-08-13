import 'dart:io';

import 'package:flutter/services.dart';

import '../config/app_config.dart';
import 'api_client.dart';

/// 小银行到账监听。服务地址和设备密钥均自动配置，用户只需授予一次系统通知使用权。
class PaymentMonitorService {
  PaymentMonitorService._();
  static final PaymentMonitorService I = PaymentMonitorService._();
  static const _channel = MethodChannel('com.example.frontend/payment_monitor');

  Future<bool> ensureConfigured({bool requestPermission = false}) async {
    if (!Platform.isAndroid) return false;
    print('PaymentMonitor: start configure, api=${AppConfig.apiBase}');
    final status = Map<String, dynamic>.from(
      await _channel.invokeMethod<Map>('getStatus') ?? const {},
    );
    final deviceId = status['deviceId']?.toString() ?? '';
    print('PaymentMonitor: deviceId=${deviceId.isEmpty ? '(empty)' : '(available)'}, permission=${status['permissionGranted']}');
    if (deviceId.isEmpty) return false;
    final response = await ApiClient.I.dio.post('/payment-monitor/enroll', data: {
      'deviceId': deviceId,
      'deviceName': 'Android 小花',
    });
    final data = Map<String, dynamic>.from(response.data['data'] as Map);
    print('PaymentMonitor: enroll success');
    await _channel.invokeMethod('configure', {
      'apiBase': AppConfig.apiBase,
      'deviceId': data['deviceId'],
      'deviceSecret': data['deviceSecret'],
    });
    final granted = status['permissionGranted'] == true;
    if (!granted && requestPermission) {
      await _channel.invokeMethod('openNotificationAccess');
    }
    return granted;
  }
}
