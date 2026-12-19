import 'package:flutter/material.dart';

/// App Colors
/// Centralized color palette for consistency
class AppColors {
  // ZMIS 2050 palette: deep space background, glass surfaces, neon accents.

  // ============ Primary Colors ============
  static const Color primary = Color(0xFF2F7BFF); // electric blue
  static const Color primaryDark = Color(0xFF1B4FD8);
  static const Color primaryLight = Color(0xFF6FA6FF);
  static const Color accent = Color(0xFF00E5FF); // neon cyan
  static const Color accentViolet = Color(0xFF9D6BFF);

  // ============ Secondary Colors ============
  static const Color secondary = Color(0xFF9D6BFF);
  static const Color secondaryDark = Color(0xFF6C3EF5);
  static const Color secondaryLight = Color(0xFFC3A6FF);

  // ============ Status Colors ============
  static const Color success = Color(0xFF00E09A);
  static const Color warning = Color(0xFFFFB020);
  static const Color error = Color(0xFFFF4D8D);
  static const Color info = Color(0xFF4DA3FF);

  // ============ Neutral Colors ============
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color grey = Color(0xFF8FA3C7);
  static const Color greyLight = Color(0x1FFFFFFF);
  static const Color greyDark = Color(0xFF5B6B8C);

  // ============ Background Colors ============
  static const Color background = Color(0xFF050816);
  static const Color backgroundDeep = Color(0xFF02040C);
  static const Color surface = Color(0xFF0C1328);
  static const Color card = Color(0xB30F1832); // translucent glass
  static const Color surfaceAlt = Color(0x12FFFFFF);
  static const Color border = Color(0x2E7FD4FF);
  static const Color borderStrong = Color(0x5500E5FF);

  // ============ Text Colors ============
  static const Color textPrimary = Color(0xFFEAF2FF);
  static const Color textSecondary = Color(0xFF8FA3C7);
  static const Color textHint = Color(0xFF55657F);
  static const Color textWhite = Color(0xFFFFFFFF);

  // ============ Role-specific Colors ============
  static const Color adminColor = Color(0xFFB388FF); // violet
  static const Color regulatorColor = Color(0xFF4DA3FF); // blue
  static const Color analystColor = Color(0xFF00E5FF); // cyan
  static const Color inspectorColor = Color(0xFF00E09A); // green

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
