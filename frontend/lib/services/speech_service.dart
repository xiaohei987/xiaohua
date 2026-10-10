import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import 'api_client.dart';

class SpeechService {
  SpeechService._();
  static final SpeechService I = SpeechService._();

  final FlutterSoundRecorder _recorder = FlutterSoundRecorder();
  bool _available = true;
  bool _initialized = false;
  bool _isListening = false;
  bool _starting = false;
  bool _stopRequestedDuringStart = false;
  String? _recordingPath;
  String? _lastSpeechResultId;

  Future<bool> init() async {
    if (_initialized && _available) return true;
    var status = await Permission.microphone.status;
    if (!status.isGranted) {
      status = await Permission.microphone.request();
    }
    if (!status.isGranted) {
      _available = false;
      debugPrint('Speech: 没有录音权限');
      return false;
    }

    try {
      await _recorder.openRecorder();
      _available = true;
      _initialized = true;
      debugPrint('Speech: 录音模块初始化成功');
    } catch (e) {
      _available = false;
      debugPrint('Speech: 录音模块初始化失败 - $e');
    }
    return _available;
  }

  bool get isAvailable => _available;
  bool get isListening => _isListening;
  String? get lastSpeechResultId => _lastSpeechResultId;

  Future<void> startListening() async {
    if (!_available) {
      debugPrint('Speech: 录音不可用');
      return;
    }
    // 重入防护：启动是异步的（权限弹窗/初始化可能超过 1 秒），诗词/知识点页的
    // 自动重启定时器会在启动未完成时再次调用。并发第二次 startRecorder 会抛
    // "already recording"，让页面误以为录音失败而麦克风实际还在转
    if (_starting) return;

    _starting = true;
    try {
      _lastSpeechResultId = null;
      _stopRequestedDuringStart = false;
      final tempDir = await getTemporaryDirectory();
      final dir = Directory('${tempDir.path}/speech');
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }

      // Android 用 AAC（走 MediaRecorder，兼容性更好）
      // iOS/Web 也用 AAC
      final ext = kIsWeb ? 'm4a' : (Platform.isAndroid ? 'm4a' : 'wav');
      _recordingPath =
          '${dir.path}/speech_${DateTime.now().millisecondsSinceEpoch}.$ext';

      if (Platform.isAndroid) {
        // Android: AAC 编码，MediaRecorder API，兼容性最好
        await _recorder.startRecorder(
          toFile: _recordingPath,
          codec: Codec.aacMP4,
          bitRate: 64000,
          sampleRate: 16000,
          numChannels: 1,
        );
      } else if (kIsWeb) {
        await _recorder.startRecorder(
          toFile: _recordingPath,
          codec: Codec.aacMP4,
          bitRate: 64000,
          numChannels: 1,
          sampleRate: 44100,
        );
      } else {
        // iOS: PCM WAV
        await _recorder.startRecorder(
          toFile: _recordingPath,
          codec: Codec.pcm16WAV,
          numChannels: 1,
          sampleRate: 16000,
        );
      }

      _isListening = true;
      debugPrint('Speech: 开始录音 -> $_recordingPath');
      // 启动过程中页面可能已经 dispose 并请求停止：立即停掉刚启动的录音，
      // 否则麦克风会无人认领地一直开着
      if (_stopRequestedDuringStart) {
        debugPrint('Speech: 启动期间收到停止请求，立即停止录音');
        await _recorder.stopRecorder();
        _isListening = false;
        _stopRequestedDuringStart = false;
      }
    } catch (e) {
      debugPrint('Speech: 录音启动失败 - $e');
      rethrow;
    } finally {
      _starting = false;
    }
  }

  Future<String?> stopListening({String? antiCheatSessionId}) async {
    // 录音正在启动（权限弹窗/初始化）时请求停止：startListening 完成后会自动停
    if (_starting) {
      _stopRequestedDuringStart = true;
      return null;
    }
    if (!_isListening) return null;
    _isListening = false;

    try {
      final path = await _recorder.stopRecorder();
      debugPrint('Speech: 录音结束 -> $path');
      if (path == null) {
        debugPrint('Speech: stopRecorder 返回 null');
        return null;
      }

      final file = File(path);
      final size = await file.length();
      debugPrint('Speech: 录音文件大小 = $size bytes');
      if (size < 1000) {
        debugPrint('Speech: 录音文件过小($size bytes)，未捕获到音频');
        try {
          file.deleteSync();
        } catch (_) {}
        return null;
      }

      final text =
          await _recognize(path, antiCheatSessionId: antiCheatSessionId);
      try {
        file.deleteSync();
      } catch (_) {}
      return text;
    } catch (e) {
      debugPrint('Speech: 停止录音失败 - $e');
      return null;
    }
  }

  Future<String?> _recognize(String filePath,
      {String? antiCheatSessionId}) async {
    try {
      final isM4a = filePath.endsWith('.m4a');
      final uploadName = isM4a ? 'audio.m4a' : 'audio.wav';
      final formData = FormData.fromMap({
        'audio': await MultipartFile.fromFile(filePath, filename: uploadName),
      });

      final response = await ApiClient.I.dio.post(
        antiCheatSessionId == null
            ? '/speech/recognize'
            : '/anti-cheat/sessions/$antiCheatSessionId/speech/recognize',
        data: formData,
        options: Options(
          receiveTimeout: const Duration(seconds: 30),
          contentType: 'multipart/form-data',
        ),
      );

      final data = response.data;
      if (data is Map && data['code'] == 200 && data['data'] != null) {
        final text = data['data']['text'] ?? '';
        _lastSpeechResultId = data['data']['speechResultId']?.toString();
        debugPrint('Speech: 识别结果="$text"');
        return text;
      }
      return null;
    } catch (e) {
      debugPrint('Speech: 识别失败 - $e');
      // 网络失败时返回 null（与识别失败一致），不能把错误文案当成听写文本
      // 返回给页面——页面会把非 null 结果当作有效语音输入填入答案。
      return null;
    }
  }
}
