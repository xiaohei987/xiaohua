import 'api_client.dart';

/// 金币系统后端 API 调用
class CoinService {
  CoinService._();
  static final CoinService I = CoinService._();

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

  /// 上报闯关完成，领取金币奖励
  Future<int> rewardChallenge(String lessonId, double accuracy) async {
    final response = await ApiClient.I.dio.post('/tasks/challenge/reward', data: {
      'lessonId': lessonId,
      'accuracy': accuracy,
    });
    final data = response.data['data'] as Map<String, dynamic>;
    return (data['earnedCoins'] as num).toInt();
  }

  /// 上报练习完成，领取金币奖励
  Future<int> rewardPractice(String practiceType, double accuracy) async {
    final response = await ApiClient.I.dio.post('/tasks/practice/reward', data: {
      'practiceType': practiceType,
      'accuracy': accuracy,
    });
    final data = response.data['data'] as Map<String, dynamic>;
    return (data['earnedCoins'] as num).toInt();
  }

  /// 获取练习达标阈值（公开接口，无需 admin 权限）
  Future<Map<String, int>> fetchThresholds() async {
    final response = await ApiClient.I.dio.get('/config/practice-thresholds');
    final data = response.data['data'] as Map<String, dynamic>;
    return Map<String, int>.from(data);
  }
}
