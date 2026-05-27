import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Backgrounds
  static const Color bg = Color(0xFF121016);
  static const Color surface = Color(0xFF1D1B24);
  static const Color surfaceAlt = Color(0xFF282533);

  // Accents (Vivid Aura)
  static const Color primary = Color(0xFF8B5CF6);
  static const Color secondary = Color(0xFF6366F1);
  static const Color tertiary = Color(0xFFE9D5FF);

  // Typography
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFE9D5FF); // Using Tertiary for secondary text for vivid feel
  static const Color textMuted = Color(0xFF7A7580); // Neutral

  // UI elements
  static const Color border = Color(0xFF282533); // Same as surfaceAlt

  // Status
  static const Color success = Color(0xFF34D399); // Keeping standard success
  static const Color danger = Color(0xFFF87171);  // Keeping standard danger
}
