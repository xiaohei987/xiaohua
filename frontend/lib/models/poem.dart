import '../utils/text_matcher.dart';

class Poem {
  final String id;
  final String title;
  final String author;
  final String dynasty;
  final String semester;
  final List<String> lines;
  final List<String> keywords;

  const Poem({
    required this.id,
    required this.title,
    required this.author,
    required this.dynasty,
    required this.semester,
    required this.lines,
    this.keywords = const [],
  });

  String get fullText => lines.join('\n');
  int get lineCount => lines.length;
}

class LineResult {
  final String? userLine;
  final String correctLine;
  final bool isCorrect;
  final bool isMissing;
  final bool isExtra;
  final int charMatchCount;
  final int charTotalCount;
  final double charAccuracy;

  const LineResult({
    this.userLine,
    required this.correctLine,
    required this.isCorrect,
    this.isMissing = false,
    this.isExtra = false,
    this.charMatchCount = 0,
    this.charTotalCount = 0,
    this.charAccuracy = 0,
  });
}

class DictationResult {
  final String poemId;
  final List<LineResult> lineResults;
  final int correctCount;
  final int totalCount;
  final int charMatchCount;
  final int charTotalCount;
  final double charAccuracy;

  const DictationResult({
    required this.poemId,
    required this.lineResults,
    required this.correctCount,
    required this.totalCount,
    this.charMatchCount = 0,
    this.charTotalCount = 0,
    this.charAccuracy = 0,
  });

  double get accuracy => charTotalCount > 0 ? charMatchCount / charTotalCount : 0;

  int get starCount {
    if (accuracy >= 1.0) return 3;
    if (accuracy >= 0.6) return 2;
    if (accuracy >= 0.3) return 1;
    return 0;
  }

  /// 去标点归一化，与评分侧保持同一实现（含全角折半等规则）。
  static String normalize(String s) {
    return TextMatcher.normalize(s);
  }

  /// 背诵/默写评分：根据用户输入是否含换行自动选择逐句或连续模式
  /// （LCS 算法，避免位置对齐导致的级联错位惩罚）。
  static DictationResult reciteComputeLCS(Poem poem, String recognizedText) {
    final rawLines = recognizedText
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    final TextMatchResult tm;
    if (rawLines.length > 1) {
      tm = TextMatcher.lineByLineCompare(rawLines, poem.lines, usePinyin: false);
    } else {
      tm = TextMatcher.continuousCompare(recognizedText, poem.lines, usePinyin: false);
    }
    return _fromTextMatch(poem.id, tm);
  }

  /// 拼音背诵评分：忽略声调差异，容忍语音识别同音字错误
  /// （LCS 拼音匹配）。
  static DictationResult reciteComputeByPinyinLCS(Poem poem, String recognizedText) {
    final rawLines = recognizedText
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    final TextMatchResult tm;
    if (rawLines.length > 1) {
      tm = TextMatcher.lineByLineCompare(rawLines, poem.lines, usePinyin: true);
    } else {
      tm = TextMatcher.continuousCompare(recognizedText, poem.lines, usePinyin: true);
    }
    return _fromTextMatch(poem.id, tm);
  }

  /// 将 TextMatcher 的统一结果转换为 DictationResult（保持 LineResult 兼容）
  static DictationResult _fromTextMatch(String poemId, TextMatchResult tm) {
    final lineResults = tm.lineResults
        .map((m) => LineResult(
              userLine: m.userLine,
              correctLine: m.correctLine,
              isCorrect: m.isCorrect,
              isMissing: m.isMissing,
              isExtra: m.isExtra,
              charMatchCount: m.charMatchCount,
              charTotalCount: m.charTotalCount,
              charAccuracy: m.charAccuracy,
            ))
        .toList();
    return DictationResult(
      poemId: poemId,
      lineResults: lineResults,
      correctCount: tm.correctLineCount,
      totalCount: tm.totalLineCount,
      charMatchCount: tm.charMatchCount,
      charTotalCount: tm.charTotalCount,
      charAccuracy: tm.charAccuracy,
    );
  }
}
