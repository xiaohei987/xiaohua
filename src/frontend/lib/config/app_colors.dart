import 'package:flutter/material.dart';

/// 应用全局颜色常量
///
/// 统一管理主题色，避免在各页面中重复定义 Color 字面量。
class AppColors {
  AppColors._();

  // ── 主色调 ──────────────────────────────────────────
  static const primary = Color(0xFFE89A3D);
  static const primaryLight = Color(0xFFF1A94B);
  static const primaryDark = Color(0xFFD17E1F);
  static const primarySoftBg = Color(0xFFFFF3E0);

  // ── 辅助色 ──────────────────────────────────────────
  static const secondary = Color(0xFF3D5C40);
  static const secondaryLight = Color(0xFF5A8A5E);
  static const secondaryDark = Color(0xFF2A4A2E);
  static const secondarySoftBg = Color(0xFFE0EBE1);

  // ── 背景色 ──────────────────────────────────────────
  static const scaffoldBg = Color(0xFFFAF7F1);
  static const cardBg = Color(0xFFF7F4EE);
  static const readPageBg = Color(0xFFF5F0E8);
  static const inputFill = Color(0xFFF7F4EE);

  // ── 文字色 ──────────────────────────────────────────
  static const textDark = Color(0xFF2A2A2A);
  static const textGrey = Color(0xFF8B8B8B);
  static const textLink = Color(0xFFC97E1F);
  static const textOnPrimary = Colors.white;

  // ── 功能色 ──────────────────────────────────────────
  static const success = Color(0xFF3D5C40);
  static const successBg = Color(0xFFE0EBE1);
  static const error = Color(0xFFC03A2B);
  static const errorLight = Color(0xFFFCE7E5);
  static const warning = Color(0xFFC97E1F);
  static const warningBg = Color(0xFFFFF3E0);

  // ── 中性色 ──────────────────────────────────────────
  static const greyLight = Color(0xFFF5F5F5);
  static const greyBorder = Color(0xFFE0E0E0);
  static const greyDisabled = Color(0xFFBDBDBD);
  static const greyMedium = Color(0xFF9E9E9E);
  static const divider = Color(0xFFEEEEEE);

  // ── 学科色 ──────────────────────────────────────────
  static const subjectChinese = Color(0xFFE89A3D);
  static const subjectMath = Color(0xFF3D5C40);
  static const subjectEnglish = Color(0xFF5B8FF9);
  static const subjectHistory = Color(0xFFB65C3A);
  static const subjectGeography = Color(0xFF2E7D6F);
  static const subjectPolitics = Color(0xFFC62828);
  static const subjectBiology = Color(0xFF388E3C);

  // ── 题型色 ──────────────────────────────────────────
  static const typeChoice = Color(0xFF5B8FF9);
  static const typeFillBlank = Color(0xFFE89A3D);
  static const typeShortAnswer = Color(0xFF3D5C40);
  static const typeRecitation = Color(0xFF9C27B0);
  static const typeCalculation = Color(0xFF1A73E8);
  static const typeTrueFalse = Color(0xFFB65C3A);

  // ── Claymorphism 阴影 / 高光 ───────────────────────
  /// 外层投影（卡片下方柔和阴影）
  static const shadowOuter = Color(0x1A3D2E1A);
  /// 内层高光（卡片顶部光源感）
  static const innerHighlight = Color(0x66FFFFFF);
  /// 按压态阴影（比正常态更浅更近）
  static const shadowPressed = Color(0x0F3D2E1A);
}
