/// 统一文本匹配工具：基于 LCS（最长公共子序列）的字符匹配，
/// 替代旧的"位置对齐"算法，避免因漏字/多字导致的级联错位惩罚。
///
/// 支持三种匹配模式：
/// 1. [lcsCompare]           — 直接字符 LCS 匹配（用于默写）
/// 2. [pinyinLcsCompare]     — 拼音 LCS 匹配，忽略声调（用于语音背诵）
/// 3. [lineByLineCompare]    — 多行文本逐行 LCS 匹配
/// 4. [continuousCompare]    — 无换行连续文本整体 LCS 后按句分段
library;

import 'pinyin_utils.dart';

/// 中英文标点和空白（与旧版 [DictationResult.normalize] 一致，保持兼容）
// 使用三引号字符串避免转义问题
final _punctuation = RegExp(r"""[，。、！？：；“”‘’（）《》,.\!?:;'"()<>[\]{}\s]""");

/// 单行（单句）匹配结果
class LineMatchResult {
  /// 用户输入的原文（已去标点）；可能为 null（缺失行）
  final String? userLine;

  /// 正确答案原文（去标点后）
  final String correctLine;

  /// 该行是否完全正确（accuracy >= 1.0）
  final bool isCorrect;

  /// 是否漏写（用户没有提供该行内容）
  final bool isMissing;

  /// 是否多余行（用户多输入的行）
  final bool isExtra;

  /// 该行匹配到的字符数
  final int charMatchCount;

  /// 该行正确答案的总字符数
  final int charTotalCount;

  /// 该行字符正确率
  final double charAccuracy;

  const LineMatchResult({
    this.userLine,
    required this.correctLine,
    this.isCorrect = false,
    this.isMissing = false,
    this.isExtra = false,
    this.charMatchCount = 0,
    this.charTotalCount = 0,
    this.charAccuracy = 0,
  });
}

/// 整体匹配结果（[lineByLineCompare] / [continuousCompare] 返回）
class TextMatchResult {
  final List<LineMatchResult> lineResults;

  /// 总匹配字符数
  final int charMatchCount;

  /// 总正确字符数（正确答案的长度）
  final int charTotalCount;

  /// 总字符正确率
  final double charAccuracy;

  /// 完全正确的行数
  final int correctLineCount;

  /// 总行数（正确答案的行数）
  final int totalLineCount;

  const TextMatchResult({
    required this.lineResults,
    required this.charMatchCount,
    required this.charTotalCount,
    required this.charAccuracy,
    required this.correctLineCount,
    required this.totalLineCount,
  });
}

class TextMatcher {
  /// 去除中英文标点和空白，并统一易混字符形式：
  /// - 全角 ASCII（６３７１、Ｎ、％、－ 等，U+FF01–FF5E）折为半角——
  ///   中文输入法数字键常输出全角数字，不折角会导致「填 6371 判错」
  /// - 破折号/减号变体（— ― － −）统一为 -
  /// - 度符号（°）删除、℃ 折为 C——手机键盘难以输入；
  ///   ︒（U+FE12，竖排句号）一并删除，避免 OCR 残迹干扰比较
  /// - 圈号序号（①–⑳，U+2460–U+2473）删除——序号是列表标记而非答案
  ///   内容，不删会导致「填"长城站"对"①长城站"」覆盖率不足被判错
  static String normalize(String s) {
    final sb = StringBuffer();
    for (final r in s.runes) {
      if (r >= 0xFF01 && r <= 0xFF5E) {
        sb.writeCharCode(r - 0xFEE0);
      } else if (r == 0x2014 || r == 0x2015 || r == 0x2212) {
        sb.writeCharCode(0x2D);
      } else if (r == 0x00B0 || r == 0xFE12) {
        // 度符号与竖排句号直接去掉
      } else if (r == 0x2103) {
        sb.writeCharCode(0x43);
      } else if (r >= 0x2460 && r <= 0x2473) {
        // 圈号序号 ①-⑳ 是列表标记，不参与匹配
      } else {
        sb.writeCharCode(r);
      }
    }
    return sb.toString().replaceAll(_punctuation, '').trim();
  }

  /// 去声调：去除拼音字符串中的数字声调标记
  /// 例如 "wang2" → "wang", "yi1" → "yi"
  static String _stripTone(String pinyin) {
    return pinyin.replaceAll(RegExp(r'[0-9]'), '');
  }

  /// 将文本转换为拼音列表（去声调），保持原有拼音匹配行为。
  static List<String> _toPinyinList(String text) {
    return toPinyinList(text).map(_stripTone).toList();
  }

  /// 连续背诵匹配专用：字典中没有的字符保留原字符，避免按句拆分时丢字。
  static List<String> _toPinyinListPreservingUnknown(String text) {
    final result = <String>[];
    var unknownIndex = 0;
    for (final char in normalize(text).split('')) {
      final pinyin = toPinyinList(char);
      result.add(_stripTone(
          pinyin.isEmpty ? '\u0000${unknownIndex++}' : pinyin.first));
    }
    return result;
  }

  /// 计算 LCS 长度（标准 DP），同时回溯出匹配对 (userIdx, correctIdx)
  /// 时间 O(m×n)，空间 O(min(m,n))（DP 表只保留两行；回溯时需重建）
  static List<(int, int)> _lcsPairs(
      List<String> userChars, List<String> correctChars) {
    final m = userChars.length;
    final n = correctChars.length;
    if (m == 0 || n == 0) return const [];

    // 完整 DP 表用于回溯
    // 对中文场景每句字数不会很大（<200），直接用二维列表
    final dp = List.generate(m + 1, (_) => List<int>.filled(n + 1, 0),
        growable: false);
    for (var i = 1; i <= m; i++) {
      for (var j = 1; j <= n; j++) {
        if (userChars[i - 1] == correctChars[j - 1]) {
          dp[i][j] = dp[i - 1][j - 1] + 1;
        } else {
          dp[i][j] = dp[i - 1][j] > dp[i][j - 1] ? dp[i - 1][j] : dp[i][j - 1];
        }
      }
    }

    // 回溯
    final pairs = <(int, int)>[];
    var i = m;
    var j = n;
    while (i > 0 && j > 0) {
      if (userChars[i - 1] == correctChars[j - 1]) {
        pairs.add((i - 1, j - 1));
        i--;
        j--;
      } else if (dp[i - 1][j] >= dp[i][j - 1]) {
        i--;
      } else {
        j--;
      }
    }
    // 反转得到从前往后的匹配对
    return pairs.reversed.toList();
  }

  /// 逐字匹配索引（用于错字高亮展示）。
  ///
  /// 对 [normalize] 后的用户文本与正确答案做 LCS，返回正确答案侧被
  /// 匹配到的字符索引集合；展示层据此给「对的字」着绿色、其余着红色，
  /// 与评分口径（同为 LCS）保持一致，避免位置对齐导致的级联标红。
  static Set<int> matchedCorrectCharIndices(String userText, String correctText) {
    final pairs = _lcsPairs(
      normalize(userText).split(''),
      normalize(correctText).split(''),
    );
    return pairs.map((p) => p.$2).toSet();
  }

  /// 基于 LCS 的精确字符匹配
  ///
  /// 返回 (matchedChars, totalCorrectChars, accuracy)。
  /// 示例：lcsCompare('床前明光', '床前明月光') = (4, 5, 0.8)
  static (int, int, double) lcsCompare(String userText, String correctText) {
    final userChars = normalize(userText).split('');
    final correctChars = normalize(correctText).split('');
    if (correctChars.isEmpty) return (0, 0, 0.0);
    if (userChars.isEmpty) return (0, correctChars.length, 0.0);

    final dp = List.generate(userChars.length + 1,
        (_) => List<int>.filled(correctChars.length + 1, 0),
        growable: false);
    for (var i = 1; i <= userChars.length; i++) {
      for (var j = 1; j <= correctChars.length; j++) {
        if (userChars[i - 1] == correctChars[j - 1]) {
          dp[i][j] = dp[i - 1][j - 1] + 1;
        } else {
          dp[i][j] = dp[i - 1][j] > dp[i][j - 1] ? dp[i - 1][j] : dp[i][j - 1];
        }
      }
    }
    final matched = dp[userChars.length][correctChars.length];
    final total = correctChars.length;
    return (matched, total, matched / total);
  }

  /// 拼音 LCS 匹配（忽略声调差异）
  ///
  /// 先把两段文本转为去声调的拼音序列，再做 LCS 比较。
  /// 用于容忍语音识别中的同音字、声调识别错误。
  static (int, int, double) pinyinLcsCompare(
      String userText, String correctText) {
    final userPy = _toPinyinList(normalize(userText));
    final correctPy = _toPinyinList(normalize(correctText));
    if (correctPy.isEmpty) return (0, 0, 0.0);
    if (userPy.isEmpty) return (0, correctPy.length, 0.0);

    final dp = List.generate(
        userPy.length + 1, (_) => List<int>.filled(correctPy.length + 1, 0),
        growable: false);
    for (var i = 1; i <= userPy.length; i++) {
      for (var j = 1; j <= correctPy.length; j++) {
        if (userPy[i - 1] == correctPy[j - 1]) {
          dp[i][j] = dp[i - 1][j - 1] + 1;
        } else {
          dp[i][j] = dp[i - 1][j] > dp[i][j - 1] ? dp[i - 1][j] : dp[i][j - 1];
        }
      }
    }
    final matched = dp[userPy.length][correctPy.length];
    final total = correctPy.length;
    return (matched, total, matched / total);
  }

  /// 多行文本逐行 LCS 匹配
  ///
  /// 当用户输入按换行拆分后有多行时使用。每行独立做 LCS 匹配。
  /// 边界处理：
  /// - 用户行数 > 正确行数 → 多余行标记 [LineMatchResult.isExtra]
  /// - 用户行数 < 正确行数 → 缺失行标记 [LineMatchResult.isMissing]
  static TextMatchResult lineByLineCompare(
    List<String> userLines,
    List<String> correctLines, {
    bool usePinyin = false,
  }) {
    final results = <LineMatchResult>[];
    var correctCount = 0;
    var totalMatched = 0;
    var totalChars = 0;

    // 预计算正确行字符（拼音）总数
    for (final line in correctLines) {
      totalChars += usePinyin
          ? _toPinyinList(normalize(line)).length
          : normalize(line).length;
    }

    final maxLen = userLines.length > correctLines.length
        ? userLines.length
        : correctLines.length;

    for (var i = 0; i < maxLen; i++) {
      if (i < correctLines.length && i < userLines.length) {
        final (m, t, acc) = usePinyin
            ? pinyinLcsCompare(userLines[i], correctLines[i])
            : lcsCompare(userLines[i], correctLines[i]);
        totalMatched += m;
        final ok = acc >= 1.0;
        if (ok) correctCount++;
        results.add(LineMatchResult(
          userLine: userLines[i],
          correctLine: correctLines[i],
          isCorrect: ok,
          charMatchCount: m,
          charTotalCount: t,
          charAccuracy: acc,
        ));
      } else if (i >= correctLines.length) {
        // 用户多输入的行
        results.add(LineMatchResult(
          userLine: userLines[i],
          correctLine: '',
          isCorrect: false,
          isExtra: true,
        ));
      } else {
        // 用户漏写的行
        results.add(LineMatchResult(
          correctLine: correctLines[i],
          isCorrect: false,
          isMissing: true,
        ));
      }
    }

    final charAcc = totalChars > 0 ? totalMatched / totalChars : 0.0;
    return TextMatchResult(
      lineResults: results,
      charMatchCount: totalMatched,
      charTotalCount: totalChars,
      charAccuracy: charAcc,
      correctLineCount: correctCount,
      totalLineCount: correctLines.length,
    );
  }

  /// 连续文本（无换行）整体 LCS 后按原文每句长度分段展示
  ///
  /// 算法：
  /// 1. 把所有正确行拼接后与用户输入做 LCS，得到总匹配数和正确率
  /// 2. 用 LCS 匹配对 (userIdx, correctIdx) 把用户输入按句切分：
  ///    - 对每个正确句 [start, end)，找出落在该区间的匹配对
  ///    - 第一个匹配对的 userIdx 之前的内容 + 最后一个匹配对的 userIdx 之后的内容
  ///    构成该句对应的用户段落
  /// 3. 每句单独计算 LCS 匹配数（直接用匹配对数）
  static TextMatchResult continuousCompare(
    String userText,
    List<String> correctLines, {
    bool usePinyin = false,
  }) {
    // 准备字符序列
    final List<String> userSeq;
    // 拼音匹配序列与原始汉字一一对应。评分使用拼音，展示仍使用用户原文，
    // 避免错误核对卡片把语音识别结果显示成拼音。
    final List<String> userDisplaySeq;
    final List<String> correctFullSeq;
    final List<int> lineLens; // 每行（去标点/转拼音后）的长度

    if (usePinyin) {
      userSeq = _toPinyinListPreservingUnknown(userText);
      userDisplaySeq = normalize(userText).split('');
      final all = <String>[];
      lineLens = <int>[];
      for (final line in correctLines) {
        final py = _toPinyinList(normalize(line));
        all.addAll(py);
        lineLens.add(py.length);
      }
      correctFullSeq = all;
    } else {
      userSeq = normalize(userText).split('');
      userDisplaySeq = userSeq;
      final all = <String>[];
      lineLens = <int>[];
      for (final line in correctLines) {
        final chs = normalize(line).split('');
        all.addAll(chs);
        lineLens.add(chs.length);
      }
      correctFullSeq = all;
    }

    // 计算 LCS 配对
    final pairs = _lcsPairs(userSeq, correctFullSeq);
    final totalMatched = pairs.length;
    final totalChars = correctFullSeq.length;
    final charAcc = totalChars > 0 ? totalMatched / totalChars : 0.0;

    // 按行分段
    final results = <LineMatchResult>[];
    var correctOffset = 0;
    var pairIdx = 0;
    var prevUserEnd = 0; // 上一个匹配对之后的 user 位置
    var displayPrevUserEnd = 0;
    var correctLinesMatched = 0;

    for (var lineI = 0; lineI < correctLines.length; lineI++) {
      final lineLen = lineLens[lineI];
      final lineCorrectStart = correctOffset;
      final lineCorrectEnd = correctOffset + lineLen;

      // 跳过在 lineCorrectStart 之前的匹配对（不应有，但防御性）
      while (pairIdx < pairs.length && pairs[pairIdx].$2 < lineCorrectStart) {
        pairIdx++;
      }

      // 收集本行范围内的匹配对
      final linePairStart = pairIdx;
      while (pairIdx < pairs.length && pairs[pairIdx].$2 < lineCorrectEnd) {
        pairIdx++;
      }
      final linePairEnd = pairIdx;
      final lineMatchedCount = linePairEnd - linePairStart;

      // 用户段落：从 prevUserEnd 到本行最后一个匹配对之后
      // 但为了不把下一行的字符归到本行，应该截到本行最后一个匹配对的 userIdx+1
      // 之后的下一个匹配对（下一行的第一个）之前的 user 位置
      final int userEnd;
      if (linePairEnd < pairs.length) {
        userEnd = pairs[linePairEnd].$1;
      } else {
        userEnd = userSeq.length;
      }
      final userSegmentChars = userDisplaySeq.sublist(displayPrevUserEnd,
          userEnd > displayPrevUserEnd ? userEnd : displayPrevUserEnd);
      // 展示用户原始文字；评分仍使用 userSeq 的拼音序列。
      final userSegment = userSegmentChars.join();

      // 是否漏写：本行无任何匹配，且整段用户输入也用完了
      final isMissing = lineMatchedCount == 0 && prevUserEnd >= userSeq.length;

      final lineAcc = lineLen > 0 ? lineMatchedCount / lineLen : 0.0;
      final ok = lineAcc >= 1.0 && lineMatchedCount == lineLen && lineLen > 0;
      if (ok) correctLinesMatched++;

      // 展示段落按下一句的首个匹配位置推进，避免未收录拼音的汉字被归到下一句。
      displayPrevUserEnd = userEnd;

      // 匹配游标仍按最后一个匹配对推进，保留多余内容的检测和原有结果结构。
      if (linePairEnd > linePairStart) {
        prevUserEnd = pairs[linePairEnd - 1].$1 + 1;
      }

      // 用户原始行（取自原始 userText，保留可读性）：这里用 userSegment 即可
      results.add(LineMatchResult(
        userLine: userSegment.isEmpty ? null : userSegment,
        correctLine: correctLines[lineI],
        isCorrect: ok,
        isMissing: isMissing,
        charMatchCount: lineMatchedCount,
        charTotalCount: lineLen,
        charAccuracy: lineAcc,
      ));

      correctOffset = lineCorrectEnd;
    }

    // 用户多余输入（最后一个匹配对之后的用户内容）
    // 仅当 prevUserEnd < userSeq.length 时存在；忽略不计入匹配
    // （旧实现也会作为 extra 行展示）
    if (prevUserEnd < userSeq.length) {
      final extraChars = userDisplaySeq.sublist(prevUserEnd);
      results.add(LineMatchResult(
        userLine: extraChars.join(),
        correctLine: '',
        isCorrect: false,
        isExtra: true,
      ));
    }

    return TextMatchResult(
      lineResults: results,
      charMatchCount: totalMatched,
      charTotalCount: totalChars,
      charAccuracy: charAcc,
      correctLineCount: correctLinesMatched,
      totalLineCount: correctLines.length,
    );
  }
}
