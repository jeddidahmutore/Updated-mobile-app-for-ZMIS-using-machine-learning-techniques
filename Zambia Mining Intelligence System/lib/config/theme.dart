import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_colors.dart';

/// ZMIS 2050 theme: a dark control room interface with glass surfaces,
/// neon accents, Orbitron headings and Space Grotesk body text.
class AppTheme {
  static const Color primaryColor = AppColors.primary;
  static const Color secondaryColor = AppColors.secondary;
  static final Color successColor = AppColors.success;
  static final Color warningColor = AppColors.warning;
  static final Color errorColor = AppColors.error;
  static final Color infoColor = AppColors.info;
  static final Color backgroundColor = AppColors.background;
  static final Color surfaceColor = AppColors.surface;
  static final Color cardColor = AppColors.card;
  static final Color textPrimary = AppColors.textPrimary;
  static final Color textSecondary = AppColors.textSecondary;
  static final Color textHint = AppColors.textHint;
  static final Color adminColor = AppColors.adminColor;
  static final Color regulatorColor = AppColors.regulatorColor;
  static final Color analystColor = AppColors.analystColor;
  static final Color inspectorColor = AppColors.inspectorColor;

  static OutlineInputBorder _border(Color c, [double w = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: c, width: w),
      );

  static ThemeData _build() {
    final dark = AppColors.isDark;
    final b = dark ? Brightness.dark : Brightness.light;
    final base = ThemeData(useMaterial3: true, brightness: b);
    final body = GoogleFonts.spaceGroteskTextTheme(base.textTheme).apply(
      bodyColor: AppColors.textPrimary,
      displayColor: AppColors.textPrimary,
    );
    final display = GoogleFonts.orbitronTextTheme(base.textTheme).apply(displayColor: AppColors.textPrimary);

    return base.copyWith(
      brightness: b,
      primaryColor: AppColors.primary,
      scaffoldBackgroundColor: Colors.transparent,
      canvasColor: AppColors.surface,
      colorScheme: ColorScheme(
        brightness: b,
        primary: AppColors.primary,
        onPrimary: Colors.white,
        secondary: AppColors.accent,
        onSecondary: dark ? const Color(0xFF02101A) : Colors.white,
        tertiary: AppColors.accentViolet,
        error: AppColors.error,
        onError: Colors.white,
        surface: AppColors.surface,
        onSurface: AppColors.textPrimary,
        outline: AppColors.border,
      ),
      textTheme: body.copyWith(
        displayLarge: display.displayLarge,
        displayMedium: display.displayMedium,
        displaySmall: display.displaySmall,
        headlineLarge: display.headlineLarge?.copyWith(fontSize: 24),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: AppColors.accent),
        actionsIconTheme: IconThemeData(color: AppColors.accent),
        titleTextStyle: GoogleFonts.orbitron(
          color: AppColors.textPrimary,
          fontSize: 17,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.6,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.card,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shadowColor: AppColors.accent.withAlpha(60),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: AppColors.border),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          elevation: 0,
          textStyle: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w700, letterSpacing: 0.6),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.accent,
          side: BorderSide(color: AppColors.borderStrong),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AppColors.accent),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceAlt,
        border: _border(AppColors.border),
        enabledBorder: _border(AppColors.border),
        focusedBorder: _border(AppColors.accent, 1.6),
        errorBorder: _border(AppColors.error),
        focusedErrorBorder: _border(AppColors.error, 1.6),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        hintStyle: TextStyle(color: AppColors.textHint),
        labelStyle: TextStyle(color: AppColors.textSecondary),
        prefixIconColor: AppColors.accent,
        suffixIconColor: AppColors.textSecondary,
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: AppColors.surfaceAlt,
        selectedColor: AppColors.accent.withAlpha(50),
        side: BorderSide(color: AppColors.border),
        labelStyle: TextStyle(color: AppColors.textPrimary),
        checkmarkColor: AppColors.accent,
      ),
      dialogTheme: DialogThemeData(backgroundColor: AppColors.surface, surfaceTintColor: Colors.transparent),
      bottomSheetTheme: BottomSheetThemeData(backgroundColor: AppColors.surface, surfaceTintColor: Colors.transparent),
      drawerTheme: DrawerThemeData(backgroundColor: dark ? const Color(0xF0070C1F) : const Color(0xF7F5F8FF), surfaceTintColor: Colors.transparent),
      popupMenuTheme: PopupMenuThemeData(color: AppColors.surface, surfaceTintColor: Colors.transparent),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
      tabBarTheme: TabBarThemeData(
        labelColor: AppColors.accent,
        unselectedLabelColor: AppColors.textSecondary,
        indicatorColor: AppColors.accent,
        dividerColor: Colors.transparent,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? AppColors.accent : AppColors.textSecondary),
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? AppColors.accent.withAlpha(70) : AppColors.surfaceAlt),
      ),
      listTileTheme: ListTileThemeData(iconColor: AppColors.accent, textColor: AppColors.textPrimary),
      iconTheme: IconThemeData(color: AppColors.textPrimary, size: 22),
      dividerTheme: DividerThemeData(color: AppColors.border, thickness: 1),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: AppColors.accent),
    );
  }

  static ThemeData _buildFor(bool dark) {
    final previous = AppColors.isDark;
    AppColors.isDark = dark;
    final theme = _build();
    AppColors.isDark = previous;
    return theme;
  }

  /// 2050 light: bright frosted glass with deep navy text.
  static final ThemeData lightTheme = _buildFor(false);

  /// 2050 dark: deep space control room with neon accents.
  static final ThemeData darkTheme = _buildFor(true);

  static Color getRoleColor(String role) => AppColors.getRoleColor(role);
  static Color getStatusColor(String status) => AppColors.getStatusColor(status);
}
