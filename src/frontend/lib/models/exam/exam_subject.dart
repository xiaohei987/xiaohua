import 'package:flutter/material.dart';
import '../../config/app_colors.dart';

class ExamSubject {
  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final int paperCount;
  final bool isLocked;
  final String? lockedMessage;

  const ExamSubject({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    this.paperCount = 0,
    this.isLocked = false,
    this.lockedMessage,
  });

  static List<ExamSubject> get defaults => [
    const ExamSubject(
      id: 'chinese',
      name: '语文',
      icon: Icons.menu_book,
      color: AppColors.subjectChinese,
    ),
    const ExamSubject(
      id: 'math',
      name: '数学',
      icon: Icons.calculate,
      color: AppColors.subjectMath,
    ),
    const ExamSubject(
      id: 'history',
      name: '历史',
      icon: Icons.account_balance,
      color: AppColors.subjectHistory,
    ),
    const ExamSubject(
      id: 'geography',
      name: '地理',
      icon: Icons.public,
      color: AppColors.subjectGeography,
    ),
    const ExamSubject(
      id: 'politics',
      name: '政治',
      icon: Icons.gavel,
      color: AppColors.subjectPolitics,
    ),
    const ExamSubject(
      id: 'biology',
      name: '生物',
      icon: Icons.biotech,
      color: AppColors.subjectBiology,
    ),
  ];
}
