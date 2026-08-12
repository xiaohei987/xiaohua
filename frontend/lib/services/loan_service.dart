import '../models/loan.dart';
import 'api_client.dart';

class LoanService {
  LoanService._();
  static final LoanService I = LoanService._();

  /// 贷款首页：额度、进行中贷款、可选期限/利率、是否可申请
  Future<Map<String, dynamic>> getInfo() async {
    final response = await ApiClient.I.dio.get('/loan/info');
    return Map<String, dynamic>.from(response.data['data'] as Map);
  }

  /// 申请借款
  Future<Loan> apply(double principal, int termDays, String channel) async {
    final response = await ApiClient.I.dio.post(
      '/loan/apply',
      data: {'principal': principal, 'termDays': termDays, 'channel': channel},
    );
    final data = response.data['data'] as Map<String, dynamic>;
    return Loan.fromJson(data['loan'] as Map<String, dynamic>);
  }

  /// 我的贷款列表
  Future<Map<String, dynamic>> getLoans({int page = 1, int size = 20}) async {
    final response = await ApiClient.I.dio.get(
      '/loan/loans',
      queryParameters: {'page': page, 'size': size},
    );
    final data = response.data['data'] as Map<String, dynamic>;
    final list = (data['list'] as List<dynamic>? ?? [])
        .map((e) => Loan.fromJson(e as Map<String, dynamic>))
        .toList();
    return {
      'list': list,
      'total': data['total'] ?? 0,
      'page': data['page'] ?? 1,
      'size': data['size'] ?? 20,
    };
  }

  /// 单笔贷款详情（含分期计划）
  Future<Loan> getLoanDetail(int id) async {
    final response = await ApiClient.I.dio.get('/loan/loans/$id');
    final data = response.data['data'] as Map<String, dynamic>;
    return Loan.fromJson(data);
  }

  /// 主动还一期
  Future<Map<String, dynamic>> repay(int installmentId) async {
    final response =
        await ApiClient.I.dio.post('/loan/installments/$installmentId/repay');
    return Map<String, dynamic>.from(response.data['data'] as Map);
  }

  /// 取消待放款贷款
  Future<void> cancel(int loanId) async {
    await ApiClient.I.dio.post('/loan/loans/$loanId/cancel');
  }
}
