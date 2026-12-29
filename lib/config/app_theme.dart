import 'package:flutter/material.dart';

class AppTheme {
  // Default fallback
  static const Color defaultSeedColor = Color(0xFF00E5FF);

  static const Color warmSeedColor = Colors.orange;
  static const Color coolSeedColor = Color(0xFF00E5FF);

  static Color getThemeColor(String type) {
    if (type == 'warm') {
      return warmSeedColor;
    }
    return coolSeedColor;
  }

  static ThemeData lightTheme(Color seedColor) {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: seedColor,
        brightness: Brightness.light,
        primary: seedColor,
        secondary: seedColor,
      ),
      useMaterial3: true,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        scrolledUnderElevation: 0,
      ),
    );
  }

  static ThemeData darkTheme(Color seedColor) {
    return ThemeData(
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: seedColor,
        brightness: Brightness.dark,
        primary: seedColor,
        secondary: seedColor,
      ),
      useMaterial3: true,
      // Let Material 3 handle the background colors (usually a dark grey)
      appBarTheme: const AppBarTheme(
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent, // Or let it be default
      ),
    );
  }

  static ThemeMode getThemeMode(String mode) {
    switch (mode) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }
}
