import 'package:dio/dio.dart';

import '../../models/challenge/math_calc_problem.dart';
import '../../services/api_client.dart';

class MathCalcRepository {
  MathCalcRepository._();
  static final MathCalcRepository I = MathCalcRepository._();

  /// 云端各年级默认开放配置（/config/math-calc-grades）：
  /// true = 默认开放；false = 按学习闯关进度解锁。
  /// 拉取失败时回退到与后端一致的默认值（仅七年级开放）。
  Future<Map<String, bool>> fetchGradeDefaultOpen() async {
    const fallback = {'7': true, '8': false, '9': false};
    try {
      final response = await ApiClient.I.dio.get('/config/math-calc-grades');
      final data = response.data['data'] as Map<String, dynamic>;
      return data.map((k, v) => MapEntry(k, v == true));
    } catch (_) {
      return fallback;
    }
  }

  /// 按年级（7/8/9）让后端 AI 实时生成 10 道计算题。
  /// AI 生成耗时较长，参照试卷生成放宽接收超时。
  Future<List<MathCalcProblem>> generateProblems(String grade) async {
    final response = await ApiClient.I.dio.post(
      '/math-calc/generate',
      data: {'grade': grade},
      options: Options(receiveTimeout: const Duration(seconds: 240)),
    );
    final data = response.data['data'] as List<dynamic>;
    return data
        .map((e) => MathCalcProblem.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
