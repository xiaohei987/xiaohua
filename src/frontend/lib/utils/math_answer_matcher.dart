/// Compares answers entered for elementary math calculation questions.
///
/// Answers may be entered as a bare value (`-12`) or as a short solution
/// (`x = -12`).  The backend answer and the keyboard input can also use
/// different Unicode forms of minus signs or whitespace.
class MathAnswerMatcher {
  const MathAnswerMatcher._();

  static bool isCorrect(String userAnswer, String correctAnswer) {
    final user = normalize(userAnswer);
    final correct = normalize(correctAnswer);

    if (user == correct) return true;

    final userValue = _extractNumericValue(user);
    final correctValue = _extractNumericValue(correct);
    if (userValue == null || correctValue == null) return false;

    return (userValue - correctValue).abs() < 1e-9;
  }

  /// Normalizes formatting differences that do not change a math answer.
  static String normalize(String value) {
    final buffer = StringBuffer();
    for (final rune in value.runes) {
      var normalized = rune;
      if (rune >= 0xFF10 && rune <= 0xFF19) {
        normalized = rune - 0xFEE0;
      } else {
        switch (rune) {
          case 0xFF1D: // full-width equals
            normalized = 0x3D;
            break;
          case 0xFF0B: // full-width plus
            normalized = 0x2B;
            break;
          case 0x2212: // mathematical minus
          case 0x2010: // hyphen
          case 0x2011: // non-breaking hyphen
          case 0x2012: // figure dash
          case 0x2013: // en dash
          case 0x2014: // em dash
          case 0x2015: // horizontal bar
          case 0xFE63: // small hyphen-minus
          case 0xFF0D: // full-width hyphen-minus
            normalized = 0x2D;
            break;
        }
      }
      buffer.writeCharCode(normalized);
    }

    // Spaces and line breaks are formatting in a calculation answer.  They
    // are especially easy to introduce when the custom keyboard confirms an
    // answer by inserting a newline.
    return buffer.toString().replaceAll(RegExp(r'\s+'), '').toLowerCase();
  }

  static double? _extractNumericValue(String value) {
    final direct = double.tryParse(value);
    if (direct != null) return direct;

    final fraction = RegExp(
      r'^([+-]?(?:\d+(?:\.\d+)?|\.\d+))/([+-]?(?:\d+(?:\.\d+)?|\.\d+))$',
    ).firstMatch(value);
    if (fraction != null) {
      final numerator = double.tryParse(fraction.group(1)!);
      final denominator = double.tryParse(fraction.group(2)!);
      if (numerator != null && denominator != null && denominator != 0) {
        return numerator / denominator;
      }
    }

    // Accept short algebra answers such as `x=-12` or `x=-1/2` while still
    // requiring a numeric value on the right-hand side.
    final variableValue = RegExp(
      r'[a-z]=([+-]?(?:\d+(?:\.\d+)?|\.\d+)(?:/[+-]?(?:\d+(?:\.\d+)?|\.\d+))?)',
    ).firstMatch(value)?.group(1);
    if (variableValue != null) {
      return _extractNumericValue(variableValue);
    }

    return null;
  }
}
