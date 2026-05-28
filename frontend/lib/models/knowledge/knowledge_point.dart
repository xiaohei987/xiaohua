import 'dart:convert';

class KnowledgePoint {
  final String pointId;
  final String bookId;
  final int lessonOrder;
  final String lessonTitle;
  final int pointOrder;
  final String title;
  final String content;
  final List<String> keywords;
  final int keywordCount;

  KnowledgePoint({
    required this.pointId,
    required this.bookId,
    required this.lessonOrder,
    required this.lessonTitle,
    required this.pointOrder,
    required this.title,
    required this.content,
    required this.keywords,
    required this.keywordCount,
  });

  factory KnowledgePoint.fromJson(Map<String, dynamic> json) {
    List<String> parseKeywords(dynamic value) {
      if (value == null) return [];
      if (value is List) {
        return value.map((e) => e.toString()).toList();
      }
      if (value is String) {
        try {
          final decoded = jsonDecode(value);
          if (decoded is List) {
            return decoded.map((e) => e.toString()).toList();
          }
        } catch (_) {
          // fallback: split by comma
          return value.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
        }
      }
      return [];
    }

    return KnowledgePoint(
      pointId: json['pointId'] as String,
      bookId: json['bookId'] as String,
      lessonOrder: (json['lessonOrder'] as num?)?.toInt() ?? 0,
      lessonTitle: json['lessonTitle'] as String,
      pointOrder: (json['pointOrder'] as num?)?.toInt() ?? 0,
      title: json['title'] as String,
      content: json['content'] as String,
      keywords: parseKeywords(json['keywords']),
      keywordCount: (json['keywordCount'] as num?)?.toInt() ?? 0,
    );
  }

  /// 匹配内容中的序号标记（行首）
  static final _markerPattern = RegExp(
    r'^\s*(?:'
    r'[（(]\s*\d+\s*[)）]'       // （1）或 (1)
    r'|\d+[\.．、]'              // 1. 1、1．
    r'|[①-⑳]'                   // 圆圈数字
    r'|[一二三四五六七八九十百千]+[、\.]'  // 一、二、
    r')\s*',
  );

  /// 将 content 按序号拆分为子项列表。
  /// 如果内容中没有可识别的序号，返回包含整个 content 的单元素列表。
  List<String> get subItems {
    if (content.isEmpty) return [content];

    final lines = content.split(RegExp(r'[\n\r]+'));
    if (lines.length <= 1) return [content];

    final items = <String>[];
    StringBuffer? currentItem;

    for (final line in lines) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) continue;

      if (_markerPattern.hasMatch(trimmed)) {
        // 新子项开始
        if (currentItem != null && currentItem.toString().trim().isNotEmpty) {
          items.add(currentItem.toString().trim());
        }
        currentItem = StringBuffer(trimmed);
      } else {
        // 继续当前子项
        if (currentItem == null) {
          currentItem = StringBuffer(trimmed);
        } else {
          currentItem.write('\n');
          currentItem.write(trimmed);
        }
      }
    }

    if (currentItem != null && currentItem.toString().trim().isNotEmpty) {
      items.add(currentItem.toString().trim());
    }

    // 如果只有1个或0个子项，说明没有序号，返回整个content
    if (items.length <= 1) return [content];
    return items;
  }

  /// 将指定子项内容按中文标点和换行拆分为句子列表，用于默写逐句对比
  List<String> getSubItemLines(int index) {
    final items = subItems;
    if (index < 0 || index >= items.length) return lines;
    final subContent = items[index];
    if (subContent.isEmpty) return [];
    final segments = subContent
        .split(RegExp(r'[\n\r]+'))
        .expand((paragraph) => paragraph.split(RegExp(r'([。！？；])')))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    return segments;
  }

  /// 将 content 按中文标点和换行拆分为句子列表，用于默写逐句对比
  List<String> get lines {
    if (content.isEmpty) return [];
    // 先按换行拆分，再按中文句末标点拆分
    final segments = content
        .split(RegExp(r'[\n\r]+'))
        .expand((paragraph) => paragraph.split(RegExp(r'([。！？；])')))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    return segments;
  }

  Map<String, dynamic> toJson() {
    return {
      'pointId': pointId,
      'bookId': bookId,
      'lessonOrder': lessonOrder,
      'lessonTitle': lessonTitle,
      'pointOrder': pointOrder,
      'title': title,
      'content': content,
      'keywords': keywords,
      'keywordCount': keywordCount,
    };
  }
}
