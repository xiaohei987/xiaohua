import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'api_client.dart';

/// 金币系统后端 API 调用
class CoinService {
  CoinService._();
  static final CoinService I = CoinService._();

  /// 持久化积压：闯关/练习上报网络失败时暂存，下次联网重发，
  /// 避免后端 user_lesson_completions 漏记录导致通关/解锁判定异常。
  static const String _challengeBackfillKey = 'coin.challengeBackfill';
  static const String _practiceBackfillKey = 'coin.practiceBackfill';

  /// 获取金币余额
  Future<int> getBalance() async {
    final response = await ApiClient.I.dio.get('/coins/balance');
    final data = response.data['data'] as Map<String, dynamic>;
    return (data['balance'] as num).toInt();
  }

  /// 获取交易记录
  Future<Map<String, dynamic>> getTransactions({int page = 1, int size = 20}) async {
    final response = await ApiClient.I.dio.get('/coins/transactions', queryParameters: {
      'page': page,
      'size': size,
    });
    return response.data['data'] as Map<String, dynamic>;
  }

  /// 上报闯关完成，领取金币奖励。
  /// 失败时存入持久化积压队列（不静默丢弃），保证 user_lesson_completions 最终落库。
  Future<int> rewardChallenge(String lessonId, double accuracy) async {
    try {
      final response = await ApiClient.I.dio.post('/tasks/challenge/reward', data: {
        'lessonId': lessonId,
        'accuracy': accuracy,
      });
      final data = response.data['data'] as Map<String, dynamic>;
      return (data['earnedCoins'] as num).toInt();
    } catch (e) {
      await _enqueue(_challengeBackfillKey, {'lessonId': lessonId, 'accuracy': accuracy});
      return 0;
    }
  }

  /// 上报练习完成，领取金币奖励。失败同样积压重发。
  Future<int> rewardPractice(String practiceType, double accuracy) async {
    try {
      final response = await ApiClient.I.dio.post('/tasks/practice/reward', data: {
        'practiceType': practiceType,
        'accuracy': accuracy,
      });
      final data = response.data['data'] as Map<String, dynamic>;
      return (data['earnedCoins'] as num).toInt();
    } catch (e) {
      await _enqueue(_practiceBackfillKey, {'practiceType': practiceType, 'accuracy': accuracy});
      return 0;
    }
  }

  /// 获取练习达标阈值（公开接口，无需 admin 权限）
  Future<Map<String, int>> fetchThresholds() async {
    final response = await ApiClient.I.dio.get('/config/practice-thresholds');
    final data = response.data['data'] as Map<String, dynamic>;
    return Map<String, int>.from(data);
  }

  // ===== 持久化积压重发 =====

  Future<void> _enqueue(String key, Map<String, dynamic> payload) async {
    try {
      final sp = await SharedPreferences.getInstance();
      final list = (jsonDecode(sp.getString(key) ?? '[]') as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      list.add(payload);
      await sp.setString(key, jsonEncode(list));
    } catch (_) {
      // 积压写入自身失败则放弃（极端情况，无法再兜底）
    }
  }

  /// 重发所有积压的闯关/练习上报。在任务页加载或 App 启动时调用。
  Future<void> flushBackfills() async {
    await _flush(_challengeBackfillKey,
        (p) => ApiClient.I.dio.post('/tasks/challenge/reward', data: p));
    await _flush(_practiceBackfillKey,
        (p) => ApiClient.I.dio.post('/tasks/practice/reward', data: p));
  }

  Future<void> _flush(String key, Future<dynamic> Function(Map<String, dynamic>) send) async {
    try {
      final sp = await SharedPreferences.getInstance();
      final raw = sp.getString(key);
      if (raw == null) return;
      final list = (jsonDecode(raw) as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      if (list.isEmpty) return;
      final remaining = <Map<String, dynamic>>[];
      for (final p in list) {
        try {
          await send(p);
        } catch (_) {
          remaining.add(p); // 仍失败则保留待下次
        }
      }
      await sp.setString(key, jsonEncode(remaining));
    } catch (_) {
      // 读取/解析失败则忽略，不影响主流程
    }
  }
}
