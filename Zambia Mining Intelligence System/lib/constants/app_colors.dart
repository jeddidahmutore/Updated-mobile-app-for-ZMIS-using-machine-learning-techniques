import 'package:flutter/material.dart';

/// App Colors
/// Centralized color palette for consistency
class AppColors {
  // ============ Primary Colors ============
  static const Color primary = Color(0xFF1976D2);
  static const Color primaryDark = Color(0xFF115293);
  static const Color primaryLight = Color(0xFF4791DB);

  // ============ Secondary Colors ============
  static const Color secondary = Color(0xFF388E3C);
  static const Color secondaryDark = Color(0xFF00600F);
  static const Color secondaryLight = Color(0xFF6ABF69);

  // ============ Status Colors ============
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFFA000);
  static const Color error = Color(0xFFF44336);
  static const Color info = Color(0xFF2196F3);

  // ============ Neutral Colors ============
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color grey = Color(0xFF9E9E9E);
  static const Color greyLight = Color(0xFFE0E0E0);
  static const Color greyDark = Color(0xFF616161);

  // ============ Background Colors ============
  static const Color background = Color(0xFFF5F5F5);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color card = Color(0xFFFFFFFF);

  // ============ Text Colors ============
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textHint = Color(0xFFBDBDBD);
  static const Color textWhite = Color(0xFFFFFFFF);

  // ============ Role-specific Colors ============
  static const Color adminColor = Color(0xFF9C27B0); // Purple
  static const Color regulatorColor = Color(0xFF3F51B5); // Indigo
  static const Color analystColor = Color(0xFF00BCD4); // Cyan
  static const Color inspectorColor = Color(0xFF4CAF50); // Green

  // ============ Mineral Colors (for charts) ============
  static const Color copperColor = Color(0xFFB87333); // Copper/Brown
  static const Color cobaltColor = Color(0xFF0047AB); // Cobalt Blue
  static const Color goldColor = Color(0xFFFFD700); // Gold
  static const Color emeraldColor = Color(0xFF50C878); // Emerald Green
  static const Color manganeseColor = Color(0xFF9966CC); // Purple
  static const Color limestoneColor = Color(0xFFD3D3D3); // Light Grey

  // ============ Chart Colors ============
  static const List<Color> chartColors = [
    Color(0xFF1976D2), // Blue
    Color(0xFF388E3C), // Green
    Color(0xFFFFA000), // Amber
    Color(0xFFD32F2F), // Red
    Color(0xFF7B1FA2), // Purple
    Color(0xFF0097A7), // Cyan
    Color(0xFFF57C00), // Orange
    Color(0xFF5D4037), // Brown
  ];

  // ============ Gradient Colors ============
  static const List<Color> primaryGradient = [
    Color(0xFF1976D2),
    Color(0xFF2196F3),
  ];

  static const List<Color> successGradient = [
    Color(0xFF388E3C),
    Color(0xFF4CAF50),
  ];

  static const List<Color> warningGradient = [
    Color(0xFFF57C00),
    Color(0xFFFFA000),
  ];

  static const List<Color> errorGradient = [
    Color(0xFFC62828),
    Color(0xFFF44336),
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
        return Color(0xFFFF5722); // Deep Orange
      case 'critical':
        return error;
      default:
        return grey;
    }
  }
}
