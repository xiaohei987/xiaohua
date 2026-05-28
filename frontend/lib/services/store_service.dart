import 'package:dio/dio.dart';
import 'api_client.dart';

class StoreService {
  StoreService._();
  static final StoreService I = StoreService._();

  /// 兑换道具
  Future<Map<String, dynamic>> purchase(String itemId, {int quantity = 1}) async {
    final response = await ApiClient.I.dio.post(
      '/store/purchase',
      data: {'itemId': itemId, 'quantity': quantity},
    );
    return response.data['data'] as Map<String, dynamic>;
  }

  /// 获取背包
  Future<List<Map<String, dynamic>>> getInventory() async {
    final response = await ApiClient.I.dio.get('/store/inventory');
    final list = response.data['data'] as List<dynamic>;
    return list.cast<Map<String, dynamic>>();
  }

  /// 获取激活效果列表
  Future<List<Map<String, dynamic>>> getActiveEffects() async {
    final response = await ApiClient.I.dio.get('/store/active-effects');
    final list = response.data['data'] as List<dynamic>;
    return list.cast<Map<String, dynamic>>();
  }

  /// 使用道具（消耗数量）
  Future<Map<String, dynamic>> useItem(String itemId, {int quantity = 1}) async {
    final response = await ApiClient.I.dio.post(
      '/store/use-item',
      data: {'itemId': itemId, 'quantity': quantity},
    );
    return response.data['data'] as Map<String, dynamic>;
  }

  /// 获取某道具数量
  Future<int> getItemQuantity(String itemId) async {
    final inventory = await getInventory();
    for (final item in inventory) {
      if (item['itemId'] == itemId) {
        return (item['quantity'] as num?)?.toInt() ?? 0;
      }
    }
    return 0;
  }
}
