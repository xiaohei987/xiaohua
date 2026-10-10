import '../models/user.dart';
import 'api_client.dart';

class AuthService {
  AuthService._();
  static final AuthService I = AuthService._();

  Future<LoginResult> login(String username, String password) async {
    final res = await ApiClient.I.dio.post('/auth/login', data: {
      'username': username,
      'password': password,
    });
    final data = (res.data as Map)['data'] as Map<String, dynamic>;
    return LoginResult.fromJson(data);
  }

  Future<int> register({
    required String username,
    required String password,
    required String phone,
    required String realName,
  }) async {
    final res = await ApiClient.I.dio.post('/auth/register', data: {
      'username': username,
      'password': password,
      'phone': phone,
      'realName': realName,
    });
    final data = (res.data as Map)['data'] as Map<String, dynamic>;
    return (data['userId'] as num).toInt();
  }

  Future<User> profile() async {
    final res = await ApiClient.I.dio.get('/auth/profile');
    final data = (res.data as Map)['data'] as Map<String, dynamic>;
    return User.fromJson(data);
  }

  Future<void> resetPassword({
    required String username,
    required String realName,
    required String phone,
    required String newPassword,
  }) async {
    await ApiClient.I.dio.post('/auth/reset-password', data: {
      'username': username,
      'realName': realName,
      'phone': phone,
      'newPassword': newPassword,
    });
  }
}
