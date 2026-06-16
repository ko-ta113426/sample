import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF1565C0);
  static const Color primaryDark = Color(0xFF0D47A1);
  static const Color primaryLight = Color(0xFF42A5F5);
  static const Color background = Color(0xFFEAF2FB);
  static const Color boardBackground = Color(0xFFFFFFFF);
  static const Color gridLine = Color(0xFF90A4AE);
  static const Color blockBorder = Color(0xFF0D47A1);
  static const Color selectedCell = Color(0xFFBBDEFB);
  static const Color peerHighlight = Color(0xFFE3F2FD);
  static const Color sameNumberHighlight = Color(0xFF90CAF9);
  static const Color givenText = Color(0xFF0D47A1);
  static const Color userText = Color(0xFF1976D2);
  static const Color errorText = Color(0xFFD32F2F);
  static const Color effectGlow = Color(0xFF64B5F6);
}

class AppTheme {
  static ThemeData get theme {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: AppColors.background,
    );
    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle:
              const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
