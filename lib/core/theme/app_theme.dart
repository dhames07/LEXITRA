import 'package:flutter/material.dart';

class LexitraPalette {
  static const Color midnight = Color(0xFF12172B);
  static const Color midnightSoft = Color(0xFF1B2340);
  static const Color violet = Color(0xFF8A72F7);
  static const Color violetBright = Color(0xFFA99BFF);
  static const Color mint = Color(0xFF53D6B1);
  static const Color gold = Color(0xFFF4C96B);
  static const Color coral = Color(0xFFFF8C87);
  static const Color paper = Color(0xFFF5F4FA);
  static const Color ink = Color(0xFF20233A);
}

class LexitraTheme {
  static ThemeData dark() {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: LexitraPalette.violet,
      brightness: Brightness.dark,
      surface: const Color(0xFF1A2037),
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: LexitraPalette.midnight,
      cardColor: LexitraPalette.midnightSoft,
      fontFamily: 'sans-serif',
      appBarTheme: const AppBarTheme(
        backgroundColor: LexitraPalette.midnight,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      textTheme: ThemeData.dark().textTheme.apply(bodyColor: const Color(0xFFF7F6FF), displayColor: const Color(0xFFF7F6FF)),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF303858),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  static ThemeData light() {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: LexitraPalette.violet,
      brightness: Brightness.light,
      surface: Colors.white,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: LexitraPalette.paper,
      cardColor: Colors.white,
      fontFamily: 'sans-serif',
      appBarTheme: const AppBarTheme(
        backgroundColor: LexitraPalette.paper,
        foregroundColor: LexitraPalette.ink,
        elevation: 0,
        centerTitle: false,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
