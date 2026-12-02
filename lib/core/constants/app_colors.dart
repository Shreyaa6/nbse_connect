import 'package:flutter/material.dart';

/// Central color definitions matching the official NBSE Connect app.
class AppColors {
  AppColors._();

  // Primary Theme Colors (Exact match to APK #333F59)
  static const Color primary = Color(0xFF333F59);
  static const Color primaryDark = Color(0xFF273147);
  static const Color primaryLight = Color(0xFF435272);

  // Accent & Brand Colors
  static const Color accentOrange = Color(0xFFFE6301);
  static const Color accentTeal = Color(0xFF20B08D);
  static const Color accentBlue = Color(0xFF283593);

  // Background & Surfaces
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color card = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE2E8F0);
  static const Color inputBorder = Color(0xFFD1D5DB);

  // Text Colors
  static const Color textPrimary = Color(0xFF1E293B);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textMuted = Color(0xFF94A3B8);

  // Verification & Status Colors
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningBg = Color(0xFFFFFBEB);
  static const Color warningBorder = Color(0xFFFDE68A);
  static const Color warningText = Color(0xFF92400E);
  static const Color warningIcon = Color(0xFFF59E0B);

  // Bottom Navigation
  static const Color navActive = Color(0xFF333F59);
  static const Color navInactive = Color(0xFF8E9BB0);
  static const Color navBackground = Color(0xFFFFFFFF);
}
