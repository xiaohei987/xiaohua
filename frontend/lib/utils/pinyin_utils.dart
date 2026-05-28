import 'pinyin_data.dart';

/// 将中文文本转为拼音字符串（去声调，空格分隔每个字的拼音）
/// 非中文字符原样保留（数字、字母等）
String toPinyin(String text) {
  final buf = StringBuffer();
  for (var i = 0; i < text.length; i++) {
    final c = text[i];
    final py = charToPinyin[c];
    if (py != null) {
      if (buf.isNotEmpty) buf.write(' ');
      buf.write(py);
    }
  }
  return buf.toString();
}

/// 将中文文本转为拼音列表，每个字对应一个拼音字符串
List<String> toPinyinList(String text) {
  return text
      .split('')
      .map((c) => charToPinyin[c] ?? '')
      .where((py) => py.isNotEmpty)
      .toList();
}
