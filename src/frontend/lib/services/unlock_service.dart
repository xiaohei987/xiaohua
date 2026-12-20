import 'package:shared_preferences/shared_preferences.dart';

import '../data/poems/poem_data.dart';
import '../data/repositories/lesson_repository.dart';
import '../models/knowledge/knowledge_point.dart';
import 'challenge/math_video_repository.dart';
import 'challenge/quiz_storage.dart';
import 'knowledge/knowledge_progress_storage.dart';
import 'poem/poem_storage.dart';
import 'token_storage.dart';

/// 解锁联动服务。
///
/// 闯关解锁、古诗解锁（背诵/默写各自独立）、知识点解锁（背诵/默写各自独立）。
/// 管理员（role = admin）自动全部解锁。
class UnlockService {
  UnlockService._();
  static final UnlockService I = UnlockService._();

  final Map<String, List<dynamic>> _textbookCache = {};

  static const String _kViewAsNormal = 'debug.view_as_normal';

  bool? _viewAsNormal;

  String _cacheKey(String gradeId, String subjectId) => '$gradeId-$subjectId';

  Future<bool> isAdmin() async {
    final user = await TokenStorage.I.readUser();
    if (user == null) return false;
    final role = user['role'] as String?;
    if (role != 'admin') return false;
    return !await isViewAsNormal();
  }

  /// 调试用：管理员临时以普通用户视角查看，仅影响本端前端判断。
  Future<bool> isViewAsNormal() async {
    if (_viewAsNormal != null) return _viewAsNormal!;
    final prefs = await SharedPreferences.getInstance();
    _viewAsNormal = prefs.getBool(_kViewAsNormal) ?? false;
    return _viewAsNormal!;
  }

  Future<void> setViewAsNormal(bool value) async {
    _viewAsNormal = value;
    _textbookCache.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kViewAsNormal, value);
  }

  Future<bool> isBookCompleted(String bookId) async {
    final allLessonIds = await LessonRepository.I.getBookLessonIds(bookId);
    if (allLessonIds.isEmpty) return false;
    final completedIds = await QuizStorage.I.getCompletedLessonIds();
    return allLessonIds.every((id) => completedIds.contains(id));
  }

  Future<bool> isUnlocked(String subjectId, String gradeId, String semester) async {
    if (await isAdmin()) return true;
    // 数学科目已切换为视频闯关：解锁判定改为检查该年级全部数学视频关卡是否通过
    if (subjectId == 'math') {
      return isAllMathVideosPassed(gradeId);
    }
    try {
      final cacheKey = _cacheKey(gradeId, subjectId);
      var books = _textbookCache[cacheKey];
      if (books == null) {
        books = await LessonRepository.I.getTextbooks(gradeId, subjectId);
        _textbookCache[cacheKey] = books;
      }
      final book = books.firstWhere(
        (b) => b.semester == semester,
        orElse: () => throw Exception('Book not found'),
      );
      return await isBookCompleted(book.id);
    } catch (e) {
      return false;
    }
  }

  /// 数学视频闯关：全部视频关卡通过才算解锁（对齐旧"完成整本书"语义）。
  /// 视频列表为空或获取失败时保持锁定，不误解锁。
  Future<bool> isAllMathVideosPassed(String gradeId) async {
    try {
      final videos = await MathVideoRepository.I.fetchVideos(gradeId);
      if (videos.isEmpty) return false;
      final passedIds = await QuizStorage.I.getPassedLessonIds();
      return videos.every((v) => passedIds.contains(v.videoId));
    } catch (e) {
      return false;
    }
  }

  Future<bool> isSubjectUnlocked(String subjectId) async {
    if (await isAdmin()) return true;
    final results = await Future.wait([
      isUnlocked(subjectId, '7', '上册'),
      isUnlocked(subjectId, '7', '下册'),
    ]);
    return results.any((r) => r);
  }

  void clearCache() {
    _textbookCache.clear();
  }

  // ========================================
  // 古诗解锁（背诵/默写各自独立）
  // ========================================

  /// [type] = 'recite' | 'dictation'
  Future<bool> isPoemUnlocked(String poemId, String type) async {
    if (await isAdmin()) return true;

    final allPoems = PoemData.I.allPoems;
    final semesterPoems = allPoems.where((p) => p.semester == _semesterOf(poemId)).toList();
    if (semesterPoems.isEmpty) return true;

    final index = semesterPoems.indexWhere((p) => p.id == poemId);
    if (index <= 0) return true;

    final prevPoemId = semesterPoems[index - 1].id;
    final passed = await PoemStorage.I.getPassedPoemIds(type);
    return passed.contains(prevPoemId);
  }

  Future<Set<String>> getUnlockedPoemIds(String semester, String type) async {
    if (await isAdmin()) {
      return PoemData.I.allPoems.where((p) => p.semester == semester || semester == 'all').map((p) => p.id).toSet();
    }

    final passed = await PoemStorage.I.getPassedPoemIds(type);
    final semesterPoems = semester == 'all'
        ? PoemData.I.allPoems
        : PoemData.I.allPoems.where((p) => p.semester == semester).toList();

    final unlocked = <String>{};
    for (final sem in {'上册', '下册'}) {
      final poems = semesterPoems.where((p) => p.semester == sem).toList();
      for (int i = 0; i < poems.length; i++) {
        if (i == 0) {
          unlocked.add(poems[i].id);
        } else if (passed.contains(poems[i - 1].id)) {
          unlocked.add(poems[i].id);
        } else {
          break;
        }
      }
    }
    return unlocked;
  }

  String _semesterOf(String poemId) {
    if (poemId.startsWith('7a')) return '上册';
    if (poemId.startsWith('7b')) return '下册';
    return '上册';
  }

  // ========================================
  // 知识点解锁（背诵/默写各自独立）
  // ========================================

  /// [type] = 'recite' | 'dictation'
  Future<bool> isKnowledgePointUnlocked(String pointId, List<KnowledgePoint> allPoints, String type) async {
    if (await isAdmin()) return true;

    final index = allPoints.indexWhere((p) => p.pointId == pointId);
    if (index <= 0) return true;

    final prevPointId = allPoints[index - 1].pointId;
    final passed = await KnowledgeProgressStorage.I.getPassedPointIds(type);
    return passed.contains(prevPointId);
  }

  Future<Set<String>> getUnlockedKnowledgePointIds(List<KnowledgePoint> allPoints, String type) async {
    if (await isAdmin()) {
      return allPoints.map((p) => p.pointId).toSet();
    }

    final passed = await KnowledgeProgressStorage.I.getPassedPointIds(type);
    final unlocked = <String>{};
    for (int i = 0; i < allPoints.length; i++) {
      if (i == 0) {
        unlocked.add(allPoints[i].pointId);
      } else if (passed.contains(allPoints[i - 1].pointId)) {
        unlocked.add(allPoints[i].pointId);
      } else {
        break;
      }
    }
    return unlocked;
  }
}
