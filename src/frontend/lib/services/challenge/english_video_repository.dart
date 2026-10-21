import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../config/app_config.dart';
import '../../models/challenge/english_video.dart';
import '../../models/challenge/question.dart';
import '../api_client.dart';
import 'quiz_storage.dart';

class EnglishVideoRepository {
  EnglishVideoRepository._();
  static final EnglishVideoRepository I = EnglishVideoRepository._();
  static const _backfillKey = 'english.video.watchBackfill';

  Future<List<EnglishVideo>> fetchVideos() async {
    final response = await ApiClient.I.dio.get('/challenge/english/videos');
    final sp = await SharedPreferences.getInstance();
    return (response.data['data'] as List<dynamic>).map((e) {
      final json = Map<String, dynamic>.from(e as Map<String, dynamic>);
      final id = json['videoId'] as String;
      json['watched'] = (json['watched'] as bool? ?? false) ||
          (sp.getBool('english.video.watched.$id') ?? false);
      return EnglishVideo.fromJson(json);
    }).toList();
  }

  Future<void> markWatched(String videoId) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setBool('english.video.watched.$videoId', true);
    try {
      await ApiClient.I.dio.post('/challenge/english/videos/$videoId/watched');
    } catch (_) {
      Set<String> pending;
      try {
        pending = (jsonDecode(sp.getString(_backfillKey) ?? '[]') as List)
            .map((e) => e as String)
            .toSet();
      } catch (_) {
        pending = <String>{};
      }
      pending.add(videoId);
      await sp.setString(_backfillKey, jsonEncode(pending.toList()));
    }
  }

  Future<bool> readLocalWatched(String videoId) async =>
      (await SharedPreferences.getInstance())
          .getBool('english.video.watched.$videoId') ??
      false;

  Future<void> flushWatchBackfill() async {
    final sp = await SharedPreferences.getInstance();
    List<String> pending;
    try {
      pending = (jsonDecode(sp.getString(_backfillKey) ?? '[]') as List)
          .map((e) => e as String)
          .toList();
    } catch (_) {
      await sp.remove(_backfillKey);
      return;
    }
    final remaining = <String>[];
    for (final id in pending) {
      try {
        await ApiClient.I.dio.post('/challenge/english/videos/$id/watched');
      } catch (_) {
        remaining.add(id);
      }
    }
    if (remaining.isEmpty) {
      await sp.remove(_backfillKey);
    } else {
      await sp.setString(_backfillKey, jsonEncode(remaining));
    }
  }

  Future<List<Question>> generateQuiz(String videoId) async {
    final response = await ApiClient.I.dio.post(
      '/challenge/english/quiz/generate',
      data: {'videoId': videoId},
      options: Options(receiveTimeout: const Duration(minutes: 6)),
    );
    return (response.data['data'] as List<dynamic>)
        .map((e) => Question.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  String getVideoUrl(EnglishVideo video) {
    final base = AppConfig.apiBase.replaceAll(RegExp(r'/api$'), '');
    return base + video.videoUrl;
  }

  Future<int> getPosition(String id) async =>
      (await SharedPreferences.getInstance())
          .getInt('english.video.progress.$id') ??
      0;

  Future<void> savePosition(String id, int seconds) async =>
      (await SharedPreferences.getInstance())
          .setInt('english.video.progress.$id', seconds);

  Future<bool> isPassed(String id) async =>
      (await QuizStorage.I.getPassedLessonIds()).contains(id);
}
