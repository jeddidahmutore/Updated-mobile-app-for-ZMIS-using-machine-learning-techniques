import 'package:flutter/material.dart';

/// App Colors
/// Centralized color palette for consistency
class AppColors {
  /// True while the 2050 dark theme is active. Neutral, text and status colours
  /// switch with it; brand colours (primary, violet, gradients) stay the same.
  static bool isDark = true;

  /// Strongest text colour: white on dark, deep navy on light.
  static Color get textStrong => isDark ? Colors.white : const Color(0xFF060D24);

  // ZMIS 2050 palette: deep space background, glass surfaces, neon accents.

  // ============ Primary Colors ============
  static const Color primary = Color(0xFF2F7BFF); // electric blue
  static const Color primaryDark = Color(0xFF1B4FD8);
  static const Color primaryLight = Color(0xFF6FA6FF);
  static Color get accent => isDark ? const Color(0xFF00E5FF) : const Color(0xFF0089AD);
  static const Color accentViolet = Color(0xFF9D6BFF);

  // ============ Secondary Colors ============
  static const Color secondary = Color(0xFF9D6BFF);
  static const Color secondaryDark = Color(0xFF6C3EF5);
  static const Color secondaryLight = Color(0xFFC3A6FF);

  // ============ Status Colors ============
  static Color get success => isDark ? const Color(0xFF00E09A) : const Color(0xFF00976A);
  static Color get warning => isDark ? const Color(0xFFFFB020) : const Color(0xFFC77700);
  static Color get error => isDark ? const Color(0xFFFF4D8D) : const Color(0xFFD62A68);
  static Color get info => isDark ? const Color(0xFF4DA3FF) : const Color(0xFF1F6FD6);

  // ============ Neutral Colors ============
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static Color get grey => isDark ? const Color(0xFF8FA3C7) : const Color(0xFF66748F);
  static Color get greyLight => isDark ? const Color(0x1FFFFFFF) : const Color(0x1F0B1530);
  static Color get greyDark => isDark ? const Color(0xFF5B6B8C) : const Color(0xFF3C4A68);

  // ============ Background Colors ============
  static Color get background => isDark ? const Color(0xFF050816) : const Color(0xFFF2F5FC);
  static Color get backgroundDeep => isDark ? const Color(0xFF02040C) : const Color(0xFFE4EAF7);
  static Color get surface => isDark ? const Color(0xFF0C1328) : const Color(0xFFFFFFFF);
  static Color get card => isDark ? const Color(0xB30F1832) : const Color(0xD9FFFFFF);
  static Color get surfaceAlt => isDark ? const Color(0x12FFFFFF) : const Color(0x0D1B2A4A);
  static Color get border => isDark ? const Color(0x2E7FD4FF) : const Color(0x332F5BBF);
  static Color get borderStrong => isDark ? const Color(0x5500E5FF) : const Color(0x660089AD);

  // ============ Text Colors ============
  static Color get textPrimary => isDark ? const Color(0xFFEAF2FF) : const Color(0xFF0B1530);
  static Color get textSecondary => isDark ? const Color(0xFF8FA3C7) : const Color(0xFF4A5878);
  static Color get textHint => isDark ? const Color(0xFF55657F) : const Color(0xFF8A96B0);
  static const Color textWhite = Color(0xFFFFFFFF);

  // ============ Role-specific Colors ============
  static Color get adminColor => isDark ? const Color(0xFFB388FF) : const Color(0xFF7A45E6);
  static Color get regulatorColor => isDark ? const Color(0xFF4DA3FF) : const Color(0xFF1F6FD6);
  static Color get analystColor => isDark ? const Color(0xFF00E5FF) : const Color(0xFF0089AD);
  static Color get inspectorColor => isDark ? const Color(0xFF00E09A) : const Color(0xFF00976A);

  // ============ Mineral Colors (for charts) ============
  static const Color copperColor = Color(0xFFFF8A4C);
  static const Color cobaltColor = Color(0xFF4D7CFF);
  static const Color goldColor = Color(0xFFFFD54A);
  static const Color emeraldColor = Color(0xFF00E09A);
  static const Color manganeseColor = Color(0xFFC77DFF);
  static const Color limestoneColor = Color(0xFFB8C4DA);

  // ============ Chart Colors ============
  static const List<Color> chartColors = [
    Color(0xFF00E5FF),
    Color(0xFF9D6BFF),
    Color(0xFF00E09A),
    Color(0xFFFFB020),
    Color(0xFFFF4D8D),
    Color(0xFF4DA3FF),
    Color(0xFFFF8A4C),
    Color(0xFFC77DFF),
  ];

  // ============ Gradient Colors ============
  static const List<Color> primaryGradient = [
    Color(0xFF00E5FF),
    Color(0xFF2F7BFF),
    Color(0xFF9D6BFF),
  ];

  static const List<Color> successGradient = [
    Color(0xFF00E09A),
    Color(0xFF00B4D8),
  ];

  static const List<Color> warningGradient = [
    Color(0xFFFF8A4C),
    Color(0xFFFFB020),
  ];

  static const List<Color> errorGradient = [
    Color(0xFFFF4D8D),
    Color(0xFFB04DFF),
  ];

  // ============ Status Colors by String ============
  static Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
      case 'approved':
      case 'success':
        return success;
      case 'pending':
      case 'warning':
        return warning;
      case 'inactive':
      case 'rejected':
      case 'error':
        return error;
      case 'info':
        return info;
      default:
        return grey;
    }
  }

  // ============ Role Colors by String ============
  static Color getRoleColor(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return adminColor;
      case 'regulator':
        return regulatorColor;
      case 'analyst':
        return analystColor;
      case 'inspector':
        return inspectorColor;
      default:
        return primary;
    }
  }

  // ============ Mineral Colors by String ============
  static Color getMineralColor(String mineral) {
    switch (mineral.toLowerCase()) {
      case 'copper':
        return copperColor;
      case 'cobalt':
        return cobaltColor;
      case 'gold':
        return goldColor;
      case 'emerald':
        return emeraldColor;
      case 'manganese':
        return manganeseColor;
      case 'limestone':
        return limestoneColor;
      default:
        return grey;
    }
  }

  // ============ Risk Level Colors ============
  static Color getRiskLevelColor(String riskLevel) {
    switch (riskLevel.toLowerCase()) {
      case 'low':
        return success;
      case 'medium':
        return warning;
      case 'high':
        return const Color(0xFFFF8A4C);
      case 'critical':
        return error;
      default:
        return grey;
    }
  }
}
