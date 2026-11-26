import 'package:flutter/material.dart';

/// Application color palette matching the CraftyBay design language.
class AppColors {
  AppColors._();

  // Primary brand colors
  static const Color primary = Color(0xFF07ADAE);
  static const Color primaryLight = Color(0xFFE8F7F7);
  static const Color primaryDark = Color(0xFF058E8F);

  // Accent & Action colors
  static const Color accent = Color(0xFFFF5722);
  static const Color ratingStar = Color(0xFFFFB400);

  // Neutral & Background colors
  static const Color scaffoldBackground = Color(0xFFFBFBFB);
  static const Color surface = Colors.white;
  static const Color cardBackground = Colors.white;

  // Text colors
  static const Color textPrimary = Color(0xFF2E3E5C);
  static const Color textSecondary = Color(0xFF9FA5C0);
  static const Color textDark = Color(0xFF1E293B);

  // Border & Divider colors
  static const Color border = Color(0xFFE2E8F0);
  static const Color divider = Color(0xFFF1F5F9);

  // Status colors
  static const Color success = Color(0xFF10B981);
  static const Color error = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);
}
