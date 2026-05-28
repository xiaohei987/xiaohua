import '../../models/challenge/math_calc_problem.dart';
import '../../services/api_client.dart';

class MathCalcRepository {
  MathCalcRepository._();
  static final MathCalcRepository I = MathCalcRepository._();

  Future<List<Map<String, dynamic>>> getGradeSemesters() async {
    final response = await ApiClient.I.dio.get('/math-calc/grade-semesters');
    final data = response.data['data'] as List<dynamic>;
    return data.map((e) => e as Map<String, dynamic>).toList();
  }

  Future<List<MathCalcProblem>> getProblems(String gradeSemester) async {
    final response =
        await ApiClient.I.dio.get('/math-calc/problems/$gradeSemester');
    final data = response.data['data'] as List<dynamic>;
    return data
        .map((e) => MathCalcProblem.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
