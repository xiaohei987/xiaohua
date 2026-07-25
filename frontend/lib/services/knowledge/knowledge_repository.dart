import '../../models/knowledge/knowledge_book.dart';
import '../../models/knowledge/knowledge_point.dart';
import '../../models/knowledge/knowledge_subject.dart';
import '../api_client.dart';

class KnowledgeRepository {
  KnowledgeRepository._();
  static final KnowledgeRepository I = KnowledgeRepository._();

  Future<List<KnowledgeSubject>> getSubjects() async {
    final response = await ApiClient.I.dio.get('/knowledge/subjects');
    final list = response.data['data'] as List<dynamic>;
    return list.map((e) => KnowledgeSubject.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<KnowledgeBook>> getBooks(String subjectId, String gradeId) async {
    final response = await ApiClient.I.dio.get(
      '/knowledge/books',
      queryParameters: {'subjectId': subjectId, 'gradeId': gradeId},
    );
    final list = response.data['data'] as List<dynamic>;
    return list.map((e) => KnowledgeBook.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<KnowledgePoint>> getPoints(String bookId) async {
    final response = await ApiClient.I.dio.get(
      '/knowledge/points',
      queryParameters: {'bookId': bookId},
    );
    final list = response.data['data'] as List<dynamic>;
    return list.map((e) => KnowledgePoint.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<KnowledgePoint> getRandomPoint(String bookId) async {
    final response = await ApiClient.I.dio.get(
      '/knowledge/points/random',
      queryParameters: {'bookId': bookId},
    );
    return KnowledgePoint.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  Future<KnowledgePoint> getPointDetail(String pointId) async {
    final response = await ApiClient.I.dio.get('/knowledge/points/$pointId');
    return KnowledgePoint.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  /// 随机抽 1 个当前用户已通过（accuracy>=0.5）的知识点 pointId。无通过记录时返回 null。
  Future<String?> getRandomPassedPointId(String mode) async {
    final response = await ApiClient.I.dio.get(
      '/knowledge/points/random/passed',
      queryParameters: {'mode': mode},
    );
    final data = response.data['data'] as Map<String, dynamic>?;
    return data?['pointId'] as String?;
  }
}
