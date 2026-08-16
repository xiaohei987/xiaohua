import 'package:dio/dio.dart';

import '../models/withdraw_request.dart';
import 'api_client.dart';

class WithdrawService {
  WithdrawService._();
  static final WithdrawService I = WithdrawService._();

  /// 我的信息：收款码列表、进行中申请、兑换比例、金币余额
  Future<Map<String, dynamic>> getInfo() async {
    final resp = await ApiClient.I.dio.get('/withdraw/info');
    return resp.data['data'] as Map<String, dynamic>;
  }

  /// 上传/更新个人收款码（imageUrl 为 /api/file/download/xxx）
  Future<void> uploadQrcode(String channel, String imageUrl) async {
    await ApiClient.I.dio.post('/withdraw/qrcode', data: {
      'channel': channel,
      'imageUrl': imageUrl,
    });
  }

  /// 发起提现
  Future<WithdrawRequest> apply(int coinAmount, String channel) async {
    final resp = await ApiClient.I.dio.post('/withdraw/apply', data: {
      'coinAmount': coinAmount,
      'channel': channel,
    });
    final data = resp.data['data'] as Map<String, dynamic>;
    return WithdrawRequest.fromJson(data['request'] as Map<String, dynamic>);
  }

  /// 我的提现记录
  Future<Map<String, dynamic>> getRequests({int page = 1, int size = 20}) async {
    final resp = await ApiClient.I.dio.get('/withdraw/requests', queryParameters: {
      'page': page,
      'size': size,
    });
    final data = resp.data['data'] as Map<String, dynamic>;
    final list = (data['list'] as List<dynamic>? ?? [])
        .map((e) => WithdrawRequest.fromJson(e as Map<String, dynamic>))
        .toList();
    return {
      'list': list,
      'total': data['total'] ?? 0,
      'page': data['page'] ?? 1,
      'size': data['size'] ?? 20,
    };
  }

  /// 取消进行中的提现
  Future<void> cancel(int id) async {
    await ApiClient.I.dio.post('/withdraw/cancel/$id');
  }

  /// 管理员：提现记录列表（可按状态过滤，含 username/realName）
  Future<Map<String, dynamic>> adminListRequests(
      {int page = 1, int size = 20, String? status}) async {
    final resp = await ApiClient.I.dio.get('/admin/withdraw/requests',
        queryParameters: {
          'page': page,
          'size': size,
          if (status != null && status.isNotEmpty) 'status': status,
        });
    final data = resp.data['data'] as Map<String, dynamic>;
    final list = (data['list'] as List<dynamic>? ?? [])
        .map((e) => WithdrawRequest.fromJson(e as Map<String, dynamic>))
        .toList();
    return {
      'list': list,
      'total': data['total'] ?? 0,
      'page': data['page'] ?? 1,
      'size': data['size'] ?? 20,
    };
  }

  /// 管理员：手动标记提现成功（到账确认补单）
  Future<void> adminMarkPaid(int id) async {
    await ApiClient.I.dio.post('/admin/withdraw/requests/$id/mark-paid');
  }

  /// 上传图片，返回 /api/file/download/xxx 相对路径
  Future<String> uploadImage(List<int> bytes, String filename) async {
    final form = FormData.fromMap({
      'file': MultipartFile.fromBytes(bytes, filename: filename),
    });
    final resp = await ApiClient.I.dio.post('/file/upload', data: form);
    return resp.data['data'] as String;
  }
}
