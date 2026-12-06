import 'package:flutter/material.dart';

/// Coptic Orthodox inspired palette: ivory, burgundy, deep red,
/// warm white and soft beige.
abstract final class AppColors {
  // Light theme
  static const Color ivory = Color(0xFFFAF6EE);
  static const Color warmWhite = Color(0xFFFFFDF8);
  static const Color softBeige = Color(0xFFEDE3D2);
  static const Color burgundy = Color(0xFF6E1E2A);
  static const Color deepRed = Color(0xFFA31621);
  static const Color goldAccent = Color(0xFFC9A227);
  static const Color textPrimary = Color(0xFF2B2118);
  static const Color textSecondary = Color(0xFF6B5D4F);
  static const Color divider = Color(0xFFE4DAC8);

  // Dark theme
  static const Color darkSurface = Color(0xFF1C1410);
  static const Color darkBackground = Color(0xFF14100C);
  static const Color darkCard = Color(0xFF241A14);
  static const Color darkTextPrimary = Color(0xFFF3EDE2);
  static const Color darkTextSecondary = Color(0xFFB7A896);
  static const Color darkDivider = Color(0xFF33281F);

  static const Color success = Color(0xFF2E7D32);
  static const Color error = Color(0xFFB3261E);
}
