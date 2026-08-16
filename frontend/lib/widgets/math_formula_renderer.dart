import 'package:flutter/material.dart';
import 'mixed_math_text.dart';

/// 分数 Widget：分子在上、分母在下、中间一条横线
class FractionWidget extends StatelessWidget {
  final String numerator;
  final String denominator;
  final TextStyle? style;

  const FractionWidget({
    super.key,
    required this.numerator,
    required this.denominator,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final baseStyle = DefaultTextStyle.of(context).style;
    final effectiveStyle = style ?? baseStyle;
    final fontSize = effectiveStyle.fontSize ?? 16;
    final color = effectiveStyle.color ?? Colors.black;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: IntrinsicWidth(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              numerator,
              style: effectiveStyle.copyWith(
                fontSize: fontSize * 0.9,
                height: 1.1,
              ),
              textAlign: TextAlign.center,
            ),
            Container(
              height: 1.2,
              color: color,
              margin: const EdgeInsets.symmetric(vertical: 1.5),
            ),
            Text(
              denominator,
              style: effectiveStyle.copyWith(
                fontSize: fontSize * 0.9,
                height: 1.1,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class MathFormulaRenderer extends StatelessWidget {
  final String latex;
  final double fontSize;
  final bool displayMode;

  const MathFormulaRenderer({
    super.key,
    required this.latex,
    this.fontSize = 16,
    this.displayMode = true,
  });

  @override
  Widget build(BuildContext context) {
    final textStyle = TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w600,
      color: const Color(0xFF1A1A1A),
      fontFamily: 'monospace',
      // 等宽字体没有中文字形，公式里夹中文（单位、\text{}）时会显示成口口口，加中文兜底
      fontFamilyFallback: const <String>[
        'PingFang SC',
        'Microsoft YaHei',
        'Heiti SC',
        'sans-serif',
      ],
      height: 1.7,
      letterSpacing: 0.3,
    );

    // 如果包含 LaTeX 分隔符，使用混合文本渲染
    if (latex.contains(r'\(') || latex.contains(r'\)') || latex.contains(r'$')) {
      return MixedMathText(
        text: latex,
        style: textStyle,
      );
    }

    // 包含 \frac / \dfrac 时，使用真正的分数线渲染
    if (latex.contains(r'\frac') || latex.contains(r'\dfrac')) {
      final widgets = buildLatexWidgets(latex, textStyle);
      return Container(
        width: displayMode ? double.infinity : null,
        padding: displayMode ? const EdgeInsets.symmetric(vertical: 10) : null,
        alignment: displayMode ? Alignment.center : Alignment.centerLeft,
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: widgets,
        ),
      );
    }

    // 纯文本内容，直接转换后显示
    return Container(
      width: displayMode ? double.infinity : null,
      padding: displayMode ? const EdgeInsets.symmetric(vertical: 10) : null,
      child: Text(
        renderLatex(latex),
        textAlign: displayMode ? TextAlign.center : TextAlign.start,
        style: textStyle,
      ),
    );
  }

  /// 将包含 \frac 的 LaTeX 文本解析为 Widget 列表（Text + FractionWidget）
  static List<Widget> buildLatexWidgets(String src, TextStyle style) {
    var text = src;

    // 先把双反斜杠归一化为单反斜杠
    text = text.replaceAll('\\\\', '\\');

    // 提取所有分数（从最内层开始），用占位符替换
    final numerators = <String, String>{};
    final denominators = <String, String>{};
    var index = 0;

    while (true) {
      final pattern = RegExp(r'\\(?:d)?frac\s*\{([^{}]*)\}\s*\{([^{}]*)\}');
      final match = pattern.firstMatch(text);
      if (match == null) break;

      final key = '<<F$index>>';
      numerators[key] = renderLatex(match.group(1)!);
      denominators[key] = renderLatex(match.group(2)!);
      text = text.replaceRange(match.start, match.end, key);
      index++;
    }

    // 按占位符分割文本，生成 Widget 列表
    final widgets = <Widget>[];
    final tokenPattern = RegExp(r'<<F\d+>>');
    var lastEnd = 0;

    for (final match in tokenPattern.allMatches(text)) {
      if (match.start > lastEnd) {
        final rendered = renderLatex(text.substring(lastEnd, match.start));
        if (rendered.isNotEmpty) {
          widgets.add(Text(rendered, style: style));
        }
      }
      final key = match.group(0)!;
      widgets.add(FractionWidget(
        numerator: numerators[key]!,
        denominator: denominators[key]!,
        style: style,
      ));
      lastEnd = match.end;
    }

    if (lastEnd < text.length) {
      final rendered = renderLatex(text.substring(lastEnd));
      if (rendered.isNotEmpty) {
        widgets.add(Text(rendered, style: style));
      }
    }

    return widgets;
  }

  /// 将 LaTeX 公式转换为纯文本显示
  static String renderLatex(String src) {
    var result = src;

    // 先把双反斜杠归一化为单反斜杠（后端可能多转义了一层）
    result = result.replaceAll('\\\\', '\\');

    // 修复后端 JSON 解析时 \t、\f、\r 被当作转义字符导致的 LaTeX 命令截断
    // \times → imes, \frac → rac, \right → ight
    result = result.replaceAllMapped(
      RegExp(r'(\s|\(|\)|\-|\^|\+|\*|/|=)imes(\s|\(|\)|\-|$)'),
      (m) => '${m.group(1)}\\times${m.group(2)}',
    );
    result = result.replaceAllMapped(
      RegExp(r'(\s|\(|\)|\-|\^|\+|\*|/|=)rac(\{|\d)'),
      (m) => '${m.group(1)}\\frac${m.group(2)}',
    );
    result = result.replaceAllMapped(
      RegExp(r'(?<!r)ight(\)|\]|\})'),
      (m) => '\\right${m.group(1)}',
    );

    // LaTeX 转义的下划线还原为普通下划线（填空题用）
    result = result.replaceAll(r'\_', '_');

    // 处理 \frac{...}{...} 和 \dfrac{...}{...}，支持 \frac 和花括号之间有空格
    while (true) {
      final fracPattern = RegExp(r'\\(?:d)?frac\s*\{([^{}]*)\}\s*\{([^{}]*)\}');
      final match = fracPattern.firstMatch(result);
      if (match == null) break;
      final numerator = match.group(1)!;
      final denominator = match.group(2)!;
      result = result.replaceRange(match.start, match.end, '($numerator/$denominator)');
    }

    // 处理 \frac12 / \dfrac12 这种简写形式（无花括号，直接跟数字）
    final fracShortPattern = RegExp(r'\\(?:d)?frac(\d)(\d)');
    result = result.replaceAllMapped(fracShortPattern, (m) {
      final numerator = m.group(1)!;
      final denominator = m.group(2)!;
      return '($numerator/$denominator)';
    });

    // 处理 \frac 1 2 / \dfrac 1 2 这种空格分隔形式
    final fracSpacePattern = RegExp(r'\\(?:d)?frac\s+([a-zA-Z0-9])\s+([a-zA-Z0-9])');
    result = result.replaceAllMapped(fracSpacePattern, (m) {
      final numerator = m.group(1)!;
      final denominator = m.group(2)!;
      return '($numerator/$denominator)';
    });

    // 去掉 \left 和 \right（保留括号本身）
    result = result.replaceAll(r'\left', '').replaceAll(r'\right', '');

    // 上标转换：花括号形式（x^{2}、x^{-2}、x^{n}）与简写形式（x^2、x^-2）。
    // 简写只吃数字（LaTeX 的 ^ 本就只取一个 token）：a^2b 的含义是 a²·b，
    // 不能把 b 一并吞进指数——b 会被转成 ᵇ(U+1D47) 这类绝大多数字体
    // 都没有字形的字符，在页面上显示成口口口。
    // 花括号含无字形字母（如 x^{m}、x^{m+n}）时同样保留 ^ 写法，
    // 避免平铺成 "xm" 丢失幂语义（学生误读为乘积）
    result = result.replaceAllMapped(RegExp(r'\^\{([^{}]*)\}'), (m) {
      final body = m.group(1)!;
      if (_allSuperscriptable(body)) return _toSuperscript(body);
      return body.length == 1 ? '^$body' : '^($body)';
    });
    result = result.replaceAllMapped(RegExp(r'\^([+\-]?[0-9]+)'), (m) {
      return _toSuperscript(m.group(1)!);
    });
    result = result.replaceAllMapped(RegExp(r'\^([a-zA-Z])'), (m) {
      final c = m.group(1)!;
      // 除 n 外的字母没有通用字体覆盖的上标字形，保留^写法避免显示成方块
      return c == 'n' ? 'ⁿ' : '^$c';
    });

    // 下标转换：同上标，花括号完整匹配，简写只吃数字
    result = result.replaceAllMapped(RegExp(r'_\{([^{}]*)\}'), (m) {
      final body = m.group(1)!;
      if (_allSubscriptable(body)) return _toSubscript(body);
      return body.length == 1 ? '_$body' : '_($body)';
    });
    result = result.replaceAllMapped(RegExp(r'_([+\-]?[0-9]+)'), (m) {
      return _toSubscript(m.group(1)!);
    });
    result = result.replaceAllMapped(RegExp(r'_([a-zA-Z])'), (m) {
      return '_${m.group(1)!}';
    });

    result = result
        .replaceAll(r'\text{为正数}', '(为正数)')
        .replaceAll(r'\text{为负数}', '(为负数)')
        .replaceAll(r'\text{既不是正数也不是负数}', '(既不是正数也不是负数)')
        .replaceAll(r'\text{的相反数}', '(的相反数)')
        .replaceAll(r'\text{的绝对值}', '(的绝对值)')
        .replaceAll(r'\text{个}', '个')
        .replaceAll(r'\text{路程=速度×时间}', '路程=速度×时间')
        .replaceAll(r'\text{工作量=效率×时间}', '工作量=效率×时间')
        .replaceAll(r'\text{利润} = \text{售价} - \text{进价}', '利润 = 售价 - 进价')
        .replaceAll(r'\xrightarrow', '─→')
        .replaceAll(r'\Rightarrow', '⇒')
        .replaceAll(r'\Leftrightarrow', '⇔')
        .replaceAll(r'\rightarrow', '→')
        .replaceAll(r'\geq', '≥')
        .replaceAll(r'\leq', '≤')
        .replaceAll(r'\ge', '≥')
        .replaceAll(r'\le', '≤')
        .replaceAll(r'\gt', '>')
        .replaceAll(r'\lt', '<')
        .replaceAll(r'\neq', '≠')
        .replaceAll(r'\approx', '≈')
        .replaceAll(r'\pm', '±')
        .replaceAll(r'\times', '×')
        .replaceAll(r'\div', '÷')
        .replaceAll(r'\cdots', '…')
        .replaceAll(r'\ldots', '…')
        .replaceAll(r'\cdot', '·')
        .replaceAll(r'\to', '→')
        .replaceAll(r'\infty', '∞')
        .replaceAll(r'\sqrt', '√')
        .replaceAll(r'\quad', '  ')
        .replaceAll(r'\qquad', '    ')
        .replaceAll(r'\begin{cases}', '')
        .replaceAll(r'\end{cases}', '')
        .replaceAll(r'\underbrace', '')
        .replaceAll(r'\stackrel', '')
        .replaceAll(RegExp(r'\\text\b'), '')
        .replaceAll(r'\parallel', '∥')
        .replaceAll(r'\perp', '⊥')
        .replaceAll(r'\angle', '∠')
        .replaceAll(r'\triangle', '△')
        .replaceAll(r'\cong', '≅')
        .replaceAll(r'\circ', '°')
        .replaceAll(r'\pi', 'π')
        .replaceAll(r'\degree', '°')
        .replaceAll(r'\because', '∵')
        .replaceAll(r'\therefore', '∴')
        .replaceAll(r'\alpha', 'α')
        .replaceAll(r'\beta', 'β')
        .replaceAll(r'\gamma', 'γ')
        .replaceAll(r'\delta', 'δ')
        .replaceAll(r'\theta', 'θ')
        .replaceAll(r'\lambda', 'λ')
        .replaceAll(r'\mu', 'μ')
        .replaceAll(r'\nu', 'ν')
        .replaceAll(r'\xi', 'ξ')
        .replaceAll(r'\rho', 'ρ')
        .replaceAll(r'\sigma', 'σ')
        .replaceAll(r'\tau', 'τ')
        .replaceAll(r'\phi', 'φ')
        .replaceAll(r'\chi', 'χ')
        .replaceAll(r'\psi', 'ψ')
        .replaceAll(r'\omega', 'ω');

    // 去掉行内公式分隔符 \( 和 \)
    result = result.replaceAll(r'\(', '').replaceAll(r'\)', '');
    // 去掉 $ 公式分隔符
    result = result.replaceAll(r'\$', '');

    // 将文本中的 \n 转为真正的换行（排除 LaTeX 命令如 \neq、\not 等）
    result = result.replaceAll(RegExp(r'\\n(?![a-zA-Z])'), '\n');

    // 去掉度数符号前的上标标记（如 30^° → 30°）
    result = result.replaceAll('^°', '°');

    // 去掉剩余的单个大括号（上标、下标等的花括号）
    result = result.replaceAll('{', '').replaceAll('}', '');

    return result;
  }

  /// 仅映射主流字体（Roboto/苹方/雅黑/Noto）都有字形的上标字符；
  /// 字母里只保留 n（ⁿ），其余字母原样输出，避免变成无字形的口口口
  static String _toSuperscript(String text) {
    const map = {
      '0': '⁰', '1': '¹', '2': '²', '3': '³', '4': '⁴',
      '5': '⁵', '6': '⁶', '7': '⁷', '8': '⁸', '9': '⁹',
      'n': 'ⁿ',
      '+': '⁺', '-': '⁻', '=': '⁼', '(': '⁽', ')': '⁾',
    };
    return text.split('').map((c) => map[c] ?? c).join();
  }

  /// 上标 body 的全部字符是否都有字形映射（未覆盖的字母无通用字体字形，
  /// 须整体保留 ^ 写法，避免平铺丢失幂语义）
  static bool _allSuperscriptable(String text) {
    const mapped = {
      '0', '1', '2', '3', '4', '5', '6', '7', '8', '9',
      'n', '+', '-', '=', '(', ')',
    };
    return text.isNotEmpty && text.split('').every(mapped.contains);
  }

  static String _toSubscript(String text) {
    const map = {
      '0': '₀', '1': '₁', '2': '₂', '3': '₃', '4': '₄',
      '5': '₅', '6': '₆', '7': '₇', '8': '₈', '9': '₉',
      '+': '₊', '-': '₋', '=': '₌', '(': '₍', ')': '₎',
    };
    return text.split('').map((c) => map[c] ?? c).join();
  }

  /// 下标 body 的全部字符是否都有字形映射（字母无下标字形，同上标处理）
  static bool _allSubscriptable(String text) {
    const mapped = {
      '0', '1', '2', '3', '4', '5', '6', '7', '8', '9',
      '+', '-', '=', '(', ')',
    };
    return text.isNotEmpty && text.split('').every(mapped.contains);
  }
}
