import 'dart:convert';
import 'package:flutter/services.dart';

/// 拼音输入引擎。
///
/// 加载内嵌的拼音-汉字映射字典，根据用户输入的拼音串
/// 返回候选字词列表（单字 + 词组，按频率排序）。
///
/// 用法：
/// ```dart
/// final engine = PinyinEngine();
/// await engine.load();
/// final candidates = engine.getCandidates('zh'); // ['中', '这', '着', ...]
/// ```
class PinyinEngine {
  bool _loaded = false;

  /// 拼音音节 → 汉字列表（按频率排序）
  final Map<String, List<String>> _charMap = {};

  /// 拼音组合 → 词组列表
  final Map<String, List<String>> _wordMap = {};

  /// 联想索引：首字 → 后续字列表（按共现频率排序）。
  /// 从词组数据中提取，例如 "春天" → 春→天, "春风" → 春→风。
  final Map<String, List<String>> _associationMap = {};

  /// 所有合法拼音音节集合（用于分词）
  final Set<String> _validSyllables = {};

  bool get isLoaded => _loaded;

  /// 从 assets 加载字典。
  Future<void> load() async {
    if (_loaded) return;

    final jsonStr = await rootBundle.loadString(
      'assets/pinyin_dict.json',
    );
    final data = json.decode(jsonStr) as Map<String, dynamic>;

    // 解析字符映射
    final chars = data['chars'] as Map<String, dynamic>;
    for (final entry in chars.entries) {
      _charMap[entry.key] =
          (entry.value as List).cast<String>();
      _validSyllables.add(entry.key);
    }

    // 解析词组映射
    final words = data['words'] as Map<String, dynamic>?;
    if (words != null) {
      for (final entry in words.entries) {
        _wordMap[entry.key] =
            (entry.value as List).cast<String>();
      }
    }

    // 构建联想索引：从词组数据提取「首字→后续字」映射
    _buildAssociationIndex();

    _loaded = true;
  }

  /// 从词组数据构建联想索引。
  ///
  /// 遍历所有词组，提取每个词组的首字到后续字的映射。
  /// 后续字按共现频率排序（出现次数多的排前面）。
  void _buildAssociationIndex() {
    // 临时计数：firstChar → {nextChar → count}
    final tempMap = <String, Map<String, int>>{};

    for (final words in _wordMap.values) {
      for (final word in words) {
        if (word.length < 2) continue;
        final firstChar = word[0];
        for (int i = 1; i < word.length; i++) {
          final nextChar = word[i];
          tempMap.putIfAbsent(firstChar, () => {});
          tempMap[firstChar]![nextChar] =
              (tempMap[firstChar]![nextChar] ?? 0) + 1;
        }
      }
    }

    // 按频率排序，保留有序列表
    for (final entry in tempMap.entries) {
      final sorted = entry.value.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      _associationMap[entry.key] = sorted.map((e) => e.key).toList();
    }
  }

  /// 根据上次输入的字获取联想候选。
  ///
  /// [lastChar] 上次插入的汉字。
  /// [singleCharOnly] 为 true 时只返回单字联想（默认 true）。
  /// 返回最多 6 个联想候选字，按频率排序。
  List<String> getAssociationCandidates(String lastChar,
      {bool singleCharOnly = true}) {
    if (!_loaded || lastChar.isEmpty) return [];

    final associated = _associationMap[lastChar];
    if (associated == null) return [];

    if (singleCharOnly) {
      // 单字模式：只取前 6 个单字
      return associated.take(6).toList();
    } else {
      // 词组模式：返回联想字（后续可扩展为词组联想）
      return associated.take(6).toList();
    }
  }

  /// 根据当前拼音输入获取候选字词列表。
  ///
  /// [input] 用户输入的拼音串（不含空格，如 "zhongg" 或 "nihao"）。
  /// [singleCharOnly] 为 true 时只返回单字候选，不返回词组（默认 false）。
  /// 当 singleCharOnly 为 true 时，只处理最后一个完整音节，多余前缀忽略。
  /// 返回候选列表：词组优先，然后单字（除非 singleCharOnly）。
  List<String> getCandidates(String input, {bool singleCharOnly = false}) {
    if (!_loaded || input.isEmpty) return [];

    final results = <String>[];
    final seen = <String>{};

    // 1. 尝试词组匹配（拆分为多个音节）— 仅在非单字模式下
    if (!singleCharOnly) {
      _addWordCandidates(input, results, seen);
    }

    // 2. 单字候选
    _addCharCandidates(input, results, seen, singleCharOnly: singleCharOnly);

    return results;
  }

  /// 添加词组候选。
  void _addWordCandidates(String input, List<String> results, Set<String> seen) {
    // 尝试将输入拆分为多个拼音音节
    final splits = _splitPinyin(input);
    for (final split in splits) {
      if (split.length < 2) continue; // 至少两个音节才算词组

      final key = split.join(' ');
      final words = _wordMap[key];
      if (words != null) {
        for (final w in words) {
          if (seen.add(w)) results.add(w);
        }
      }
    }

    // 部分音节匹配：最后一个音节不完整时，尝试前缀补全找词组
    _addPartialWordCandidates(input, results, seen);
  }

  /// 部分音节词组匹配：当最后一个音节输入不完整时，
  /// 尝试用前缀匹配补全音节，查找对应的词组。
  ///
  /// 例如输入 "zhongg" → 匹配 "zhong guo" → 返回 "中国"
  void _addPartialWordCandidates(
      String input, List<String> results, Set<String> seen) {
    // 尝试不同的拆分点：前半部分是完整音节，后半部分作为前缀
    for (int splitPoint = 1; splitPoint < input.length; splitPoint++) {
      final headPart = input.substring(0, splitPoint);
      final tailPrefix = input.substring(splitPoint);

      if (tailPrefix.isEmpty || tailPrefix.length > 5) continue;

      // 拆分前半部分
      final headSplits = _splitPinyin(headPart);
      for (final headSyllables in headSplits) {
        if (headSyllables.isEmpty) continue;

        // 找以后半部分为前缀的合法音节
        final matchingSyllables = <String>[];
        for (final syl in _validSyllables) {
          if (syl.startsWith(tailPrefix) && syl != tailPrefix) {
            matchingSyllables.add(syl);
          }
        }

        // 限制匹配音节数避免性能问题
        if (matchingSyllables.length > 10) {
          matchingSyllables.sort((a, b) => a.length.compareTo(b.length));
        }
        final limited = matchingSyllables.take(8);

        for (final completeSyl in limited) {
          final fullKey = [...headSyllables, completeSyl].join(' ');
          final words = _wordMap[fullKey];
          if (words != null) {
            for (final w in words) {
              if (seen.add(w)) {
                results.add(w);
                if (seen.length >= 30) return;
              }
            }
          }
        }

        if (seen.length >= 30) return;
      }

      if (seen.length >= 30) return;
    }
  }

  /// 添加单字候选。
  ///
  /// [singleCharOnly] 为 true 时，只匹配最后一个完整音节（最长尾部音节），
  /// 忽略多余的前缀音节。例如输入 "donglin" 只匹配 "lin"。
  void _addCharCandidates(String input, List<String> results, Set<String> seen,
      {bool singleCharOnly = false}) {
    if (singleCharOnly) {
      // 单字模式：只取最后一个完整音节（最长尾部音节）
      final syllable = _matchLongestTailSyllable(input);
      if (syllable != null) {
        final chars = _charMap[syllable];
        if (chars != null) {
          for (final ch in chars) {
            if (seen.add(ch)) results.add(ch);
          }
        }
      } else {
        // 没有找到完整音节，尝试前缀匹配最后一个字符
        _addPrefixMatchChars(input, results, seen);
      }
    } else {
      // 词组模式：
      // 1. 尾部音节的单字（用于快速选最后一个字）
      final tailSyllables = _matchTailSyllables(input);
      for (final syllable in tailSyllables) {
        final chars = _charMap[syllable];
        if (chars != null) {
          for (final ch in chars) {
            if (seen.add(ch)) results.add(ch);
          }
        }
      }
      // 2. 完整拆分中各音节的单字（支持逐字组词）
      //    例如输入 "nihao" 拆分出 ["ni","hao"]，
      //    即使 "你好" 不在词库，用户也能选 "你" → 再选 "好"
      final splits = _splitPinyin(input);
      final addedSyllables = <String>{};
      for (final split in splits.take(3)) {
        for (final syl in split) {
          if (addedSyllables.add(syl)) {
            final chars = _charMap[syl];
            if (chars != null) {
              for (final ch in chars.take(8)) {
                if (seen.add(ch)) results.add(ch);
              }
            }
          }
        }
      }
    }
  }

  /// 找到输入末尾最长的合法拼音音节。
  ///
  /// 例如 "donglin" → "lin"（而非 "n" 或 "in"）
  /// 例如 "nihao" → "hao"
  /// 例如 "zh" → "zh"
  /// 如果找不到完整音节则返回 null。
  String? _matchLongestTailSyllable(String input) {
    for (int start = 0; start < input.length; start++) {
      final tail = input.substring(start);
      if (_validSyllables.contains(tail)) {
        return tail;
      }
    }
    return null;
  }

  /// 前缀匹配：找到以输入末尾部分开头的所有音节，返回对应的单字。
  /// 用于 singleCharOnly 模式下无法匹配完整音节时的回退。
  void _addPrefixMatchChars(String input, List<String> results, Set<String> seen) {
    // 尝试从末尾取一小段作为前缀匹配
    final tail = input.length > 3 ? input.substring(input.length - 3) : input;
    for (final syl in _validSyllables) {
      if (syl.startsWith(tail)) {
        final chars = _charMap[syl];
        if (chars != null) {
          for (final ch in chars) {
            if (seen.add(ch)) results.add(ch);
          }
        }
      }
    }
  }

  /// 匹配输入末尾可能的拼音音节。
  ///
  /// 例如输入 "zhongg"，返回 ["zhong"]（前面的 "g" 是新输入开始）
  /// 例如输入 "zh"，返回 ["zh"]（不完整音节）
  List<String> _matchTailSyllables(String input) {
    final results = <String>[];

    // 从输入末尾向前匹配，找到最长的合法音节
    for (int start = input.length - 1; start >= 0; start--) {
      final tail = input.substring(start);
      if (_validSyllables.contains(tail)) {
        results.add(tail);
      }
      // 音节最长不超过 6 个字母
      if (input.length - start > 6) break;
    }

    // 如果没找到匹配，返回输入本身作为前缀匹配
    if (results.isEmpty) {
      // 前缀匹配
      for (final syl in _validSyllables) {
        if (syl.startsWith(input)) {
          results.add(syl);
        }
      }
    }

    return results;
  }

  /// 将拼音串拆分为多种可能的音节组合。
  ///
  /// 使用动态规划实现，返回所有合法拆分。
  /// 例如 "nihao" → [["ni", "hao"], ...]
  List<List<String>> _splitPinyin(String input) {
    if (input.isEmpty) return [];

    final results = <List<String>>[];
    _splitRecursive(input, 0, [], results);
    return results;
  }

  void _splitRecursive(
    String input,
    int pos,
    List<String> current,
    List<List<String>> results,
  ) {
    if (pos == input.length) {
      if (current.isNotEmpty) {
        results.add(List.from(current));
      }
      return;
    }

    // 限制结果数量避免性能问题（20 种拆分足够覆盖绝大多数情况）
    if (results.length >= 20) return;

    // 尝试从 pos 开始的所有可能音节长度（1-6）
    for (int len = 1; len <= 6 && pos + len <= input.length; len++) {
      final syllable = input.substring(pos, pos + len);
      if (_validSyllables.contains(syllable)) {
        current.add(syllable);
        _splitRecursive(input, pos + len, current, results);
        current.removeLast();
      }
    }
  }

  /// 获取当前拼音的显示文本（将输入拆分为带空格的音节）。
  ///
  /// 例如 "zhongguo" → "zhong guo"
  String getDisplayPinyin(String input) {
    if (input.isEmpty) return '';

    // 贪心拆分
    final result = <String>[];
    int pos = 0;
    while (pos < input.length) {
      String? matched;
      // 优先匹配最长音节
      for (int len = 6; len >= 1; len--) {
        if (pos + len > input.length) continue;
        final syl = input.substring(pos, pos + len);
        if (_validSyllables.contains(syl)) {
          matched = syl;
          break;
        }
      }
      if (matched != null) {
        result.add(matched);
        pos += matched.length;
      } else {
        // 无法匹配，原样添加
        result.add(input.substring(pos, pos + 1));
        pos++;
      }
    }

    return result.join(' ');
  }

  /// 单字模式下获取拼音显示文本 — 只显示最后一个完整音节。
  ///
  /// 例如 "donglin" → "lin"（忽略 "dong"）
  /// 例如 "nihao" → "hao"（忽略 "ni"）
  /// 例如 "zh" → "zh"（未完成音节，原样返回）
  String getLastSyllableForDisplay(String input) {
    if (input.isEmpty) return '';
    final syllable = _matchLongestTailSyllable(input);
    if (syllable != null) return syllable;
    // 没有完整音节，返回末尾几个字符（用于前缀匹配提示）
    return input.length > 3 ? input.substring(input.length - 3) : input;
  }

  /// 单字模式下获取 T9 数字序列的拼音显示文本 — 只显示最后一个音节。
  ///
  /// 例如 "3664546" → "lin"
  String getLastSyllableForDigitsDisplay(String digitSequence) {
    if (digitSequence.isEmpty) return '';
    _ensureDigitMap();

    final tailSyllables = _matchLongestTailDigits(digitSequence);
    if (tailSyllables.isNotEmpty) return tailSyllables.first;
    return digitSequence;
  }

  /// 字母→数字键映射（T9 用）。
  static const _letterToDigit = {
    'a': '2', 'b': '2', 'c': '2',
    'd': '3', 'e': '3', 'f': '3',
    'g': '4', 'h': '4', 'i': '4',
    'j': '5', 'k': '5', 'l': '5',
    'm': '6', 'n': '6', 'o': '6',
    'p': '7', 'q': '7', 'r': '7', 's': '7',
    't': '8', 'u': '8', 'v': '8',
    'w': '9', 'x': '9', 'y': '9', 'z': '9',
  };

  /// 数字键序列 → 可能的拼音音节列表（T9 用，懒加载）。
  Map<String, List<String>>? _digitToSyllablesMap;

  /// 确保数字→音节映射已构建。
  void _ensureDigitMap() {
    if (_digitToSyllablesMap != null) return;
    _digitToSyllablesMap = {};

    for (final syl in _validSyllables) {
      final digits = syl.split('').map((c) => _letterToDigit[c] ?? '').join();
      _digitToSyllablesMap!.putIfAbsent(digits, () => []).add(syl);
    }
  }

  /// 根据 T9 数字键序列获取候选字词。
  ///
  /// [digitSequence] 用户按下的数字键序列（如 "94664"）。
  /// [singleCharOnly] 为 true 时只返回单字候选，且只匹配最后一个完整音节（默认 false）。
  List<String> getCandidatesFromDigits(String digitSequence, {bool singleCharOnly = false}) {
    if (!_loaded || digitSequence.isEmpty) return [];
    _ensureDigitMap();

    final results = <String>[];
    final seen = <String>{};

    if (singleCharOnly) {
      // 单字模式：只取最后一个完整音节对应的单字
      final tailSyllables = _matchLongestTailDigits(digitSequence);
      for (final syl in tailSyllables) {
        final chars = _charMap[syl];
        if (chars != null) {
          for (final ch in chars) {
            if (seen.add(ch)) results.add(ch);
          }
        }
      }
    } else {
      // 词组模式：原有逻辑
      final splits = _splitDigitsToPinyin(digitSequence);
      for (final pinyinList in splits) {
        // 词组候选
        if (pinyinList.length >= 2) {
          final key = pinyinList.join(' ');
          final words = _wordMap[key];
          if (words != null) {
            for (final w in words) {
              if (seen.add(w)) results.add(w);
            }
          }
        }
        // 末尾音节的单字候选
        if (pinyinList.isNotEmpty) {
          final lastSyl = pinyinList.last;
          final chars = _charMap[lastSyl];
          if (chars != null) {
            for (final ch in chars) {
              if (seen.add(ch)) results.add(ch);
            }
          }
        }
      }
    }

    return results;
  }

  /// 找到数字序列末尾最长的、能映射到合法拼音音节的子序列。
  ///
  /// 例如 "3664546" (donglin) → 找到 "546" 对应的音节列表 ["lin"]
  /// 返回空列表表示没有匹配。
  List<String> _matchLongestTailDigits(String digitSequence) {
    for (int start = 0; start < digitSequence.length; start++) {
      final tail = digitSequence.substring(start);
      final syllables = _digitToSyllablesMap![tail];
      if (syllables != null) {
        return syllables;
      }
    }
    return [];
  }

  /// 将数字键序列拆分为可能的拼音组合（T9 用）。
  List<List<String>> _splitDigitsToPinyin(String digits) {
    final results = <List<String>>[];
    _splitDigitsRecursive(digits, 0, [], results);
    return results;
  }

  void _splitDigitsRecursive(
    String digits,
    int pos,
    List<String> current,
    List<List<String>> results,
  ) {
    if (pos == digits.length) {
      if (current.isNotEmpty) results.add(List.from(current));
      return;
    }
    if (results.length >= 20) return; // 限制结果数量

    for (int len = 1; len <= 6 && pos + len <= digits.length; len++) {
      final digitSub = digits.substring(pos, pos + len);
      final syllables = _digitToSyllablesMap![digitSub];
      if (syllables != null) {
        for (final syl in syllables) {
          current.add(syl);
          _splitDigitsRecursive(digits, pos + len, current, results);
          current.removeLast();
          if (results.length >= 20) return;
        }
      }
    }
  }

  /// 获取数字键序列的拼音显示文本（T9 用）。
  ///
  /// 例如 "94664" → "zhong"
  String getDisplayForDigits(String digitSequence) {
    if (digitSequence.isEmpty) return '';
    _ensureDigitMap();

    final splits = _splitDigitsToPinyin(digitSequence);
    if (splits.isEmpty) return digitSequence;
    return splits.first.join(' ');
  }

  /// 确认选词后，从输入中消耗对应的拼音。
  ///
  /// [input] 当前拼音输入串
  /// [selectedText] 选中的候选词
  /// 返回剩余的拼音输入
  String consumePinyin(String input, String selectedText) {
    final charCount = selectedText.length;

    // 贪心消耗音节
    int consumed = 0;
    int pos = 0;
    while (pos < input.length && consumed < charCount) {
      String? matched;
      for (int len = 6; len >= 1; len--) {
        if (pos + len > input.length) continue;
        final syl = input.substring(pos, pos + len);
        if (_validSyllables.contains(syl)) {
          matched = syl;
          break;
        }
      }
      if (matched != null) {
        consumed++;
        pos += matched.length;
      } else {
        pos++;
      }
    }

    return input.substring(pos);
  }
}
