import 'package:flutter_test/flutter_test.dart';
import 'package:xiaohua_class/models/recite/recite_point.dart';

/// 统一背诵模块的核心数据契约：挖空解析与讲义分块。
/// 四学科共用此模型，这些测试即统一模块的接口面。
void main() {
  test('blanks 按出现顺序提取全部 {答案}', () {
    final point = RecitePoint.fromJson(const {
      'id': 1,
      'seq': 2,
      'chapter': '第一章',
      'title': '鸦片战争{1840年}爆发',
      'content': '鸦片战争于{1840年}爆发，{南京条约}于1842年签订',
      'isTable': 0,
    });

    expect(point.blanks, ['1840年', '南京条约']);
  });

  test('fullLines 去掉花括号、表格分隔符按空格连读、按行拆分', () {
    final point = RecitePoint.fromJson(const {
      'id': 1,
      'seq': 1,
      'chapter': '',
      'title': '',
      'content': '第一行{答案一}\n表格|单元|格\n\n第二行{答案二}',
      'isTable': 0,
    });

    expect(point.fullLines, ['第一行答案一', '表格 单元 格', '第二行答案二']);
  });

  test('worksheetBlocks：连续含 | 的行归为一张表，其余为正文行', () {
    final point = RecitePoint.fromJson(const {
      'id': 1,
      'seq': 1,
      'chapter': '',
      'title': '',
      'content': '标题行\n表头一|表头二\n值一|{值二}\n正文行',
      'isTable': 0,
    });

    final blocks = point.worksheetBlocks;
    expect(blocks.length, 3);
    expect(blocks[0].isTable, isFalse);
    expect(blocks[0].textLine, '标题行');
    expect(blocks[1].isTable, isTrue);
    expect(blocks[1].rows, [
      ['表头一', '表头二'],
      ['值一', '{值二}'],
    ]);
    expect(blocks[2].textLine, '正文行');
  });

  test('worksheetBlocks 的空顺序与 blanks 全局顺序一致（填空索引对齐）', () {
    final point = RecitePoint.fromJson(const {
      'id': 1,
      'seq': 1,
      'chapter': '',
      'title': '题{甲}',
      'content': '题{甲}\n行一{乙}与{丙}\n表格|{丁}',
      'isTable': 0,
    });

    final blocks = point.worksheetBlocks;
    final inOrder = <String>[];
    for (final b in blocks) {
      final text = b.isTable ? b.rows!.expand((r) => r).join('\n') : b.textLine!;
      inOrder.addAll(
          RegExp(r'\{([^{}]*)\}').allMatches(text).map((m) => m.group(1)!));
    }

    expect(inOrder, point.blanks);
  });

  test('displayTitle/fullTitle 分别给出挖空版与完整版标题', () {
    final point = RecitePoint.fromJson(const {
      'id': 1,
      'seq': 1,
      'chapter': '',
      'title': '《{背影}》的作者是{朱自清}',
      'content': '',
      'isTable': 0,
    });

    expect(point.displayTitle, contains('＿＿＿＿'));
    expect(point.displayTitle, isNot(contains('背影')));
    expect(point.fullTitle, '《背影》的作者是朱自清');
  });

  test('isTable 由 1 解析为 true，缺省为 false', () {
    RecitePoint fromJson(Map<String, dynamic> json) =>
        RecitePoint.fromJson(json);

    expect(
        fromJson(const {
          'id': 1,
          'seq': 1,
          'chapter': '',
          'title': '',
          'content': '',
          'isTable': 1
        }).isTable,
        isTrue);
    expect(
        fromJson(const {'id': 1, 'seq': 1, 'chapter': '', 'title': '', 'content': ''})
            .isTable,
        isFalse);
  });
}
