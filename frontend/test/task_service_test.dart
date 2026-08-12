import 'package:flutter_test/flutter_test.dart';
import 'package:xiaohua_class/models/task/task.dart';

void main() {
  test('今日专项解析专项类型参数', () {
    final task = Task.fromJson({
      'taskId': 'ut-special',
      'taskType': 'special_practice',
      'taskName': '今日专项',
      'description': '今日专项：完成一次数学计算',
      'category': 1,
      'slot': 'practice',
      'slotName': '练习巩固',
      'paramsJson': '{"practiceType":"math"}',
      'isAvailable': true,
      'currentValue': 0,
      'targetValue': 1,
      'status': 0,
    });

    expect(task.params?['practiceType'], 'math');
    expect(task.taskName, '今日专项');
    expect(task.description, '今日专项：完成一次数学计算');
  });
}
