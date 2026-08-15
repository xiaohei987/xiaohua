import 'package:dio/dio.dart';

import '../../models/exam/exam_paper.dart';
import '../../models/exam/exam_result.dart';
import '../api_client.dart';

class ExamRepository {
  ExamRepository._();
  static final ExamRepository I = ExamRepository._();

  Future<List<Map<String, dynamic>>> getSubjects() async {
    final response = await ApiClient.I.dio.get('/exam/subjects');
    final data = response.data['data'] as List<dynamic>;
    return data.map((e) => e as Map<String, dynamic>).toList();
  }

  Future<List<ExamPaper>> getPapers(String subjectId,
      {String? gradeId, String? semester}) async {
    final response = await ApiClient.I.dio.get('/exam/papers', queryParameters: {
      'subjectId': subjectId,
      if (gradeId != null) 'gradeId': gradeId,
      if (semester != null) 'semester': semester,
    });
    final data = response.data['data'] as List<dynamic>;
    return data.map((e) => ExamPaper.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Map<String, dynamic>> getPaperDetail(String paperId) async {
    final response = await ApiClient.I.dio.get('/exam/papers/$paperId');
    return response.data['data'] as Map<String, dynamic>;
  }

  Future<ExamResult> startExam(String paperId) async {
    final response = await ApiClient.I.dio.post('/exam/start', data: {
      'paperId': paperId,
    });
    return ExamResult.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> submitAnswer(String resultId, String questionId, String userAnswer,
      {int? answerTime}) async {
    final response = await ApiClient.I.dio.post('/exam/submit', data: {
      'resultId': resultId,
      'questionId': questionId,
      'userAnswer': userAnswer,
      if (answerTime != null) 'answerTime': answerTime,
    });
    return response.data['data'] as Map<String, dynamic>;
  }

  Future<ExamResult> finishExam(String resultId) async {
    final response = await ApiClient.I.dio.post('/exam/finish', data: {
      'resultId': resultId,
    });
    return ExamResult.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  Future<List<ExamResult>> getHistory() async {
    final response = await ApiClient.I.dio.get('/exam/history');
    final data = response.data['data'] as List<dynamic>;
    return data.map((e) => ExamResult.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Map<String, dynamic>> getResultDetail(String resultId) async {
    final response = await ApiClient.I.dio.get('/exam/results/$resultId');
    return response.data['data'] as Map<String, dynamic>;
  }

  // ============ 随机组卷接口 ============

  /// 生成随机试卷
  Future<Map<String, dynamic>> generatePaper({
    required String subjectId,
    required String gradeId,
    required String semester,
    String? chapter,
  }) async {
    final response = await ApiClient.I.dio.post('/exam/generate',
      data: {
        'subjectId': subjectId,
        'gradeId': gradeId,
        'semester': semester,
        if (chapter != null) 'chapter': chapter,
      },
      options: Options(
        // 历史等科目组卷含 AI 并行生图（题目生成120s + 配图限时150s），需放宽超时
        receiveTimeout: const Duration(seconds: 360),
      ),
    );
    return response.data['data'] as Map<String, dynamic>;
  }

  /// 获取随机试卷详情
  Future<Map<String, dynamic>> getRandomPaperDetail(String randomPaperId) async {
    final response = await ApiClient.I.dio.get('/exam/generate/$randomPaperId');
    return response.data['data'] as Map<String, dynamic>;
  }

  /// 开始随机试卷考试
  Future<ExamResult> startRandomExam(String randomPaperId) async {
    final response = await ApiClient.I.dio.post('/exam/generate/$randomPaperId/start');
    return ExamResult.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  /// 获取未完成的考试
  Future<Map<String, dynamic>?> getOngoingExam() async {
    final response = await ApiClient.I.dio.get('/exam/ongoing');
    final data = response.data['data'] as Map<String, dynamic>;
    if (data['hasOngoing'] == true) {
      return data;
    }
    return null;
  }

  /// 获取考试已提交的答案列表
  Future<List<Map<String, dynamic>>> getResultAnswers(String resultId) async {
    final response = await ApiClient.I.dio.get('/exam/results/$resultId/answers');
    final data = response.data['data'] as List<dynamic>;
    return data.map((e) => e as Map<String, dynamic>).toList();
  }

  /// 放弃未完成的考试
  Future<void> abandonOngoingExam() async {
    await ApiClient.I.dio.post('/exam/abandon');
  }

  /// 获取分类统计
  Future<List<Map<String, dynamic>>> getCategoryStats({
    required String subjectId,
    required String gradeId,
    required String semester,
  }) async {
    final response = await ApiClient.I.dio.get('/exam/category-stats', queryParameters: {
      'subjectId': subjectId,
      'gradeId': gradeId,
      'semester': semester,
    });
    final data = response.data['data'] as List<dynamic>;
    return data.map((e) => e as Map<String, dynamic>).toList();
  }
}
