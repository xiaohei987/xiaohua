/// 历史背诵知识点（content 中 {答案} 为占位符）
class HistoryRecitePoint {
  final int id;
  final int seq;
  final String chapter;
  final String title;
  final String content;
  final bool isTable;

  const HistoryRecitePoint({
    required this.id,
    required this.seq,
    required this.chapter,
    required this.title,
    required this.content,
    required this.isTable,
  });

  factory HistoryRecitePoint.fromJson(Map<String, dynamic> json) {
    return HistoryRecitePoint(
      id: (json['id'] as num).toInt(),
      seq: (json['seq'] as num).toInt(),
      chapter: (json['chapter'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      content: (json['content'] as String?) ?? '',
      isTable: ((json['isTable'] as num?) ?? 0).toInt() == 1,
    );
  }

  static final _blankPattern = RegExp(r'\{([^{}]*)\}');

  /// 所有填空答案（按出现顺序）
  List<String> get blanks {
    return _blankPattern.allMatches(content).map((m) => m.group(1)!.trim()).toList();
  }

  /// 去除 {答案} 标记后的完整句子行（背诵/默写用）
  List<String> get fullLines {
    return _toLines(content.replaceAllMapped(_blankPattern, (m) => m.group(1)!));
  }

  /// 标题去标记版（{答案} 替换为下划线，学习隐藏/填空时用）
  String get displayTitle => title.replaceAll(_blankPattern, '＿＿＿＿');

  /// 标题完整版（去花括号保留答案，背诵/默写提示时用）
  String get fullTitle => title.replaceAllMapped(_blankPattern, (m) => m.group(1)!);

  List<String> _toLines(String text) {
    return text
        .split(RegExp(r'[\n\r]+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
  }

  /// 填空用：原始行（保留 {答案}）+ 每行的空答案
  List<({String rawLine, String displayLine, List<String> answers})> get blankRows {
    final rows = <({String rawLine, String displayLine, List<String> answers})>[];
    for (final raw in content.split(RegExp(r'[\n\r]+'))) {
      final line = raw.trim();
      if (line.isEmpty) continue;
      final answers = _blankPattern
          .allMatches(line)
          .map((m) => m.group(1)!.trim())
          .where((s) => s.isNotEmpty)
          .toList();
      final display = line.replaceAll(_blankPattern, '＿＿＿＿');
      rows.add((rawLine: line, displayLine: display, answers: answers));
    }
    return rows;
  }
}
