import 'package:flutter_test/flutter_test.dart';
import 'package:xiaohua_class/widgets/math_formula_renderer.dart';

void main() {
  group('renderLatex', () {
    test('分数 \\frac{a}{b}', () {
      expect(MathFormulaRenderer.renderLatex(r'\frac{1}{2}'), '(1/2)');
    });

    test('简写分数 \\frac12', () {
      expect(MathFormulaRenderer.renderLatex(r'\frac12'), '(1/2)');
    });

    test('空格分隔分数 \\frac 1 2', () {
      expect(MathFormulaRenderer.renderLatex(r'\frac 1 2'), '(1/2)');
    });

    test('双反斜杠 \\frac12', () {
      expect(MathFormulaRenderer.renderLatex(r'\\frac12'), '(1/2)');
    });

    test('乘号 \\times', () {
      expect(MathFormulaRenderer.renderLatex(r'\times'), '×');
    });

    test('除号 \\div', () {
      expect(MathFormulaRenderer.renderLatex(r'\div'), '÷');
    });

    test('大于等于 \\ge', () {
      expect(MathFormulaRenderer.renderLatex(r'\ge'), '≥');
    });

    test('小于等于 \\le', () {
      expect(MathFormulaRenderer.renderLatex(r'\le'), '≤');
    });

    test('角度 \\circ', () {
      expect(MathFormulaRenderer.renderLatex(r'\circ'), '°');
    });

    test('角度整体 30^\\circ → 30°', () {
      expect(MathFormulaRenderer.renderLatex(r'30^\circ'), '30°');
    });

    test('圆周率 \\pi', () {
      expect(MathFormulaRenderer.renderLatex(r'\pi'), 'π');
    });

    test('角 \\angle', () {
      expect(MathFormulaRenderer.renderLatex(r'\angle'), '∠');
    });

    test('去掉 \\left \\right', () {
      expect(MathFormulaRenderer.renderLatex(r'\left(-\frac12\right)'), '(-(1/2))');
    });

    test('上标 (-2)^3', () {
      expect(MathFormulaRenderer.renderLatex(r'(-2)^3'), '(-2)³');
    });

    test('综合表达式1', () {
      const input = r'(-2)^3 \times (-\frac12)^2 - |-4| \div 2';
      final output = MathFormulaRenderer.renderLatex(input);
      expect(output, '(-2)³ × (-(1/2))² - |-4| ÷ 2');
    });

    test('综合表达式2', () {
      const input = r'\angle A = 30^\circ';
      final output = MathFormulaRenderer.renderLatex(input);
      expect(output, '∠ A = 30°');
    });

    test('综合表达式3', () {
      const input = r'\pi r^2';
      final output = MathFormulaRenderer.renderLatex(input);
      expect(output, 'π r²');
    });

    test('双反斜杠综合', () {
      const input = r'\\frac{3}{4} \\times \\pi';
      final output = MathFormulaRenderer.renderLatex(input);
      expect(output, '(3/4) × π');
    });

    test('\\geq 不残留 q', () {
      expect(MathFormulaRenderer.renderLatex(r'\geq'), '≥');
    });

    test('\\leq 不残留 q', () {
      expect(MathFormulaRenderer.renderLatex(r'\leq'), '≤');
    });

    test('\\cdots 不被错切成 ·s', () {
      expect(MathFormulaRenderer.renderLatex(r'1+2+\\cdots+10'), '1+2+…+10');
    });

    test('嵌套分数', () {
      const input = r'\\frac{1}{\\frac{1}{2}}';
      final output = MathFormulaRenderer.renderLatex(input);
      expect(output, '(1/(1/2))');
    });

    test('多个分数', () {
      const input = r'\\frac{1}{2} + \\frac{3}{4}';
      final output = MathFormulaRenderer.renderLatex(input);
      expect(output, '(1/2) + (3/4)');
    });

    test('带负号分数', () {
      const input = r'- \\frac{1}{2}';
      final output = MathFormulaRenderer.renderLatex(input);
      expect(output, '- (1/2)');
    });

    test('希腊字母 \\alpha → α', () {
      expect(MathFormulaRenderer.renderLatex(r'\alpha'), 'α');
    });

    test('\\dfrac{x}{2} → (x/2)', () {
      expect(MathFormulaRenderer.renderLatex(r'\dfrac{x}{2}'), '(x/2)');
    });

    test('\\dfrac12 → (1/2)', () {
      expect(MathFormulaRenderer.renderLatex(r'\dfrac12'), '(1/2)');
    });

    test('截图1：已知∠ \\alpha=35°', () {
      const input = r'已知∠ \alpha=35^\circ';
      final output = MathFormulaRenderer.renderLatex(input);
      expect(output, '已知∠ α=35°');
    });

    test('截图2：\\dfrac{x}{2}-1=\\dfrac{x-1}{3}', () {
      const input = r'\dfrac{x}{2}-1=\dfrac{x-1}{3}';
      final output = MathFormulaRenderer.renderLatex(input);
      expect(output, '(x/2)-1=(x-1/3)');
    });

    test('\\n 转为真正换行', () {
      const input = r'第一行\n第二行';
      final output = MathFormulaRenderer.renderLatex(input);
      expect(output, '第一行\n第二行');
    });

    test('\\neq 不被误转为换行', () {
      expect(MathFormulaRenderer.renderLatex(r'\neq'), '≠');
    });

    test('\\n 在文本中间正常换行', () {
      const input = r'已知：a = 3\n求：a + 5';
      final output = MathFormulaRenderer.renderLatex(input);
      expect(output, '已知：a = 3\n求：a + 5');
    });

    test('花括号数字上标 x^{2} → x²', () {
      expect(MathFormulaRenderer.renderLatex(r'x^{2}'), 'x²');
      expect(MathFormulaRenderer.renderLatex(r'x^{10}'), 'x¹⁰');
      expect(MathFormulaRenderer.renderLatex(r'x^{-2}'), 'x⁻²');
      expect(MathFormulaRenderer.renderLatex(r'x^{n}'), 'xⁿ');
    });

    test('花括号字母指数不被平铺（a^{m}≠am）', () {
      // m 没有通用字体上标字形，保留 ^ 写法，避免读成 a×m
      expect(MathFormulaRenderer.renderLatex(r'a^{m}'), 'a^m');
      expect(MathFormulaRenderer.renderLatex(r'a^{m+n}'), 'a^(m+n)');
      expect(MathFormulaRenderer.renderLatex(r'10^{n}'), '10ⁿ');
    });

    test('花括号字母下标不被平铺（a_{n}≠an）', () {
      expect(MathFormulaRenderer.renderLatex(r'a_{n}'), 'a_n');
      expect(MathFormulaRenderer.renderLatex(r'a_{n+1}'), 'a_(n+1)');
      expect(MathFormulaRenderer.renderLatex(r'x_{1}'), 'x₁');
    });

    test('简写字母指数保持原样（与花括号策略一致）', () {
      expect(MathFormulaRenderer.renderLatex(r'a^m'), 'a^m');
      expect(MathFormulaRenderer.renderLatex(r'a^n'), 'aⁿ');
    });

    test('错题训练选择题中的行内公式不残留 LaTeX 标记', () {
      const options = [
        r'\((-1)^{2023} = 1\)',
        r'\(-1^{2023} = -1\)',
        r'\(-3^2 = 9\)',
        r'\((-2)^3 = -6\)',
      ];

      final rendered = options.map(MathFormulaRenderer.renderLatex).toList();

      expect(rendered, [
        '(-1)²⁰²³ = 1',
        '-1²⁰²³ = -1',
        '-3² = 9',
        '(-2)³ = -6',
      ]);
      expect(rendered.any((text) => text.contains(r'\(')), isFalse);
      expect(rendered.any((text) => text.contains(r'\)')), isFalse);
    });

    test('错题训练题干中的乘号和分数不残留 LaTeX 命令', () {
      const input = r'计算 \(-2^2 + (-3)^2 \times \frac{1}{3}\) 的结果是？';
      final output = MathFormulaRenderer.renderLatex(input);

      expect(output, '计算 -2² + (-3)² × (1/3) 的结果是？');
      expect(output, isNot(contains(r'\times')));
      expect(output, isNot(contains(r'\frac')));
    });
  });
}
