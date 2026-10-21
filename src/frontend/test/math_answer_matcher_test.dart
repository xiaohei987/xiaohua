import 'package:flutter_test/flutter_test.dart';
import 'package:xiaohua_class/utils/math_answer_matcher.dart';

void main() {
  group('MathAnswerMatcher', () {
    test('accepts a solution with Unicode minus and extra whitespace', () {
      expect(
        MathAnswerMatcher.isCorrect('x = −12\n', 'x = -12'),
        isTrue,
      );
    });

    test('accepts a bare numeric answer for a variable solution', () {
      expect(MathAnswerMatcher.isCorrect('-12', 'x = -12'), isTrue);
    });

    test('compares equivalent fractions numerically', () {
      expect(MathAnswerMatcher.isCorrect('-0.5', 'x = -1/2'), isTrue);
    });

    test('does not accept a different solution', () {
      expect(MathAnswerMatcher.isCorrect('x = -11', 'x = -12'), isFalse);
    });
  });
}
