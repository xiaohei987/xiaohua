import 'package:flutter/material.dart';

class Subject {
  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final bool isAvailable;
  final String? comingSoonText;

  const Subject({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    this.isAvailable = true,
    this.comingSoonText,
  });
}
