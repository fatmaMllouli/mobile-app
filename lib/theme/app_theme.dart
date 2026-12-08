import 'package:flutter/material.dart';

/// Soft, milky palette: cream, beige and baby pink with gold accents.
class AppColors {
  AppColors._();

  static const Color cream = Color(0xFFFBF6F0); // Main page background
  static const Color beige = Color(0xFFF1E4D3); // Input fills, pills, borders
  static const Color babyPink = Color(0xFFF6D3DA); // Banner & chip highlights
  static const Color blush = Color(0xFFFBE9EC); // Soft accent card surface
  static const Color gold = Color(0xFFC9A24D); // Primary brand & CTA gold
  static const Color goldDark = Color(0xFF9C7A2E); // High-contrast prices/icons
  static const Color brown = Color(0xFF4A3B33); // Primary dark text
  static const Color mutedBrown = Color(0xFF8A7566); // Secondary/helper text
  static const Color heart = Color(0xFFD4537E); // Favorite & delete accent
}

/// Central Material 3 theme shared across every screen in the app.
class AppTheme {
  AppTheme._();

  /// Light boutique theme with serif headings, rounded pill buttons, and
  /// floating dark-brown snackbars.
  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.gold,
      primary: AppColors.gold,
      secondary: AppColors.babyPink,
      surface: AppColors.cream,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.cream,
      textTheme: ThemeData.light().textTheme.apply(
            bodyColor: AppColors.brown,
            displayColor: AppColors.brown,
          ),
      // Global style for the top toolbar (AppBar) across all screens:
      // cream background, centered uppercase serif title, and no drop shadow.
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.cream,
        foregroundColor: AppColors.brown,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: 'serif',
          fontSize: 21,
          letterSpacing: 2,
          color: AppColors.brown,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.gold,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.goldDark,
          side: const BorderSide(color: AppColors.gold),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AppColors.goldDark),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: AppColors.brown,
        contentTextStyle: TextStyle(color: Colors.white),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
