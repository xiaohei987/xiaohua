import '../models/history_recite/history_recite_today.dart';
import 'api_client.dart';

class HistoryReciteService {
  HistoryReciteService._();
  static final HistoryReciteService I = HistoryReciteService._();

  Future<HistoryReciteToday> getToday() async {
    final response = await ApiClient.I.dio.get('/history-recite/today');
    return HistoryReciteToday.fromJson(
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
        await ApiClient.I.dio.post('/history-recite/complete', data: {
      'pointId': pointId,
      'sessionId': sessionId,
      'fillAnswers': fillAnswers,
      'speechResultId': speechResultId,
      'dictationAnswers': dictationAnswers,
    });
    return response.data['data'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getProgress() async {
    final response = await ApiClient.I.dio.get('/history-recite/progress');
    return response.data['data'] as Map<String, dynamic>;
  }

  /// 全量列表分页：{total, list:[{point, status, stage}]}
  Future<Map<String, dynamic>> getPoints({int page = 1, int size = 50}) async {
    final response = await ApiClient.I.dio.get('/history-recite/points',
        queryParameters: {'page': page, 'size': size});
    return response.data['data'] as Map<String, dynamic>;
  }

  /// 设置项：{dailyNew, fillThreshold, reciteThreshold, displaySeconds}
  Future<Map<String, dynamic>> getSettings() async {
    final response = await ApiClient.I.dio.get('/history-recite/settings');
    return response.data['data'] as Map<String, dynamic>;
  }
}
