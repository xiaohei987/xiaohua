import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart' show Offset;
import 'package:flutter/services.dart';

/// 本地手写汉字识别引擎（基于 HanziLookup 算法移植）。
///
/// 使用 Make Me a Hanzi (MMAH) 笔画数据库，覆盖 9,507 个汉字。
/// 完全离线运行，无外部依赖。
///
/// 识别原理：
/// 1. 将输入笔画分解为子笔画（找拐点）
/// 2. 提取每个子笔画的方向、长度、中心位置特征
/// 3. 使用动态规划（DP）评分矩阵与数据库中的所有字进行匹配
/// 4. 返回按分数排序的前 N 个候选字
class HandwritingRecognizer {
  bool _loaded = false;

  /// 字符数据：每个元素为 [字符名, 笔画数, 子笔画数, substrokes偏移量]
  List<List<dynamic>> _chars = [];

  /// 解码后的子笔画字节数据（方向, 长度, 位置 × N）
  Uint8List _substrokes = Uint8List(0);

  /// 预计算的评分矩阵。
  List<List<double>> _scoreMatrix = [];

  /// 预计算的方向评分表。
  List<double> _directionScoreTable = [];

  /// 预计算的长度评分表。
  List<double> _lengthScoreTable = [];

  /// 预计算的位置评分表。
  List<double> _posScoreTable = [];

  bool get isLoaded => _loaded;

  /// 初始化识别引擎（加载 mmah.json 数据库）。
  Future<void> load() async {
    if (_loaded) return;

    try {
      final jsonStr = await rootBundle.loadString('assets/mmah.json');
      final data = json.decode(jsonStr) as Map<String, dynamic>;

      _chars = (data['chars'] as List).cast<List<dynamic>>();
      final substrokesBase64 = data['substrokes'] as String;
      _substrokes = _decodeBase64(substrokesBase64);

      _initScoreTables();
      _initScoreMatrix();
      _loaded = true;
    } catch (e) {
      // 加载失败时保持 _loaded = false
      // ignore: avoid_print
      print('手写识别引擎加载失败: $e');
    }
  }

  /// Base64 解码为 Uint8List。
  Uint8List _decodeBase64(String base64Str) {
    return base64.decode(base64Str);
  }

  /// 识别手写笔画。
  ///
  /// [strokes] 笔画数据，每个笔画是归一化 [0,1] 坐标列表。
  /// [maxResults] 最大返回候选数。
  List<RecognitionCandidate> recognize(
    List<List<Offset>> strokes, {
    int maxResults = 6,
  }) {
    if (!_loaded || strokes.isEmpty) return [];

    // 将归一化坐标 [0,1] 缩放到 [0, 256] 范围（与 HanziLookup 算法一致）
    final scaledStrokes = strokes.map((stroke) {
      return stroke.map((p) => [p.dx * 256, p.dy * 256]).toList();
    }).toList();

    // 分析输入笔画，提取子笔画特征
    final analyzedChar = _AnalyzedCharacter(scaledStrokes);
    if (analyzedChar.analyzedStrokes.isEmpty) return [];

    // 展平所有子笔画
    final inputSubStrokes = <_SubStroke>[];
    for (final stroke in analyzedChar.analyzedStrokes) {
      inputSubStrokes.addAll(stroke.subStrokes);
    }
    if (inputSubStrokes.isEmpty) return [];
    // 输入子笔画过多时截断，避免评分矩阵 _scoreMatrix（固定 65×65）越界崩溃
    // 用户乱画产生大量拐点时可能触发，与数据库侧 maxCharSubStrokes=64 对齐
    const maxInputSubStrokes = 64;
    if (inputSubStrokes.length > maxInputSubStrokes) {
      inputSubStrokes.removeRange(maxInputSubStrokes, inputSubStrokes.length);
    }

    final strokeCount = analyzedChar.analyzedStrokes.length;
    final subStrokeCount = inputSubStrokes.length;

    // 根据笔画数范围过滤候选
    const looseness = 0.15;
    const maxCharStrokes = 48;
    const maxCharSubStrokes = 64;
    const skipPenaltyMultiplier = 1.75;
    const correctNumStrokesBonus = 0.1;
    const correctNumStrokesCap = 10;

    final strokeRange = _getStrokesRange(strokeCount, looseness, maxCharStrokes);
    final minimumStrokes = max(strokeCount - strokeRange, 1);
    final maximumStrokes = min(strokeCount + strokeRange, maxCharStrokes);
    final subStrokesRange =
        _getSubStrokesRange(subStrokeCount, looseness, maxCharSubStrokes);
    final minSubStrokes = max(subStrokeCount - subStrokesRange, 1);
    final maxSubStrokes =
        min(subStrokeCount + subStrokesRange, maxCharSubStrokes);

    // 匹配并收集结果
    final matches = <_CharMatch>[];

    for (var cix = 0; cix < _chars.length; cix++) {
      final repoChar = _chars[cix];
      final cmpStrokeCount = repoChar[1] as int;
      final cmpSubStrokeCount = repoChar[2] as int;
      final cmpSubStrokeIndex = repoChar[3] as int;

      if (cmpStrokeCount < minimumStrokes || cmpStrokeCount > maximumStrokes) {
        continue;
      }
      if (cmpSubStrokeCount < minSubStrokes ||
          cmpSubStrokeCount > maxSubStrokes) {
        continue;
      }

      // 计算匹配分数
      final score = _computeMatchScore(
        strokeCount,
        inputSubStrokes,
        subStrokesRange,
        cmpSubStrokeCount,
        cmpSubStrokeIndex,
        skipPenaltyMultiplier,
      );

      // 笔画数匹配加分
      if (strokeCount == cmpStrokeCount &&
          strokeCount < correctNumStrokesCap) {
        final bonus = correctNumStrokesBonus *
            max(correctNumStrokesCap - strokeCount, 0) /
            correctNumStrokesCap;
        final adjusted = score + bonus * score;
        matches.add(_CharMatch(repoChar[0] as String, adjusted));
      } else {
        matches.add(_CharMatch(repoChar[0] as String, score));
      }
    }

    // 排序取前 N
    matches.sort((a, b) => b.score.compareTo(a.score));

    return matches.take(maxResults).map((m) {
      // 将分数转换为置信度 [0, 1]
      final confidence = (1.0 / (1.0 + (-m.score).abs())).clamp(0.0, 1.0);
      return RecognitionCandidate(character: m.character, confidence: confidence);
    }).toList();
  }

  // ========================================
  // 评分矩阵计算（核心匹配算法）
  // ========================================

  double _computeMatchScore(
    int strokeCount,
    List<_SubStroke> inputSubStrokes,
    int subStrokesRange,
    int cmpSubStrokeCount,
    int cmpSubStrokeIndex,
    double skipPenaltyMultiplier,
  ) {
    const avgSubStrokeLength = 0.33;

    // 重置评分矩阵
    final dimX = inputSubStrokes.length + 1;
    final dimY = cmpSubStrokeCount + 1;

    // 初始化种子值
    for (var i = 0; i < dimX; i++) {
      for (var j = 0; j < dimY; j++) {
        _scoreMatrix[i][j] = 0;
      }
    }
    for (var i = 1; i < dimX; i++) {
      _scoreMatrix[i][0] =
          -(inputSubStrokes[i - 1].length / 255 * avgSubStrokeLength * skipPenaltyMultiplier * i);
    }
    for (var j = 1; j < dimY; j++) {
      final cmpLen = _substrokes[cmpSubStrokeIndex + (j - 1) * 3 + 1];
      _scoreMatrix[0][j] =
          -(cmpLen / 255 * avgSubStrokeLength * skipPenaltyMultiplier * j);
    }

    // DP 填充
    for (var x = 0; x < inputSubStrokes.length; x++) {
      final inputDir = inputSubStrokes[x].direction;
      final inputLen = inputSubStrokes[x].length;
      final inputCenterX = inputSubStrokes[x].centerX;
      final inputCenterY = inputSubStrokes[x].centerY;

      for (var y = 0; y < cmpSubStrokeCount; y++) {
        var newScore = double.negativeInfinity;

        if ((x - y).abs() <= subStrokesRange) {
          final cmpDir = _substrokes[cmpSubStrokeIndex + y * 3];
          final cmpLen = _substrokes[cmpSubStrokeIndex + y * 3 + 1];
          final cmpCenterPacked = _substrokes[cmpSubStrokeIndex + y * 3 + 2];

          // 计算跳过惩罚
          final skip1Score = _scoreMatrix[x][y + 1] -
              (inputLen / 255 * skipPenaltyMultiplier);
          final skip2Score = _scoreMatrix[x + 1][y] -
              (cmpLen / 255 * skipPenaltyMultiplier);
          final skipScore = max(skip1Score, skip2Score);

          // 计算匹配分数
          double matchScore;
          final dirScore =
              _getDirectionScore(inputDir, cmpDir, inputLen);
          final lenScore = _getLengthScore(inputLen, cmpLen);
          matchScore = lenScore * dirScore;

          // 位置评分（如果有中心点数据）
          if (cmpCenterPacked > 0) {
            final cmpCenterX = (cmpCenterPacked & 0xF0) >>> 4;
            final cmpCenterY = cmpCenterPacked & 0x0F;
            final dx = (inputCenterX - cmpCenterX).toDouble();
            final dy = (inputCenterY - cmpCenterY).toDouble();
            final closeness = _posScoreTable[(dx * dx + dy * dy).round().clamp(0, 450)];
            if (matchScore > 0) {
              matchScore *= closeness;
            } else {
              matchScore /= closeness;
            }
          }

          final previousScore = _scoreMatrix[x][y];
          newScore = max(previousScore + matchScore, skipScore);
        }

        _scoreMatrix[x + 1][y + 1] = newScore;
      }
    }

    return _scoreMatrix[inputSubStrokes.length][cmpSubStrokeCount];
  }

  // ========================================
  // 评分表初始化
  // ========================================

  void _initScoreTables() {
    // 方向评分表：256 个采样点
    // 贝塞尔曲线：(0,1.0) → (0.5,1.0) → (0.25,-2.0) → (1.0,1.0)
    _directionScoreTable = _initCubicCurveScoreTable(
      0.0, 1.0, 0.5, 1.0, 0.25, -2.0, 1.0, 1.0, 256,
    );

    // 长度评分表：129 个采样点
    // 贝塞尔曲线：(0,0) → (0.25,1.0) → (0.75,1.0) → (1.0,1.0)
    _lengthScoreTable = _initCubicCurveScoreTable(
      0.0, 0.0, 0.25, 1.0, 0.75, 1.0, 1.0, 1.0, 129,
    );

    // 位置评分表：距离平方 0..450
    _posScoreTable = List.generate(451, (i) => 1 - sqrt(i.toDouble()) / 22);
  }

  void _initScoreMatrix() {
    const dim = 65; // MAX_CHARACTER_SUB_STROKE_COUNT + 1
    _scoreMatrix = List.generate(dim, (_) => List.filled(dim, 0.0));
  }

  /// 初始化三次贝塞尔曲线评分表。
  List<double> _initCubicCurveScoreTable(
    double p0x, double p0y,
    double p1x, double p1y,
    double p2x, double p2y,
    double p3x, double p3y,
    int numSamples,
  ) {
    final result = <double>[];
    final range = p3x - p0x;
    final xInc = range / numSamples;
    var x = p0x;

    for (var i = 0; i < numSamples; i++) {
      final t = _cubicCurveGetTForX(
          x, p0x, p0y, p1x, p1y, p2x, p2y, p3x, p3y);
      final y = _cubicCurveGetY(
          t, p0x, p0y, p1x, p1y, p2x, p2y, p3x, p3y);
      result.add(y);
      x += xInc;
    }
    return result;
  }

  /// 三次贝塞尔曲线：求解 t 值使得 x(t) = targetX。
  double _cubicCurveGetTForX(
    double targetX,
    double p0x, double p0y,
    double p1x, double p1y,
    double p2x, double p2y,
    double p3x, double p3y,
  ) {
    // 牛顿迭代法求解
    var t = (targetX - p0x) / (p3x - p0x); // 初始猜测
    for (var i = 0; i < 8; i++) {
      final x = _cubicCurveGetX(t, p0x, p1x, p2x, p3x);
      final dx = _cubicCurveGetDX(t, p0x, p1x, p2x, p3x);
      if (dx.abs() < 1e-10) break;
      t -= (x - targetX) / dx;
      t = t.clamp(0.0, 1.0);
    }
    return t.clamp(0.0, 1.0);
  }

  /// 三次贝塞尔曲线 x(t)。
  double _cubicCurveGetX(double t, double p0x, double p1x, double p2x, double p3x) {
    final mt = 1 - t;
    return mt * mt * mt * p0x + 3 * mt * mt * t * p1x + 3 * mt * t * t * p2x + t * t * t * p3x;
  }

  /// 三次贝塞尔曲线 x'(t)。
  double _cubicCurveGetDX(double t, double p0x, double p1x, double p2x, double p3x) {
    final mt = 1 - t;
    return 3 * mt * mt * (p1x - p0x) + 6 * mt * t * (p2x - p1x) + 3 * t * t * (p3x - p2x);
  }

  /// 三次贝塞尔曲线 y(t)。
  double _cubicCurveGetY(
    double t,
    double p0x, double p0y,
    double p1x, double p1y,
    double p2x, double p2y,
    double p3x, double p3y,
  ) {
    final mt = 1 - t;
    return mt * mt * mt * p0y + 3 * mt * mt * t * p1y + 3 * mt * t * t * p2y + t * t * t * p3y;
  }

  // ========================================
  // 笔画范围计算
  // ========================================

  int _getStrokesRange(int strokeCount, double looseness, int maxStrokes) {
    if (looseness == 0) return 0;
    if (looseness == 1) return maxStrokes;

    final ctrl1X = 0.35;
    final ctrl1Y = strokeCount * 0.4;
    final ctrl2X = 0.6;
    final ctrl2Y = strokeCount.toDouble();

    final t = _cubicCurveGetTForX(
        looseness, 0, 0, ctrl1X, ctrl1Y, ctrl2X, ctrl2Y, 1.0, maxStrokes.toDouble());
    final y = _cubicCurveGetY(
        t, 0, 0, ctrl1X, ctrl1Y, ctrl2X, ctrl2Y, 1.0, maxStrokes.toDouble());
    return y.round();
  }

  int _getSubStrokesRange(int subStrokeCount, double looseness, int maxSubStrokes) {
    if (looseness == 1.0) return maxSubStrokes;

    final y0 = subStrokeCount * 0.25;
    final ctrl1X = 0.4;
    final ctrl1Y = 1.5 * y0;
    final ctrl2X = 0.75;
    final ctrl2Y = 1.5 * ctrl1Y;

    final t = _cubicCurveGetTForX(
        looseness, 0, y0, ctrl1X, ctrl1Y, ctrl2X, ctrl2Y, 1.0, maxSubStrokes.toDouble());
    final y = _cubicCurveGetY(
        t, 0, y0, ctrl1X, ctrl1Y, ctrl2X, ctrl2Y, 1.0, maxSubStrokes.toDouble());
    return y.round();
  }

  // ========================================
  // 子笔画评分函数
  // ========================================

  double _getDirectionScore(int dir1, int dir2, int inputLength) {
    var theta = (dir1 - dir2).abs();
    if (theta > 128) theta = 256 - theta; // 环形距离
    final directionScore = _directionScoreTable[theta];

    // 短笔画方向不重要（如"点"）
    if (inputLength < 64) {
      final shortLengthBonusMax = min(1.0, 1.0 - directionScore);
      final shortLengthBonus = shortLengthBonusMax * (1 - inputLength / 64);
      return directionScore + shortLengthBonus;
    }
    return directionScore;
  }

  double _getLengthScore(int len1, int len2) {
    double ratio;
    if (len1 > len2) {
      ratio = (len2 << 7) / len1;
    } else {
      ratio = (len1 << 7) / len2;
    }
    final idx = ratio.round().clamp(0, _lengthScoreTable.length - 1);
    return _lengthScoreTable[idx];
  }
}

// ========================================
// 笔画分析
// ========================================

/// 分析输入笔画并提取子笔画特征。
class _AnalyzedCharacter {
  final List<_AnalyzedStroke> analyzedStrokes;

  _AnalyzedCharacter._(this.analyzedStrokes);

  /// 从原始笔画数据构建。
  factory _AnalyzedCharacter(List<List<List<double>>> rawStrokes) {
    // 计算边界
    double top = double.maxFinite;
    double bottom = -double.maxFinite;
    double left = double.maxFinite;
    double right = -double.maxFinite;

    for (final stroke in rawStrokes) {
      for (final pt in stroke) {
        if (pt[0] < left) left = pt[0];
        if (pt[0] > right) right = pt[0];
        if (pt[1] < top) top = pt[1];
        if (pt[1] > bottom) bottom = pt[1];
      }
    }

    if (left == double.maxFinite) {
      return _AnalyzedCharacter._([]);
    }

    final analyzedStrokes = <_AnalyzedStroke>[];

    for (final stroke in rawStrokes) {
      if (stroke.length < 2) continue;

      // 找拐点
      final pivotIndexes = _getPivotIndexes(stroke);

      // 构建子笔画
      final subStrokes = _buildSubStrokes(
        stroke, pivotIndexes, top, bottom, left, right,
      );

      analyzedStrokes.add(_AnalyzedStroke(subStrokes));
    }

    return _AnalyzedCharacter._(analyzedStrokes);
  }
}

/// 分析后的笔画：包含子笔画列表。
class _AnalyzedStroke {
  final List<_SubStroke> subStrokes;
  _AnalyzedStroke(this.subStrokes);
}

/// 子笔画特征。
class _SubStroke {
  /// 方向（0-255，映射自弧度）。
  final int direction;

  /// 归一化长度（0-255）。
  final int length;

  /// 中心 X（0-15）。
  final int centerX;

  /// 中心 Y（0-15）。
  final int centerY;

  const _SubStroke(this.direction, this.length, this.centerX, this.centerY);
}

/// 字符匹配结果。
class _CharMatch {
  final String character;
  final double score;
  const _CharMatch(this.character, this.score);
}

// ========================================
// 笔画分析辅助函数
// ========================================

/// 找到笔画中的拐点索引。
List<int> _getPivotIndexes(List<List<double>> points) {
  const minSegmentLength = 12.5;
  const maxLocalLengthRatio = 1.1;
  const maxRunningLengthRatio = 1.09;

  final markers = List.filled(points.length, false);
  markers[0] = true; // 第一个点总是拐点

  var prevPtIx = 0;
  var firstPtIx = 0;
  var pivotPtIx = 1;

  var localLength = _dist(points[firstPtIx], points[pivotPtIx]);
  var runningLength = localLength;

  for (var i = 2; i < points.length; i++) {
    final nextPoint = points[i];
    final pivotLength = _dist(points[pivotPtIx], nextPoint);
    localLength += pivotLength;
    runningLength += pivotLength;

    final distFromPrevious = _dist(points[prevPtIx], nextPoint);
    final distFromFirst = _dist(points[firstPtIx], nextPoint);

    if (localLength > maxLocalLengthRatio * distFromPrevious ||
        runningLength > maxRunningLengthRatio * distFromFirst) {
      // 如果前一个拐点距离当前点太近，取消前一个拐点
      if (markers[prevPtIx] &&
          _dist(points[prevPtIx], points[pivotPtIx]) < minSegmentLength) {
        markers[prevPtIx] = false;
      }
      markers[pivotPtIx] = true;
      runningLength = pivotLength;
      firstPtIx = pivotPtIx;
    }

    localLength = pivotLength;
    prevPtIx = pivotPtIx;
    pivotPtIx = i;
  }

  // 最后一个点总是拐点
  markers[pivotPtIx] = true;

  // 移除末尾过近的拐点
  if (markers[prevPtIx] &&
      _dist(points[prevPtIx], points[pivotPtIx]) < minSegmentLength &&
      prevPtIx != 0) {
    markers[prevPtIx] = false;
  }

  return [for (var i = 0; i < markers.length; i++) if (markers[i]) i];
}

/// 从笔画和拐点构建子笔画特征。
List<_SubStroke> _buildSubStrokes(
  List<List<double>> points,
  List<int> pivotIndexes,
  double top,
  double bottom,
  double left,
  double right,
) {
  final result = <_SubStroke>[];
  var prevIx = 0;

  // 计算归一化用的尺寸
  final width = right - left;
  final height = bottom - top;
  final side = max(width, height);
  if (side <= 0) return result;

  for (var i = 0; i < pivotIndexes.length; i++) {
    final ix = pivotIndexes[i];
    if (ix == prevIx) continue;

    // 方向：从 prevIx 到 ix 的弧度方向，映射到 0-255
    final direction = _direction(points[prevIx], points[ix]);

    // 归一化长度
    final normLength = _normDist(
      points[prevIx], points[ix], width, height,
    );

    // 归一化中心位置（0-15）
    final centerX = _normCenter(
      points[prevIx][0], points[ix][0],
      left, right, top, bottom, width, height,
    );
    final centerY = _normCenter(
      points[prevIx][1], points[ix][1],
      left, right, top, bottom, width, height,
      useY: true,
    );

    result.add(_SubStroke(direction, normLength, centerX, centerY));
    prevIx = ix;
  }

  return result;
}

/// 两点间距离。
double _dist(List<double> a, List<double> b) {
  final dx = a[0] - b[0];
  final dy = a[1] - b[1];
  return sqrt(dx * dx + dy * dy);
}

/// 归一化距离。
int _normDist(List<double> a, List<double> b, double width, double height) {
  final d = _dist(a, b);
  final dimensionSquared = width > height ? width * width : height * height;
  final normalizer = sqrt(dimensionSquared + dimensionSquared);
  final normalized = (d / normalizer).clamp(0.0, 1.0);
  return (normalized * 255).round().clamp(0, 255);
}

/// 方向编码（0-255）。
int _direction(List<double> a, List<double> b) {
  final dx = a[0] - b[0];
  final dy = a[1] - b[1];
  var dir = atan2(dy, dx);
  dir = pi - dir; // JS: Math.PI - dir
  var encoded = (dir * 256.0 / pi / 2.0).round();
  if (encoded == 256) encoded = 0;
  return encoded;
}

/// 归一化中心坐标（0-15）。
int _normCenter(
  double a,
  double b,
  double left,
  double right,
  double top,
  double bottom,
  double width,
  double height, {
  bool useY = false,
}) {
  final val = (a + b) / 2;
  final side = max(right - left, bottom - top);

  double normalized;
  if (right - left > bottom - top) {
    // 横向
    if (useY) {
      normalized = (val - top + (side - height) / 2) / side;
    } else {
      normalized = (val - left) / side;
    }
  } else {
    // 纵向
    if (useY) {
      normalized = (val - top) / side;
    } else {
      normalized = (val - left + (side - width) / 2) / side;
    }
  }

  return (normalized * 15).round().clamp(0, 15);
}

// ========================================
// 识别候选结果
// ========================================

/// 识别候选结果。
class RecognitionCandidate {
  /// 候选汉字。
  final String character;

  /// 置信度 [0, 1]。
  final double confidence;

  const RecognitionCandidate({
    required this.character,
    required this.confidence,
  });

  @override
  String toString() => '$character (${(confidence * 100).toInt()}%)';
}
