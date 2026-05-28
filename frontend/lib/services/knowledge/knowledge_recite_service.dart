import '../api_client.dart';

class KnowledgeReciteService {
  KnowledgeReciteService._();
  static final KnowledgeReciteService I = KnowledgeReciteService._();

  Future<Map<String, dynamic>> submitRecite({
    required String pointId,
    required String mode,
    required String userSpeech,
    required int matchedChars,
    required int totalChars,
    required double accuracy,
  }) async {
    final response = await ApiClient.I.dio.post('/knowledge/recite', data: {
      'pointId': pointId,
      'mode': mode,
      'userSpeech': userSpeech,
      'matchedKeywords': matchedChars,
      'totalKeywords': totalChars,
      'accuracy': accuracy,
    });
    return response.data['data'] as Map<String, dynamic>;
  }
}
