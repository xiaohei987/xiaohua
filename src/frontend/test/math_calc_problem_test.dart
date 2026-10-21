import 'package:flutter_test/flutter_test.dart';
import 'package:xiaohua_class/models/challenge/math_calc_problem.dart';

void main() {
  Map<String, dynamic> problemJson(dynamic figure) => {
        'problemId': 'math-1',
        'gradeSemester': '7a',
        'problemType': 'calculation',
        'content': r'计算 \(1 + 1\)',
        'figure': figure,
        'correctAnswer': '2',
      };

  test('decodes backend JSON string figure without losing the question', () {
    final problem = MathCalcProblem.fromJson(
      problemJson('{"width":300,"height":220,"points":{"A":[0.2,0.3]}}'),
    );

    expect(problem.content, r'计算 \(1 + 1\)');
    expect(problem.figure?['width'], 300);
    expect(problem.figure?['points'], isA<Map>());
  });

  test('accepts an already decoded figure map', () {
    final problem = MathCalcProblem.fromJson(
      problemJson(<String, dynamic>{'width': 240}),
    );

    expect(problem.figure, {'width': 240});
  });

  test('malformed optional figure does not hide the question', () {
    final problem = MathCalcProblem.fromJson(problemJson('{not-json'));

    expect(problem.content, r'计算 \(1 + 1\)');
    expect(problem.figure, isNull);
  });
}
