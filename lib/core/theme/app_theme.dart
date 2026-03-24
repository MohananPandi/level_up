import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const bg       = Color(0xFF080C14);
  static const bg2      = Color(0xFF0D1420);
  static const bg3      = Color(0xFF111D2E);
  static const card     = Color(0xFF0F1A2B);
  static const neon     = Color(0xFF00F5A0);
  static const neon2    = Color(0xFF00D9F5);
  static const purple   = Color(0xFF7B2FFF);
  static const accent   = Color(0xFFF5A623);
  static const danger   = Color(0xFFFF6B6B);
  static const text     = Color(0xFFE0EEFF);
  static const muted    = Color(0xFF4A6080);
  static const border   = Color(0xFF1A2E44);
}

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.bg2,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.neon,
        secondary: AppColors.neon2,
        surface: AppColors.card,
        error: AppColors.danger,
      ),
      textTheme: GoogleFonts.rajdhaniTextTheme(
        const TextTheme(
          displayLarge: TextStyle(color: AppColors.text),
          bodyLarge:    TextStyle(color: AppColors.text),
          bodyMedium:   TextStyle(color: AppColors.text),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: AppColors.text),
      ),
      useMaterial3: true,
    );
  }
}
