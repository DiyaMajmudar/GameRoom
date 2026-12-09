import 'package:flutter/material.dart';

class AppColors {
  static const background = Color(0xFF0F1220);
  static const surface = Color(0xFF1A1F35);
  static const border = Color(0xFF2E3554);
  static const textPrimary = Color(0xFFF2F4FF);
  static const textMuted = Color(0xFF8A90AD);
  static const playerX = Color(0xFF4C9AFF);
  static const playerO = Color(0xFFFF9F43);
  static const win = Color(0xFF3DD68C);
  static const loss = Color(0xFFFF6B6B);
}

class AppTheme {
  static ThemeData get dark {
    final outline = OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppColors.border),
    );

    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.playerX,
        secondary: AppColors.playerO,
        surface: AppColors.surface,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: outline,
        enabledBorder: outline,
        focusedBorder: outline.copyWith(
          borderSide: const BorderSide(color: AppColors.playerX),
        ),
        hintStyle: const TextStyle(color: AppColors.textMuted),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.playerX,
          foregroundColor: AppColors.background,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}