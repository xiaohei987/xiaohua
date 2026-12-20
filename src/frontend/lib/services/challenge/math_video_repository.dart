import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../config/app_config.dart';
import '../../models/challenge/math_video.dart';
import '../../models/challenge/question.dart';
import '../../models/challenge/subtitle.dart';
import '../api_client.dart';
import 'quiz_storage.dart';

/// 数学视频闯关后端 API 调用 + 本地观看状态存储
class MathVideoRepository {
  MathVideoRepository._();
  static final MathVideoRepository I = MathVideoRepository._();

  static const String _watchBackfillKey = 'video.watchBackfill';

  Future<List<MathVideo>> fetchVideos(String gradeId) async {
    final response = await ApiClient.I.dio.get('/challenge/math/videos',
        queryParameters: {'grade': gradeId});
    final data = response.data['data'] as List<dynamic>;
    return data
        .map((e) => MathVideo.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// 拉取字幕时间轴（无字幕返回空列表，模式同语文模块）
  Future<List<SubtitleLine>> fetchSubtitles(String videoId) async {
    try {
      final response =
          await ApiClient.I.dio.get('/challenge/math/videos/$videoId/subtitles');
      final data = response.data['data'];
      if (data is String) {
        if (data.trim().isEmpty) return [];
        final list = jsonDecode(data) as List<dynamic>;
        return list
            .map((e) => SubtitleLine.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      if (data is List) {
        return data
            .map((e) => SubtitleLine.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  /// 标记首次看完（幂等）。失败时写入积压队列，下次进入列表/播放页时重发。
  Future<void> markWatched(String videoId) async {
    try {
      await ApiClient.I.dio.post('/challenge/math/videos/$videoId/watched');
      final sp = await SharedPreferences.getInstance();
      await sp.setBool('video.watched.$videoId', true);
    } catch (e) {
      await _enqueueBackfill(videoId);
    }
  }

  /// 本地是否已标记看完（离线快速判断，权威以云端为准）
  Future<bool> readLocalWatched(String videoId) async {
    final sp = await SharedPreferences.getInstance();
    return sp.getBool('video.watched.$videoId') ?? false;
  }

  Future<void> setLocalWatched(String videoId) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setBool('video.watched.$videoId', true);
  }

  /// 出题（每次新生成 10 题：7 选择 + 3 填空）
  Future<List<Question>> generateQuiz(String videoId) async {
    // 文本题生成最长 120 秒，图片题还会继续并行生图；不能沿用全局 15 秒超时，
    // 否则客户端会在后端仍正常生成时误判失败并重复提交请求。
    final response = await ApiClient.I.dio.post(
      '/challenge/math/quiz/generate',
      data: {'videoId': videoId},
      options: Options(receiveTimeout: const Duration(minutes: 6)),
    );
    final data = response.data['data'] as List<dynamic>;
    return data.map((e) => Question.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// 完整播放地址（防御双 /api 前缀：apiBase 本身以 /api 结尾）
  String getVideoUrl(MathVideo video) {
    final base = AppConfig.apiBase.replaceAll(RegExp(r'/api$'), '');
    return base + video.videoUrl;
  }

  /// 本地断点续播位置（秒）
  Future<int> getPosition(String videoId) async {
    final sp = await SharedPreferences.getInstance();
    return sp.getInt('video.progress.$videoId') ?? 0;
  }

  Future<void> savePosition(String videoId, int seconds) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setInt('video.progress.$videoId', seconds);
  }

  /// 该视频是否已通过闯关（本地判定，与现有解锁逻辑一致）
  Future<bool> isPassed(String videoId) async {
    final passedIds = await QuizStorage.I.getPassedLessonIds();
    return passedIds.contains(videoId);
  }

  // ===== 看完上报积压重发 =====

  Future<void> _enqueueBackfill(String videoId) async {
    try {
      final sp = await SharedPreferences.getInstance();
      final list = (jsonDecode(sp.getString(_watchBackfillKey) ?? '[]') as List)
          .map((e) => e as String)
          .toList();
      list.add(videoId);
      await sp.setString(_watchBackfillKey, jsonEncode(list));
    } catch (_) {
      // 积压写入失败则放弃（极端情况）
    }
  }

  /// 重发积压的看完上报。列表页/播放页加载时调用。
  Future<void> flushWatchBackfill() async {
    try {
      final sp = await SharedPreferences.getInstance();
      final raw = sp.getString(_watchBackfillKey);
      if (raw == null || raw.isEmpty) return;
      List<dynamic> list;
      try {
        list = jsonDecode(raw) as List;
      } catch (_) {
        // 数据损坏：清掉自愈，避免机制永久失效
        await sp.remove(_watchBackfillKey);
        return;
      }
      for (final videoId in list.map((e) => e as String)) {
        try {
          await ApiClient.I.dio.post('/challenge/math/videos/$videoId/watched');
        } catch (_) {
          return; // 仍失败，保留剩余积压下次再发
        }
      }
      await sp.remove(_watchBackfillKey);
    } catch (_) {
      // 忽略
    }
  }
}
