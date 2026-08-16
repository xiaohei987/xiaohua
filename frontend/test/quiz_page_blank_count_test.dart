import 'package:flutter_test/flutter_test.dart';
import 'package:xiaohua_class/models/challenge/question.dart';
import 'package:xiaohua_class/pages/challenge/quiz_page.dart';

Question _fill(String content, String answer) => Question(
      id: 'q1',
      type: QuestionType.fillBlank,
      content: content,
      correctAnswer: answer,
    );

void main() {
  group('QuizPage.blankCountOf 填空题空数', () {
    test('题干含 ____ 占位符时按占位符个数计', () {
      expect(QuizPage.blankCountOf(_fill('3 + ____ = 7，则 ____ - 1 = 5', '4 6')), 2);
    });

    test('兼容旧数据 9 个下划线的占位符', () {
      expect(QuizPage.blankCountOf(_fill('甲________乙________丙', 'x y')), 2);
    });

    test('题干无占位符时按答案空格拆分计数（修复只渲染一个输入框的死锁）', () {
      expect(QuizPage.blankCountOf(_fill('写出两个成语', '画蛇添足 守株待兔')), 2);
    });

    test('题干无占位符时兼容顿号/逗号/分号分隔的答案', () {
      expect(QuizPage.blankCountOf(_fill('写出两个成语', '画蛇添足、守株待兔')), 2);
      expect(QuizPage.blankCountOf(_fill('写出两个成语', '画蛇添足，守株待兔')), 2);
      expect(QuizPage.blankCountOf(_fill('写出两个诗句', '床前明月光；疑是地上霜')), 2);
    });

    test('题干不足 4 个下划线不视为占位符，回退按答案计数', () {
      expect(QuizPage.blankCountOf(_fill('比 3 大的数是___', '4 5')), 2);
    });

    test('单空答案至少为 1', () {
      expect(QuizPage.blankCountOf(_fill('3 + 2 = ____', '5')), 1);
      expect(QuizPage.blankCountOf(_fill('写出这个成语', '画蛇添足')), 1);
    });

    test('非填空题固定为 1（不因题干含下划线而多渲染输入框）', () {
      const q = Question(
        id: 'q1',
        type: QuestionType.recitation,
        content: '____，疑是地上霜',
        correctAnswer: '床前明月光',
      );
      expect(QuizPage.blankCountOf(q), 1);
    });
  });
}
