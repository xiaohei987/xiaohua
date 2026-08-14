import 'package:dio/dio.dart';

import '../../models/challenge/math_calc_problem.dart';
import '../../services/api_client.dart';

class MathCalcRepository {
  MathCalcRepository._();
  static final MathCalcRepository I = MathCalcRepository._();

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
