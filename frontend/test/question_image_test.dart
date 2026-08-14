import 'package:flutter_test/flutter_test.dart';
import 'package:xiaohua_class/models/challenge/question.dart';

void main() {
  test('Question.fromJson parses math video imageUrl', () {
    final question = Question.fromJson({
      'questionId': 'ai-mv-1',
      'questionType': 1,
      'content': '如图，求角的度数。',
      'options': ['A. 30', 'B. 60', 'C. 90', 'D. 120'],
      'correctAnswer': 'A. 30',
      'imageUrl': '/api/file/download/math_quiz_images/example.png',
    });

    expect(question.imageUrl,
        '/api/file/download/math_quiz_images/example.png');
    expect(question.options, hasLength(4));
  });

  test('Question.fromJson keeps imageUrl optional', () {
    final question = Question.fromJson({
      'questionId': 'ai-mv-2',
      'questionType': 2,
      'content': '计算 ____。',
      'correctAnswer': '2',
    });

    expect(question.imageUrl, isNull);
  });
}
