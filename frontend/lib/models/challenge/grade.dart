import 'package:flutter/material.dart';

class Grade {
  final String id;
  final String name;
  final String subtitle;
  final bool isAvailable;
  final String? comingSoonText;

  const Grade({
    required this.id,
    required this.name,
    required this.subtitle,
    this.isAvailable = true,
    this.comingSoonText,
  });
}
