import 'package:flutter/material.dart';
import 'math_formula_renderer.dart';

/// 混合文本渲染组件，自动识别文本中的 LaTeX 公式块并转换为可读的纯文本显示。
///
/// 支持两种公式分隔符：
/// - \( ... \)  （后端 AI 生成数学题使用的格式）
/// - $...$       （标准 LaTeX 行内公式）
///
/// 此外，自动识别行内分数格式（如 (x+1)/2）并转换为分数渲染。
///
/// 普通文本部分直接显示，公式部分经过 MathFormulaRenderer.renderLatex()
/// 转换后显示（等宽字体，略有缩进，便于区分）。
class MixedMathText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextAlign textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  const MixedMathText({
    super.key,
    required this.text,
    this.style,
    this.textAlign = TextAlign.start,
    this.maxLines,
    this.overflow,
  });

  /// 数学文本字体兜底链：主字体缺字形时按序回退，
  /// 避免 ∠、△、⊥、≌、≥、① 等符号在等宽/默认字体下显示成口口口
  static const List<String> mathFontFallback = [
    'PingFang SC',
    'Microsoft YaHei',
    'Heiti SC',
    'sans-serif',
  ];

  /// 保证样式带上字体兜底（调用方传入的样式常常没有）
  static TextStyle withMathFallback(TextStyle style) {
    if (style.fontFamilyFallback != null && style.fontFamilyFallback!.isNotEmpty) {
      return style;
    }
    return style.copyWith(fontFamilyFallback: mathFontFallback);
  }

  /// 匹配 \( ... \) 或 $...$ 格式的 LaTeX 公式
  static final _latexPattern = RegExp(
    r'\\\((.*?)\\\)|\$(.*?)\$',
    dotAll: true,
  );

  /// 将行内分数 (expr)/bare、(num)/(num)、(num/num) 转换为 LaTeX \frac 格式，
  /// 用 \( \) 包裹以便后续 Widget 渲染。仅当文本不含已有 LaTeX 标记时才转换。
  static String convertInlineFractions(String text) {
    if (_latexPattern.hasMatch(text)) return text;
    if (text.contains(r'\frac') || text.contains(r'\dfrac')) return text;

    var result = text;

    // 1) (number/number) — 如 (-3/4)、(-1/2)
    result = result.replaceAllMapped(
      RegExp(r'\((-?\d+(?:\.\d+)?)\s*/\s*(-?\d+(?:\.\d+)?)\)'),
      (m) => '\\(\\frac{${m.group(1)!}}{${m.group(2)!}}\\)',
    );

    // 2) (expr1)/(expr2) — 如 (3x+1)/(2x-1)，两边都有括号
    result = result.replaceAllMapped(
      RegExp(r'\(([^()]+?)\)\s*/\s*\(([^()]+?)\)'),
      (m) => '\\(\\frac{${m.group(1)!}}{${m.group(2)!}}\\)',
    );

    // 3) (expr)/bare — 如 (2x-1)/3、(x+1)/4
    result = result.replaceAllMapped(
      RegExp(r'\(([^()]+?)\)\s*/\s*([a-zA-Z0-9]+(?:[\^][a-zA-Z0-9]+)?)'),
      (m) => '\\(\\frac{${m.group(1)!}}{${m.group(2)!}}\\)',
    );

    // 4) 纯数字分数（不在括号内的） — 如 1/2、-1/3
    result = result.replaceAllMapped(
      RegExp(r'(?<![a-zA-Z0-9\^\\])(-?\d+(?:\.\d+)?)\s*/\s*(-?\d+(?:\.\d+)?)(?![a-zA-Z0-9\^])'),
      (m) => '\\(\\frac{${m.group(1)!}}{${m.group(2)!}}\\)',
    );

    return result;
  }

  @override
  Widget build(BuildContext context) {
    final defaultStyle = DefaultTextStyle.of(context).style;
    final effectiveStyle = withMathFallback(style ?? defaultStyle);

    // 预处理行内分数
    final processedText = convertInlineFractions(text);

    // 如果没有 LaTeX 分隔符（且预处理后也没有），直接显示纯文本
    if (!_latexPattern.hasMatch(processedText)) {
      return Text(
        MathFormulaRenderer.renderLatex(processedText),
        style: effectiveStyle,
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: overflow,
      );
    }

    final spans = <InlineSpan>[];
    var lastEnd = 0;

    for (final match in _latexPattern.allMatches(processedText)) {
      // 匹配前的普通文本
      if (match.start > lastEnd) {
        final plainText = processedText.substring(lastEnd, match.start);
        spans.add(TextSpan(
          text: MathFormulaRenderer.renderLatex(plainText),
          style: effectiveStyle,
        ));
      }

      // 提取 LaTeX 内容（去掉分隔符）
      final latex = match.group(1) ?? match.group(2) ?? '';
      if (latex.isNotEmpty) {
        // 包含 \frac / \dfrac 时，使用真正的分数线渲染
        if (latex.contains(r'\frac') || latex.contains(r'\dfrac')) {
          final widgets = MathFormulaRenderer.buildLatexWidgets(latex, effectiveStyle);
          spans.add(WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: widgets,
            ),
          ));
        } else {
          // 普通公式，纯文本转换后显示。
          // 等宽字体没有数学符号和中文字形，必须显式带兜底链，否则 ∠、≥ 等显示成口口口
          final converted = MathFormulaRenderer.renderLatex(latex);
          spans.add(TextSpan(
            text: converted,
            style: effectiveStyle.copyWith(
              fontFamily: 'monospace',
              fontFamilyFallback: mathFontFallback,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ));
        }
      }

      lastEnd = match.end;
    }

    // 末尾剩余文本
    if (lastEnd < processedText.length) {
      final plainText = processedText.substring(lastEnd);
      spans.add(TextSpan(
        text: MathFormulaRenderer.renderLatex(plainText),
        style: effectiveStyle,
      ));
    }

    return RichText(
      text: TextSpan(children: spans),
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow ?? TextOverflow.clip,
    );
  }
}
