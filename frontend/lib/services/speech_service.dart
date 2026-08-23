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

  Future<void> startListening(Function(String) onResult) async {
    if (!_available) {
      debugPrint('Speech: 录音不可用');
      return;
    }

    try {
      _lastSpeechResultId = null;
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
    } catch (e) {
      debugPrint('Speech: 录音启动失败 - $e');
      rethrow;
    }
  }

  Future<String?> stopListening({String? antiCheatSessionId}) async {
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
      return e is DioException ? '网络错误' : null;
    }
  }
}
