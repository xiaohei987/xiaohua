import '../models/geography_recite/geography_recite_today.dart';
import 'api_client.dart';

class GeographyReciteService {
  GeographyReciteService._();
  static final GeographyReciteService I = GeographyReciteService._();

  Future<GeographyReciteToday> getToday() async {
    final response = await ApiClient.I.dio.get('/geography-recite/today');
    return GeographyReciteToday.fromJson(
        response.data['data'] as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> complete({
    required int pointId,
    required String sessionId,
    required List<String> fillAnswers,
    required String? speechResultId,
    required List<String> dictationAnswers,
  }) async {
    final response =
        await ApiClient.I.dio.post('/geography-recite/complete', data: {
      'pointId': pointId,
      'sessionId': sessionId,
      'fillAnswers': fillAnswers,
      'speechResultId': speechResultId,
      'dictationAnswers': dictationAnswers,
    });
    return response.data['data'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getProgress() async {
    final response = await ApiClient.I.dio.get('/geography-recite/progress');
    return response.data['data'] as Map<String, dynamic>;
  }

  /// 全量列表分页：{total, list:[{point, status, stage}]}
  Future<Map<String, dynamic>> getPoints({int page = 1, int size = 50}) async {
    final response = await ApiClient.I.dio.get('/geography-recite/points',
        queryParameters: {'page': page, 'size': size});
    return response.data['data'] as Map<String, dynamic>;
  }

  /// 设置项：{dailyNew, fillThreshold, reciteThreshold, displaySeconds}
  Future<Map<String, dynamic>> getSettings() async {
    final response = await ApiClient.I.dio.get('/geography-recite/settings');
    return response.data['data'] as Map<String, dynamic>;
  }
}
