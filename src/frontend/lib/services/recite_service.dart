import '../models/recite/recite_today.dart';
import 'api_client.dart';

/// 学科背诵统一服务。
///
/// 四个学科（history/politics/geography/biology）的后端端点形状完全一致，
/// 差异只在 URL 前缀 /{subject}-recite/...，因此合并为一个按 subjectId
/// 参数化的服务，取代原先四份逐字相同的 per-subject 服务。
class ReciteService {
  ReciteService._();
  static final ReciteService I = ReciteService._();

  String _base(String subjectId) => '/$subjectId-recite';

  Future<ReciteToday> getToday(String subjectId) async {
    final response = await ApiClient.I.dio.get('${_base(subjectId)}/today');
    return ReciteToday.fromJson(
        response.data['data'] as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> complete({
    required String subjectId,
    required int pointId,
    required String sessionId,
    required List<String> fillAnswers,
    required String? speechResultId,
    required List<String> dictationAnswers,
  }) async {
    final response =
        await ApiClient.I.dio.post('${_base(subjectId)}/complete', data: {
      'pointId': pointId,
      'sessionId': sessionId,
      'fillAnswers': fillAnswers,
      'speechResultId': speechResultId,
      'dictationAnswers': dictationAnswers,
    });
    return response.data['data'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getProgress(String subjectId) async {
    final response = await ApiClient.I.dio.get('${_base(subjectId)}/progress');
    return response.data['data'] as Map<String, dynamic>;
  }

  /// 全量列表分页：{total, list:[{point, status, stage}]}
  Future<Map<String, dynamic>> getPoints(String subjectId,
      {int page = 1, int size = 50}) async {
    final response = await ApiClient.I.dio.get('${_base(subjectId)}/points',
        queryParameters: {'page': page, 'size': size});
    return response.data['data'] as Map<String, dynamic>;
  }

  /// 设置项：{dailyNew, fillThreshold, reciteThreshold, displaySeconds}
  Future<Map<String, dynamic>> getSettings(String subjectId) async {
    final response = await ApiClient.I.dio.get('${_base(subjectId)}/settings');
    return response.data['data'] as Map<String, dynamic>;
  }
}
