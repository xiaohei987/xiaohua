import 'package:flutter_test/flutter_test.dart';
import 'package:xiaohua_class/pages/challenge/quiz_page.dart';

void main() {
  group('normalizeLatex 答案归一化', () {
    test('\\frac{7}{10} → 7/10（用户填 7/10 可匹配）', () {
      expect(QuizPage.normalizeLatex(r'\frac{7}{10}'), '7/10');
    });

    test('去掉 \\( \\) 分隔符', () {
      expect(QuizPage.normalizeLatex(r'\(x+1\)'), 'x+1');
    });

    test(r'去掉 $ 分隔符', () {
      expect(QuizPage.normalizeLatex(r'$x^2$'), 'x^2');
    });

    test('常见命令转符号', () {
      expect(QuizPage.normalizeLatex(r'a\times b'), 'a× b');
      expect(QuizPage.normalizeLatex(r'a\geq b'), 'a≥ b');
      expect(QuizPage.normalizeLatex(r'\sqrt{4}'), '√{4}');
      expect(QuizPage.normalizeLatex(r'\pi'), 'π');
    });

    test('普通文本不变', () {
      expect(QuizPage.normalizeLatex('3 5'), '3 5');
      expect(QuizPage.normalizeLatex('正数'), '正数');
    });

    test('带分式的完整答案', () {
      expect(QuizPage.normalizeLatex(r'\(-\frac{1}{2}\)'), '-1/2');
    });
  });
}
