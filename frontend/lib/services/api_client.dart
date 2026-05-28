import 'package:dio/dio.dart';

import '../config/app_config.dart';
import 'token_storage.dart';

/// 后端业务异常（code != 200）
class ApiException implements Exception {
  final int code;
  final String message;
  ApiException(this.code, this.message);
  @override
  String toString() => message;
}

class ApiClient {
  ApiClient._() {
    dio = Dio(BaseOptions(
      baseUrl: AppConfig.apiBase,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      headers: {'Content-Type': 'application/json'},
    ));

    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        final token = TokenStorage.I.token;
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onResponse: (response, handler) {
        final data = response.data;
        if (data is Map && data['code'] != null) {
          final codeRaw = data['code'];
          final code = codeRaw is int ? codeRaw : int.tryParse(codeRaw.toString()) ?? 200;
          if (code != 200) {
            handler.reject(
              DioException(
                requestOptions: response.requestOptions,
                response: response,
                type: DioExceptionType.badResponse,
                error: ApiException(code, (data['msg'] ?? '请求失败').toString()),
              ),
            );
            return;
          }
        }
        handler.next(response);
      },
      onError: (e, handler) {
        final statusCode = e.response?.statusCode;
        final body = e.response?.data;
        final isLoginRequest = e.requestOptions.path == '/auth/login';

        // 登录接口的 401 是用户名/密码错误，保留原始提示
        if ((statusCode == 401 || statusCode == 403) && isLoginRequest) {
          final msg = (body is Map && body['msg'] is String)
              ? body['msg'] as String
              : '账号或密码错误';
          handler.reject(DioException(
            requestOptions: e.requestOptions,
            response: e.response,
            type: e.type,
            error: ApiException(statusCode!, msg),
          ));
          return;
        }

        // Token 过期或无效，自动跳转到登录页
        if (statusCode == 401 || statusCode == 403) {
          TokenStorage.I.clear();
          _onUnauthorized?.call();
          handler.reject(DioException(
            requestOptions: e.requestOptions,
            response: e.response,
            type: e.type,
            error: ApiException(statusCode!, '登录已过期，请重新登录'),
          ));
          return;
        }
        // 后端返回的业务错误体也会进到这里（HTTP 4xx/5xx）
        if (body is Map && body['msg'] is String) {
          final code = (body['code'] is int) ? body['code'] as int : (statusCode ?? 500);
          handler.reject(DioException(
            requestOptions: e.requestOptions,
            response: e.response,
            type: e.type,
            error: ApiException(code, body['msg'] as String),
          ));
          return;
        }
        handler.next(e);
      },
    ));
  }

  static final ApiClient I = ApiClient._();
  late final Dio dio;

  void Function()? _onUnauthorized;

  /// 设置当收到 401/403 时的跳转回调（由 main.dart 注入）
  void setOnUnauthorized(void Function() callback) {
    _onUnauthorized = callback;
  }
}

/// 把 Dio 的错误展开为人类可读的字符串。
String describeError(Object e) {
  if (e is DioException) {
    if (e.error is ApiException) return (e.error as ApiException).message;
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      return '网络超时，请检查后端是否启动';
    }
    if (e.type == DioExceptionType.connectionError) {
      return '无法连接服务器，请检查网络与后端地址';
    }
    return e.message ?? '请求失败';
  }
  if (e is ApiException) return e.message;
  return e.toString();
}
