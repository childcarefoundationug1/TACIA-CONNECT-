import 'package:flutter/material.dart';

abstract final class Brand {
  static const purple = Color(0xFF32106B);
  static const deepPurple = Color(0xFF1D0845);
  static const red = Color(0xFFE84150);
  static const background = Color(0xFFF7F5FA);
  static const ink = Color(0xFF211A2D);
  static const muted = Color(0xFF716B79);
  static const border = Color(0xFFEAE5F0);

  static ThemeData theme() => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: background,
    colorScheme: ColorScheme.fromSeed(seedColor: purple, primary: purple, secondary: red),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: deepPurple,
      elevation: 0,
      centerTitle: false,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: purple, width: 1.5),
      ),
    ),
  );
}
