import 'package:flutter_test/flutter_test.dart';
import 'package:xiaohua_class/models/challenge/english_video.dart';
import 'package:xiaohua_class/pages/challenge/english_video_list_page.dart';
import 'package:xiaohua_class/pages/challenge/quiz_page.dart';
import 'package:xiaohua_class/services/keyboard_settings.dart';

EnglishVideo video(int n, {required bool quiz, bool watched = false}) =>
    EnglishVideo(
      videoId: 'en-grammar-${n.toString().padLeft(2, '0')}',
      title: 'P$n',
      section: n <= 2 ? '先导篇' : '动词篇',
      sectionNo: n <= 2 ? 1 : 2,
      orderNo: n,
      quizRequired: quiz,
      durationSec: 60,
      videoUrl: '/api/file/download/english_videos/$n.mp4',
      watched: watched,
    );

void main() {
  test('EnglishVideo parses section and quiz flags', () {
    final value = EnglishVideo.fromJson({
      'videoId': 'en-grammar-01',
      'title': '请先看这里',
      'section': '先导篇',
      'sectionNo': 1,
      'orderNo': 1,
      'quizRequired': false,
      'durationSec': 411,
      'videoUrl': '/video.mp4',
      'watched': true,
    });
    expect(value.section, '先导篇');
    expect(value.quizRequired, isFalse);
    expect(value.watched, isTrue);
  });

  test('unlock chain accepts watched intro but requires passed formal lesson',
      () {
    final values = [
      video(1, quiz: false, watched: true),
      video(2, quiz: false, watched: true),
      video(3, quiz: true, watched: true),
      video(4, quiz: true),
      video(5, quiz: true),
    ];
    expect(EnglishVideoListPage.calculateLockedIds(values, {}, false),
        {'en-grammar-04', 'en-grammar-05'});
    expect(
        EnglishVideoListPage.calculateLockedIds(
            values, {'en-grammar-03'}, false),
        {'en-grammar-05'});
    expect(EnglishVideoListPage.calculateLockedIds(values, {}, true), isEmpty);
  });

  test('English answers normalize case, full-width text, quotes and spaces',
      () {
    expect(QuizPage.normalizeTextAnswer('  Ｈｅ  said “YES”  '), 'he said "yes"');
  });

  test('English keyboard default adapts to answer language', () {
    // 纯英文/字母数字答案 → 英文键盘
    expect(QuizPage.englishKeyboardDefaultMode('goes'), InputMode.english);
    expect(QuizPage.englishKeyboardDefaultMode('A. does'), InputMode.english);
    expect(QuizPage.englishKeyboardDefaultMode('2024'), InputMode.english);
    expect(QuizPage.englishKeyboardDefaultMode(null), InputMode.english);
    // 答案含中文（语法术语、中文释义）→ 沿用全局默认输入法
    expect(QuizPage.englishKeyboardDefaultMode('一般现在时'), isNull);
    expect(QuizPage.englishKeyboardDefaultMode('美丽的'), isNull);
    expect(
        QuizPage.englishKeyboardDefaultMode('be动词 的中文意思'), isNull);
  });
}
