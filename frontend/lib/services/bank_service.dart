import 'package:dio/dio.dart';
import '../models/bank_account.dart';
import '../models/bank_transaction.dart';
import 'api_client.dart';

class BankService {
  BankService._();
  static final BankService I = BankService._();

  Future<BankAccount> getAccount() async {
    final response = await ApiClient.I.dio.get('/bank/account');
    final data = response.data['data'] as Map<String, dynamic>;
    return BankAccount.fromJson(data);
  }

  Future<BankAccount> deposit(String accountType, int amount) async {
    final response = await ApiClient.I.dio.post(
      '/bank/deposit',
      data: {'accountType': accountType, 'amount': amount},
    );
    final data = response.data['data'] as Map<String, dynamic>;
    final accountData = data['account'] as Map<String, dynamic>;
    return BankAccount.fromJson(accountData);
  }

  Future<BankAccount> withdraw(String accountType, int amount) async {
    final response = await ApiClient.I.dio.post(
      '/bank/withdraw',
      data: {'accountType': accountType, 'amount': amount},
    );
    final data = response.data['data'] as Map<String, dynamic>;
    final accountData = data['account'] as Map<String, dynamic>;
    return BankAccount.fromJson(accountData);
  }

  Future<Map<String, dynamic>> getTransactions({int page = 1, int size = 20}) async {
    final response = await ApiClient.I.dio.get(
      '/bank/transactions',
      queryParameters: {'page': page, 'size': size},
    );
    final data = response.data['data'] as Map<String, dynamic>;
    final list = (data['list'] as List<dynamic>? ?? [])
        .map((e) => BankTransaction.fromJson(e as Map<String, dynamic>))
        .toList();
    return {
      'list': list,
      'total': data['total'] ?? 0,
      'page': data['page'] ?? 1,
      'size': data['size'] ?? 20,
    };
  }
}
