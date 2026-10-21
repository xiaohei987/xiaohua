import 'package:flutter_test/flutter_test.dart';
import 'package:xiaohua_class/models/challenge/math_video.dart';

void main() {
  test('MathVideo.fromJson 解析完整字段', () {
    final v = MathVideo.fromJson({
      'videoId': 'mv001',
      'title': '1.1.1 正数与负数',
      'chapterNo': 1,
      'orderNo': 1,
      'durationSec': 120,
      'videoUrl': '/api/file/download/uploads/math_videos/mv001.mp4',
      'watched': true,
    });
    expect(v.videoId, 'mv001');
    expect(v.title, '1.1.1 正数与负数');
    expect(v.chapterNo, 1);
    expect(v.orderNo, 1);
    expect(v.durationSec, 120);
    expect(v.videoUrl, '/api/file/download/uploads/math_videos/mv001.mp4');
    expect(v.watched, true);
  });

  test('MathVideo.fromJson 缺省字段安全', () {
    final v = MathVideo.fromJson({
      'videoId': 'mv002',
      'title': '测试',
    });
    expect(v.chapterNo, 0);
    expect(v.orderNo, 0);
    expect(v.durationSec, 0);
    expect(v.videoUrl, '');
    expect(v.watched, false);
  });
}
