import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// 古诗完成记录存储。
/// 背诵和默写各自独立解锁，互不影响。
class PoemStorage {
  PoemStorage._();
  static final PoemStorage I = PoemStorage._();

  static const String _prefix = 'poem.';

  Future<void> saveResult(String poemId, String type, double accuracy) async {
    final sp = await SharedPreferences.getInstance();
    final key = '$_prefix$type.$poemId';
    await sp.setString(key, jsonEncode({'accuracy': accuracy}));
  }

  Future<Set<String>> getPassedPoemIds(String type) async {
    final sp = await SharedPreferences.getInstance();
    final prefix = '$_prefix$type.';
    final keys = sp.getKeys().where((k) => k.startsWith(prefix));
    final passed = <String>{};
    for (final key in keys) {
      final json = sp.getString(key);
      if (json == null) continue;
      try {
        final map = jsonDecode(json) as Map<String, dynamic>;
        final accuracy = (map['accuracy'] as num).toDouble();
        if (accuracy >= 0.5) {
          passed.add(key.substring(prefix.length));
        }
      } catch (_) {}
    }
    return passed;
  }
}
