/// 讲义渲染块：一段正文行 或 一张表格（行 × 单元格）。
/// 单元格 / 正文行原样含 {答案} 占位符，由渲染层决定高亮还是挖空。
/// 表格来自 seed 中 is_table=1 的题：同一行单元格用 | 连接、行间 \n。
class WsBlock {
  final bool isTable;
  final String? textLine; // isTable=false：一行正文（含 {答案}）
  final List<List<String>>? rows; // isTable=true：每行的单元格列表

  const WsBlock.text(this.textLine)
      : isTable = false,
        rows = null;
  const WsBlock.table(this.rows)
      : isTable = true,
        textLine = null;
}

/// 学科背诵知识点（history/politics/geography/biology 共用，content 中 {答案} 为占位符）
class RecitePoint {
  final int id;
  final int seq;
  final String chapter;
  final String title;
  final String content;
  final bool isTable;

  const RecitePoint({
    required this.id,
    required this.seq,
    required this.chapter,
    required this.title,
    required this.content,
    required this.isTable,
  });

  factory RecitePoint.fromJson(Map<String, dynamic> json) {
    return RecitePoint(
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
  /// 表格单元格分隔符 | 当空格处理，便于背诵/默写时整段连读。
  List<String> get fullLines {
    final cleaned = content.replaceAll('|', ' ');
    return _toLines(cleaned.replaceAllMapped(_blankPattern, (m) => m.group(1)!));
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

  /// 讲义块序列（学习/填空步按讲义样式渲染用）：按 content 行顺序产出。
  /// 含 | 的行 = 表格行（连续的归为一张表），其余为正文行。
  /// 第 0 行（title）作为首个正文块；块的 {答案} 顺序与 [blanks] 全局顺序一致，
  /// 故填空步按块顺序分配输入框索引即可与答案对齐。
  List<WsBlock> get worksheetBlocks {
    final blocks = <WsBlock>[];
    List<List<String>>? table;
    void flushTable() {
      if (table != null && table!.isNotEmpty) {
        blocks.add(WsBlock.table(table!));
      }
      table = null;
    }

    for (final raw in content.split(RegExp(r'[\n\r]+'))) {
      final line = raw.trim();
      if (line.isEmpty) continue;
      if (line.contains('|')) {
        (table ??= <List<String>>[]).add(line.split('|'));
      } else {
        flushTable();
        blocks.add(WsBlock.text(line));
      }
    }
    flushTable();
    return blocks;
  }
}
