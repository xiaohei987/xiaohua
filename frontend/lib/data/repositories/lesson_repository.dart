import 'dart:developer' as developer;

import 'package:flutter/material.dart';

import '../../config/app_colors.dart';
import '../../models/challenge/grade.dart';
import '../../models/challenge/lesson.dart';
import '../../models/challenge/question.dart';
import '../../models/challenge/subject.dart';
import '../../models/challenge/textbook.dart';
import '../../models/challenge/unit.dart';
import '../../services/api_client.dart';

class LessonRepository {
  LessonRepository._();
  static final LessonRepository I = LessonRepository._();

  List<Grade> getGrades() {
    return const [
      Grade(
        id: '7',
        name: '七年级',
        subtitle: '初中一年级',
        isAvailable: true,
      ),
      Grade(
        id: '8',
        name: '八年级',
        subtitle: '初中二年级',
        isAvailable: true,
      ),
      Grade(
        id: '9',
        name: '九年级',
        subtitle: '初中三年级',
        isAvailable: true,
      ),
    ];
  }

  List<Subject> getSubjects() {
    return [
      const Subject(
        id: 'chinese',
        name: '语文',
        icon: Icons.menu_book,
        color: AppColors.subjectChinese,
        isAvailable: false,
        comingSoonText: '暂不开放',
      ),
      const Subject(
        id: 'math',
        name: '数学',
        icon: Icons.calculate,
        color: AppColors.subjectMath,
        isAvailable: true,
      ),
      const Subject(
        id: 'english',
        name: '英语',
        icon: Icons.translate,
        color: AppColors.subjectEnglish,
        isAvailable: false,
        comingSoonText: '敬请期待',
      ),
      const Subject(
        id: 'history',
        name: '历史',
        icon: Icons.account_balance,
        color: AppColors.subjectHistory,
        isAvailable: true,
        requiresGrade: false,
      ),
      const Subject(
        id: 'geography',
        name: '地理',
        icon: Icons.public,
        color: AppColors.subjectGeography,
        isAvailable: true,
        requiresGrade: false,
      ),
      const Subject(
        id: 'politics',
        name: '政治',
        icon: Icons.gavel,
        color: AppColors.subjectPolitics,
        isAvailable: true,
        requiresGrade: false,
      ),
      const Subject(
        id: 'biology',
        name: '生物',
        icon: Icons.biotech,
        color: AppColors.subjectBiology,
        isAvailable: true,
        requiresGrade: false,
      ),
    ];
  }

  Future<List<Textbook>> getTextbooks(String gradeId, String subjectId) async {
    final response = await ApiClient.I.dio.get('/challenge/textbooks/$gradeId/$subjectId');
    final data = response.data['data'] as List<dynamic>;
    return data.map((e) => Textbook.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Textbook?> getTextbookWithUnits(String bookId, {String gradeId = '7', String subjectId = 'chinese'}) async {
    // 使用批量接口，一次请求获取课本+单元+课文
    try {
      final response = await ApiClient.I.dio.get('/challenge/textbooks/$bookId/detail');
      final data = response.data['data'];
      if (data != null) {
        return Textbook.fromJson(data as Map<String, dynamic>);
      }
    } catch (e) {
      developer.log('getTextbookWithUnits: batch API failed, falling back', error: e);
    }

    // 回退：逐个接口获取
    try {
      final response = await ApiClient.I.dio.get('/challenge/textbooks/$gradeId/$subjectId');
      final data = response.data['data'] as List<dynamic>;
      final books = data.map((e) => Textbook.fromJson(e as Map<String, dynamic>)).toList();
      final book = books.firstWhere(
        (b) => b.id == bookId,
        orElse: () => throw Exception('Book $bookId not found'),
      );

      final unitsResponse = await ApiClient.I.dio.get('/challenge/units/$bookId');
      final unitsData = unitsResponse.data['data'] as List<dynamic>;
      final units = unitsData.map((e) => Unit.fromJson(e as Map<String, dynamic>)).toList();

      for (final unit in units) {
        final lessonsResponse = await ApiClient.I.dio.get('/challenge/lessons/unit/${unit.id}');
        final lessonsData = lessonsResponse.data['data'] as List<dynamic>;
        unit.lessons.addAll(
          lessonsData
              .map((e) => Lesson.fromJson(e as Map<String, dynamic>))
              .where((l) => l.bookId == bookId),
        );
      }

      return Textbook(
        id: book.id,
        name: book.name,
        gradeId: book.gradeId,
        subjectId: book.subjectId,
        publisher: book.publisher,
        semester: book.semester,
        units: units,
      );
    } catch (e) {
      developer.log('getTextbookWithUnits: fallback failed', error: e);
      return null;
    }
  }

  Future<Lesson?> getLesson(String lessonId) async {
    final response = await ApiClient.I.dio.get('/challenge/lessons/$lessonId');
    final data = response.data['data'];
    if (data == null) return null;
    return Lesson.fromJson(data as Map<String, dynamic>);
  }

  Future<List<Question>> getQuestions(String lessonId) async {
    final response = await ApiClient.I.dio.get('/challenge/questions/$lessonId');
    final data = response.data['data'] as List<dynamic>;
    return data.map((e) => Question.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<Unit>> getUnits(String bookId) async {
    final response = await ApiClient.I.dio.get('/challenge/units/$bookId');
    final data = response.data['data'] as List<dynamic>;
    return data.map((e) => Unit.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Set<String>> getBookLessonIds(String bookId) async {
    // 优先使用批量接口
    try {
      final response = await ApiClient.I.dio.get('/challenge/textbooks/$bookId/detail');
      final data = response.data['data'];
      if (data != null) {
        final textbook = Textbook.fromJson(data as Map<String, dynamic>);
        final ids = <String>{};
        for (final unit in textbook.units) {
          for (final lesson in unit.lessons) {
            ids.add(lesson.id);
          }
        }
        return ids;
      }
    } catch (e) {
      developer.log('getBookLessonIds: batch API failed, falling back', error: e);
    }

    // 回退
    final ids = <String>{};
    final units = await getUnits(bookId);
    for (final unit in units) {
      final lessonsResponse = await ApiClient.I.dio.get('/challenge/lessons/unit/${unit.id}');
      final lessonsData = lessonsResponse.data['data'] as List<dynamic>;
      for (final lesson in lessonsData) {
        final lessonMap = lesson as Map<String, dynamic>;
        if (lessonMap['bookId'] == bookId) {
          ids.add(lessonMap['lessonId'] as String);
        }
      }
    }
    return ids;
  }

  Future<int> getCompletedLessonCount(String bookId, Set<String> completedLessonIds) async {
    final allIds = await getBookLessonIds(bookId);
    return allIds.where((id) => completedLessonIds.contains(id)).length;
  }
}
