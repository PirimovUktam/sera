import 'package:flutter/material.dart';

/// Sera brend ranglari.
/// Manba: lib/core/constants/design_spec.md (Yagona manba).
class AppColors {
  AppColors._();

  // Asosiy ranglar
  static const Color primary = Color(0xFFC9956B);
  static const Color primaryDark = Color(0xFFA87850);
  static const Color primaryLight = Color(0xFFF5E6D3);
  static const Color primaryGlow = Color(0x40C9956B); // alpha 0.25

  // Aksent
  static const Color accent = Color(0xFFD4A0A6);
  static const Color accentDark = Color(0xFFB8848B);
  static const Color accentLight = Color(0xFFF5E0E3);

  // Yuza / fon
  static const Color background = Color(0xFFFFFBF7);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceAlt = Color(0xFFF8F4F0);

  // Matn
  static const Color textPrimary = Color(0xFF1A1611);
  static const Color textSecondary = Color(0xFF6B6460);
  static const Color textMuted = Color(0xFFA09890);
  static const Color border = Color(0xFFE8E0D8);

  // Holat
  static const Color success = Color(0xFF5CB85C);
  static const Color error = Color(0xFFD9534F);
  static const Color warning = Color(0xFFF0AD4E);
  static const Color info = Color(0xFF5BC0DE);
}
