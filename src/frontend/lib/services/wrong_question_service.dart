import 'package:dio/dio.dart';
import '../models/wrong_question.dart';
import 'api_client.dart';

class WrongQuestionService {
  WrongQuestionService._();
  static final WrongQuestionService I = WrongQuestionService._();

  /// 上报错题（含英语语法闯关）。
  Future<void> addWrongQuestion(Map<String, dynamic> data) async {
    await ApiClient.I.dio.post('/wrong-questions', data: data);
  }

  /// 获取各学科错题统计
  Future<Map<String, int>> getStats() async {
    final response = await ApiClient.I.dio.get('/wrong-questions/stats');
    final data = response.data['data'] as Map<String, dynamic>;
    return data.map((k, v) => MapEntry(k, (v as num).toInt()));
  }

  /// 获取某学科错题列表
  Future<List<WrongQuestion>> listBySubject(String subjectId, {int page = 1, int size = 20}) async {
    final response = await ApiClient.I.dio.get('/wrong-questions/list', queryParameters: {
      'subjectId': subjectId,
      'page': page,
      'size': size,
    });
    final data = response.data['data'];
    final list = data is List ? data : (data is Map ? (data['list'] as List<dynamic>? ?? []) : []);
    return list.map((e) => WrongQuestion.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// 删除错题
  Future<void> deleteWrongQuestion(int id) async {
    await ApiClient.I.dio.delete('/wrong-questions/$id');
  }

  /// 开始AI错题训练
  Future<Map<String, dynamic>> startTraining(String subjectId) async {
    final response = await ApiClient.I.dio.post('/wrong-questions/training',
      data: {'subjectId': subjectId},
      options: Options(receiveTimeout: const Duration(seconds: 120)),
    );
    return response.data['data'] as Map<String, dynamic>;
  }

  /// 获取训练题目
  Future<List<Map<String, dynamic>>> getTrainingQuestions(String sessionId) async {
    final response = await ApiClient.I.dio.get('/wrong-questions/training/$sessionId');
    final list = response.data['data'] as List<dynamic>;
    return list.map((e) => e as Map<String, dynamic>).toList();
  }

  /// 提交训练答案
  ///
  /// 该接口可能触发 AI 批改（DeepSeek），偶发较慢，故单独放宽到 120s
  /// （与 [startTraining] 一致），避免被全局 15s receiveTimeout 误杀。
  Future<Map<String, dynamic>> submitAnswer(String sessionId, int questionOrder, String userAnswer) async {
    final response = await ApiClient.I.dio.post('/wrong-questions/training/submit',
      data: {
        'sessionId': sessionId,
        'questionOrder': questionOrder,
        'userAnswer': userAnswer,
      },
      options: Options(receiveTimeout: const Duration(seconds: 120)),
    );
    return response.data['data'] as Map<String, dynamic>;
  }

  /// 结束训练
  Future<Map<String, dynamic>> finishTraining(String sessionId) async {
    final response = await ApiClient.I.dio.post('/wrong-questions/training/finish', data: {
      'sessionId': sessionId,
    });
    return response.data['data'] as Map<String, dynamic>;
  }
}
