import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_config.dart';

/// Token 持久化 — 使用 SharedPreferences 存储
///
/// - Android/iOS/Web/Linux/Windows：均使用 SharedPreferences
/// - 勾选"记住我"时持久化，否则仅内存保留
class TokenStorage {
  TokenStorage._();
  static final TokenStorage I = TokenStorage._();

  String? _memToken;
  bool _initialized = false;

  Future<void> bootstrap() async {
    if (_initialized) return;
    final sp = await SharedPreferences.getInstance();

    final remember = sp.getBool(AppConfig.kRemember) ?? false;
    if (remember) {
      _memToken = sp.getString(AppConfig.kToken);
    } else {
      await sp.remove(AppConfig.kToken);
      _memToken = null;
    }
    _initialized = true;
  }

  Future<void> save({
    required String token,
    required Map<String, dynamic> user,
    required bool remember,
  }) async {
    _memToken = token;
    final sp = await SharedPreferences.getInstance();
    await sp.setBool(AppConfig.kRemember, remember);
    await sp.setString(AppConfig.kUser, jsonEncode(user));
    if (remember) {
      await sp.setString(AppConfig.kToken, token);
    } else {
      await sp.remove(AppConfig.kToken);
    }
  }

  String? get token => _memToken;

  Future<Map<String, dynamic>?> readUser() async {
    final sp = await SharedPreferences.getInstance();
    final s = sp.getString(AppConfig.kUser);
    if (s == null || s.isEmpty) return null;
    return Map<String, dynamic>.from(jsonDecode(s) as Map);
  }

  Future<void> writeUser(Map<String, dynamic> user) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(AppConfig.kUser, jsonEncode(user));
  }

  Future<void> clear() async {
    _memToken = null;
    final sp = await SharedPreferences.getInstance();
    await sp.remove(AppConfig.kToken);
    await sp.remove(AppConfig.kUser);
    await sp.remove(AppConfig.kRemember);
  }
}
