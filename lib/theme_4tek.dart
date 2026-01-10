import 'package:flutter/material.dart';

class AppColors {
  static const Color bg = Color(0xFF0B0F1A);       // --bg
  static const Color surface = Color(0xFF121826);  // --surface
  static const Color card = Color(0xFF1A2234);     // --card
  static const Color text = Color(0xFFE6EAF2);     // --text
  static const Color muted = Color(0xFF9AA3B2);    // --muted
  static const Color primary = Color(0xFF4F46E5);  // --primary
  static const Color accent = Color(0xFF22D3EE);   // --accent
  static const Color ok = Color(0xFF10B981);       // --ok
  static const Color warn = Color(0xFFF59E0B);     // --warn
  static const Color danger = Color(0xFFEF4444);   // --danger
}

ThemeData build4tekTheme() {
  final base = ThemeData.dark();
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.bg,
    primaryColor: AppColors.primary,
    colorScheme: base.colorScheme.copyWith(
      primary: AppColors.primary,
      secondary: AppColors.accent,
      surface: AppColors.surface,
      background: AppColors.bg,
      error: AppColors.danger,
    ),
    textTheme: base.textTheme.apply(
      bodyColor: AppColors.text,
      displayColor: AppColors.text,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.bg,
      foregroundColor: AppColors.text,
      elevation: 0,
    ),
    cardColor: AppColors.card,
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: Colors.white.withOpacity(0.08),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: Colors.white.withOpacity(0.08),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: AppColors.accent,
        ),
      ),
    ),
  );
}
