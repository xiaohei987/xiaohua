import '../utils/pinyin_utils.dart';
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

  static final _punctuation = RegExp(r'[，。、！？：；""''（）《》\s,.!?:;\'"()<>\[\]{}]');

  static String normalize(String s) {
    return s.replaceAll(_punctuation, '').trim();
  }

  /// 计算两段文本的逐字正确率（去除标点后逐字位置对齐比较）
  /// 返回 (matchedChars, totalCorrectChars, accuracy)
  static (int, int, double) charCompare(String userText, String correctText) {
    final userChars = normalize(userText).split('');
    final correctChars = normalize(correctText).split('');
    final maxLen = userChars.length > correctChars.length
        ? userChars.length
        : correctChars.length;

    int matched = 0;
    for (var i = 0; i < maxLen; i++) {
      if (i < correctChars.length && i < userChars.length) {
        if (userChars[i] == correctChars[i]) matched++;
      }
    }
    final total = correctChars.length;
    return (matched, total, total > 0 ? matched / total : 0);
  }

  /// 背诵/默写评分：逐句逐字位置对齐比较
  ///
  /// 如果用户输入包含换行，按换行拆开后逐句匹配；
  /// 否则（语音识别连续文本）按原文每句字数逐段截取后匹配。
  @Deprecated('使用 reciteComputeLCS 替代，避免位置对齐导致的级联错位惩罚')
  static DictationResult reciteCompute(Poem poem, String recognizedText) {
    final rawLines = recognizedText
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    // 有换行 → 逐句匹配
    if (rawLines.length > 1) {
      return _lineByLineCompute(poem, rawLines);
    }

    // 连续文本 → 按原文每句长度逐段截取匹配
    return _continuousCompute(poem, recognizedText);
  }

  /// 逐句匹配（文本输入带换行）
  static DictationResult _lineByLineCompute(Poem poem, List<String> userLines) {
    final correctLines = poem.lines;
    final maxLen = userLines.length > correctLines.length
        ? userLines.length
        : correctLines.length;

    final results = <LineResult>[];
    var correctCount = 0;
    var totalMatched = 0;
    var totalChars = 0;

    for (final line in correctLines) {
      totalChars += normalize(line).length;
    }

    for (var i = 0; i < maxLen; i++) {
      if (i < correctLines.length && i < userLines.length) {
        final (m, t, acc) = charCompare(userLines[i], correctLines[i]);
        totalMatched += m;
        final ok = acc >= 1.0;
        if (ok) correctCount++;
        results.add(LineResult(
          userLine: userLines[i],
          correctLine: correctLines[i],
          isCorrect: ok,
          charMatchCount: m,
          charTotalCount: t,
          charAccuracy: acc,
        ));
      } else if (i >= correctLines.length) {
        results.add(LineResult(
          userLine: userLines[i],
          correctLine: '',
          isCorrect: false,
          isExtra: true,
        ));
      } else {
        results.add(LineResult(
          correctLine: correctLines[i],
          isCorrect: false,
          isMissing: true,
        ));
      }
    }

    final charAcc = totalChars > 0 ? totalMatched / totalChars : 0.0;
    return DictationResult(
      poemId: poem.id,
      lineResults: results,
      correctCount: correctCount,
      totalCount: correctLines.length,
      charMatchCount: totalMatched,
      charTotalCount: totalChars,
      charAccuracy: charAcc,
    );
  }

  /// 连续文本匹配（语音识别无换行）
  static DictationResult _continuousCompute(Poem poem, String recognizedText) {
    final userClean = normalize(recognizedText);
    final userChars = userClean.split('');
    final poemClean = normalize(poem.fullText);
    final poemChars = poemClean.split('');

    // 逐字位置对比（以原文长度为准）
    int matched = 0;
    final maxLen = userChars.length > poemChars.length
        ? userChars.length
        : poemChars.length;
    for (var i = 0; i < maxLen; i++) {
      if (i < poemChars.length && i < userChars.length) {
        if (userChars[i] == poemChars[i]) matched++;
      }
    }
    final total = poemChars.length;
    final charAcc = total > 0 ? matched / total : 0.0;

    // 逐句结果：按原文每句的字数从用户输入中截取对应段落
    final lineResults = <LineResult>[];
    int userPos = 0;
    var correctLines = 0;

    for (final line in poem.lines) {
      final lineClean = normalize(line);
      final lineLen = lineClean.length;
      final endPos = userPos + lineLen;

      final userSegment = userPos < userChars.length
          ? userChars.sublist(userPos, endPos > userChars.length ? userChars.length : endPos).join()
          : '';

      final (lineMatched, lineTotal, lineAcc) = charCompare(userSegment, line);

      final ok = lineAcc >= 1.0;
      if (ok) correctLines++;

      lineResults.add(LineResult(
        userLine: userSegment.isEmpty ? null : userSegment,
        correctLine: line,
        isCorrect: ok,
        isMissing: userPos >= userChars.length,
        charMatchCount: lineMatched,
        charTotalCount: lineTotal,
        charAccuracy: lineAcc,
      ));

      userPos = endPos;
    }

    // 用户多说的内容
    if (userPos < userChars.length) {
      lineResults.add(LineResult(
        userLine: userChars.sublist(userPos).join(),
        correctLine: '',
        isCorrect: false,
        isExtra: true,
      ));
    }

    return DictationResult(
      poemId: poem.id,
      lineResults: lineResults,
      correctCount: correctLines,
      totalCount: poem.lineCount,
      charMatchCount: matched,
      charTotalCount: total,
      charAccuracy: charAcc,
    );
  }

  /// 拼音匹配版背诵评分：先转拼音再逐字位置比对，容忍语音识别同音字错误
  @Deprecated('使用 reciteComputeByPinyinLCS 替代，避免位置对齐导致的级联错位惩罚')
  static DictationResult reciteComputeByPinyin(Poem poem, String recognizedText) {
    final rawLines = recognizedText
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    if (rawLines.length > 1) {
      return _lineByLineComputePinyin(poem, rawLines);
    }
    return _continuousComputePinyin(poem, recognizedText);
  }

  /// 新版（LCS 算法）背诵/默写评分：根据用户输入是否含换行自动选择逐句或连续模式
  ///
  /// 替代旧版 [reciteCompute]，使用 TextMatcher 的 LCS 算法避免错位惩罚。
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

  /// 新版（LCS 算法）拼音背诵评分：忽略声调差异，容忍语音识别同音字错误
  ///
  /// 替代旧版 [reciteComputeByPinyin]，使用 TextMatcher 的 LCS 拼音匹配。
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

  /// 拼音逐句匹配（文本输入带换行）
  static DictationResult _lineByLineComputePinyin(Poem poem, List<String> userLines) {
    final correctLines = poem.lines;
    final maxLen = userLines.length > correctLines.length
        ? userLines.length
        : correctLines.length;

    final results = <LineResult>[];
    var correctCount = 0;
    var totalMatched = 0;
    var totalSyllables = 0;

    for (final line in correctLines) {
      totalSyllables += toPinyinList(DictationResult.normalize(line)).length;
    }

    for (var i = 0; i < maxLen; i++) {
      if (i < correctLines.length && i < userLines.length) {
        final userPinyin = toPinyinList(DictationResult.normalize(userLines[i]));
        final correctPinyin = toPinyinList(DictationResult.normalize(correctLines[i]));
        final maxSyl = userPinyin.length > correctPinyin.length
            ? userPinyin.length
            : correctPinyin.length;
        var m = 0;
        for (var j = 0; j < maxSyl; j++) {
          if (j < correctPinyin.length && j < userPinyin.length) {
            if (userPinyin[j] == correctPinyin[j]) m++;
          }
        }
        totalMatched += m;
        final total = correctPinyin.length;
        final acc = total > 0 ? m / total : 0.0;
        final ok = acc >= 1.0;
        if (ok) correctCount++;
        results.add(LineResult(
          userLine: userLines[i],
          correctLine: correctLines[i],
          isCorrect: ok,
          charMatchCount: m,
          charTotalCount: total,
          charAccuracy: acc,
        ));
      } else if (i >= correctLines.length) {
        results.add(LineResult(
          userLine: userLines[i],
          correctLine: '',
          isCorrect: false,
          isExtra: true,
        ));
      } else {
        results.add(LineResult(
          correctLine: correctLines[i],
          isCorrect: false,
          isMissing: true,
        ));
      }
    }

    final charAcc = totalSyllables > 0 ? totalMatched / totalSyllables : 0.0;
    return DictationResult(
      poemId: poem.id,
      lineResults: results,
      correctCount: correctCount,
      totalCount: correctLines.length,
      charMatchCount: totalMatched,
      charTotalCount: totalSyllables,
      charAccuracy: charAcc,
    );
  }

  /// 拼音连续文本匹配（语音识别无换行）
  static DictationResult _continuousComputePinyin(Poem poem, String recognizedText) {
    final userPinyin = toPinyinList(normalize(recognizedText));
    final poemPinyin = toPinyinList(normalize(poem.fullText));

    // 逐字拼音位置对比
    int matched = 0;
    final maxLen = userPinyin.length > poemPinyin.length
        ? userPinyin.length
        : poemPinyin.length;
    for (var i = 0; i < maxLen; i++) {
      if (i < poemPinyin.length && i < userPinyin.length) {
        if (userPinyin[i] == poemPinyin[i]) matched++;
      }
    }
    final total = poemPinyin.length;
    final charAcc = total > 0 ? matched / total : 0.0;

    // 逐句结果
    final lineResults = <LineResult>[];
    int userPos = 0;
    int poemPos = 0;
    var correctLines = 0;

    for (final line in poem.lines) {
      final lineSyllables = toPinyinList(normalize(line));
      final lineLen = lineSyllables.length;
      final endPos = userPos + lineLen;

      final userSegSyl = userPos < userPinyin.length
          ? userPinyin.sublist(userPos, endPos > userPinyin.length ? userPinyin.length : endPos)
          : <String>[];
      final correctSegSyl = poemPinyin.sublist(poemPos, poemPos + lineLen > poemPinyin.length ? poemPinyin.length : poemPos + lineLen);

      final maxSyl = userSegSyl.length > correctSegSyl.length
          ? userSegSyl.length
          : correctSegSyl.length;
      var m = 0;
      for (var j = 0; j < maxSyl; j++) {
        if (j < correctSegSyl.length && j < userSegSyl.length) {
          if (userSegSyl[j] == correctSegSyl[j]) m++;
        }
      }
      final totalSyl = correctSegSyl.length;
      final acc = totalSyl > 0 ? m / totalSyl : 0.0;
      final ok = acc >= 1.0;
      if (ok) correctLines++;

      // 用户输入原文片段（拼音位置 = 字符位置，一字一音）
      final userClean = normalize(recognizedText);
      final userChars = userClean.split('');
      final userSegment = userPos < userChars.length
          ? userChars.sublist(userPos, endPos > userChars.length ? userChars.length : endPos).join()
          : '';

      lineResults.add(LineResult(
        userLine: userSegment.isEmpty ? null : userSegment,
        correctLine: line,
        isCorrect: ok,
        isMissing: userPos >= userPinyin.length,
        charMatchCount: m,
        charTotalCount: totalSyl,
        charAccuracy: acc,
      ));

      userPos = endPos;
      poemPos += lineLen;
    }

    if (userPos < userPinyin.length) {
      lineResults.add(LineResult(
        userLine: userPinyin.sublist(userPos).join(' '),
        correctLine: '',
        isCorrect: false,
        isExtra: true,
      ));
    }

    return DictationResult(
      poemId: poem.id,
      lineResults: lineResults,
      correctCount: correctLines,
      totalCount: poem.lineCount,
      charMatchCount: matched,
      charTotalCount: total,
      charAccuracy: charAcc,
    );
  }

}
