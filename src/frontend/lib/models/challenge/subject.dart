import 'package:flutter/material.dart';

class Subject {
  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final bool isAvailable;
  final String? comingSoonText;

  /// 该学科是否需要先选择年级。
  /// 历史等不按年级组织的学科设为 false，选中后直接进入对应功能。
  final bool requiresGrade;

  const Subject({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    this.isAvailable = true,
    this.comingSoonText,
    this.requiresGrade = true,
  });
}
