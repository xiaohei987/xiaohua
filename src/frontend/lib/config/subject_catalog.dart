import 'package:flutter/material.dart';

import '../models/challenge/subject.dart';
import 'app_colors.dart';

/// 学科目录（SubjectCatalog）：学科身份的唯一事实来源。
///
/// id → 名称 / 图标 / 颜色 / 组织方式的映射全部从这里查表，
/// 页面不得再各自维护 switch 或裸字符串比较；新增学科只需加一个条目。
class SubjectCatalog {
  SubjectCatalog._();

  static const List<Subject> _subjects = [
    Subject(
      id: 'chinese',
      name: '语文',
      icon: Icons.menu_book,
      color: AppColors.subjectChinese,
      isAvailable: true,
    ),
    Subject(
      id: 'math',
      name: '数学',
      icon: Icons.calculate,
      color: AppColors.subjectMath,
      isAvailable: true,
    ),
    Subject(
      id: 'english',
      name: '英语',
      icon: Icons.translate,
      color: AppColors.subjectEnglish,
      isAvailable: true,
      requiresGrade: false,
    ),
    Subject(
      id: 'history',
      name: '历史',
      icon: Icons.account_balance,
      color: AppColors.subjectHistory,
      isAvailable: true,
      requiresGrade: false,
    ),
    Subject(
      id: 'geography',
      name: '地理',
      icon: Icons.public,
      color: AppColors.subjectGeography,
      isAvailable: true,
      requiresGrade: false,
    ),
    Subject(
      id: 'politics',
      name: '政治',
      icon: Icons.gavel,
      color: AppColors.subjectPolitics,
      isAvailable: true,
      requiresGrade: false,
    ),
    Subject(
      id: 'biology',
      name: '生物',
      icon: Icons.biotech,
      color: AppColors.subjectBiology,
      isAvailable: true,
      requiresGrade: false,
    ),
  ];

  /// 全部学科。返回副本，调用方可安全排序 / 过滤。
  static List<Subject> all() => _subjects.toList();

  /// 按 id 查学科；未知 id 返回 null。
  static Subject? byId(String? id) {
    if (id == null) return null;
    for (final subject in _subjects) {
      if (subject.id == id) return subject;
    }
    return null;
  }

  /// 学科名称；未知 id 回退到 [fallback]（默认原样返回 id）。
  static String nameOf(String? id, {String? fallback}) =>
      byId(id)?.name ?? fallback ?? id ?? '';

  /// 学科色；未知 id 回退到 [fallback]（默认主题色）。
  static Color colorOf(String? id, {Color fallback = AppColors.primary}) =>
      byId(id)?.color ?? fallback;

  /// 学科图标；未知 id 回退到 [fallback]。
  static IconData iconOf(
    String? id, {
    IconData fallback = Icons.school_rounded,
  }) =>
      byId(id)?.icon ?? fallback;
}
