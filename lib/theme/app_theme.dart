import 'package:flutter/material.dart';

/// Tema aplikasi Pantau Gempa: biru tua yang tenang dengan aksen jingga.
class AppTheme {
  AppTheme._();

  static const Color primary = Color(0xFF1F3A5F);
  static const Color primaryLight = Color(0xFF2F5D8A);
  static const Color accent = Color(0xFFE76F51);
  static const Color background = Color(0xFFF4F6FA);

  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        primary: primary,
        secondary: accent,
        surface: background,
      ),
      scaffoldBackgroundColor: background,
      appBarTheme: const AppBarTheme(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        centerTitle: false,
      ),
    );
  }
}
