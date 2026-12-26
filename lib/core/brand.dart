import 'package:flutter/material.dart';

/// TACIA CONNECT — restrained midnight / purple visual system.
abstract final class Brand {
  static const background = Color(0xFF08070D);
  static const backgroundRaised = Color(0xFF0D0B15);
  static const surface = Color(0xFF12101B);
  static const surfaceRaised = Color(0xFF191526);
  static const purple = Color(0xFF7651A8);
  static const purpleBright = Color(0xFF9270C5);
  static const deepPurple = Color(0xFF211632);
  static const red = Color(0xFFB84B61);
  static const ink = Color(0xFFF2EEF8);
  static const muted = Color(0xFFA49AAF);
  static const border = Color(0xFF2A2337);
  static const text = Color(0xFFF2EEF8);

  /// Lightweight glossy surface using gradients, not blur filters.
  static BoxDecoration glassDecoration({
    double radius = 18,
    bool prominent = false,
  }) {
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          const Color(0xFF21182F).withValues(alpha: prominent ? .96 : .88),
          const Color(0xFF120F1C),
          const Color(0xFF09080F),
        ],
      ),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: purpleBright.withValues(alpha: prominent ? .42 : .25),
        width: prominent ? 1.0 : .8,
      ),
      boxShadow: [
        BoxShadow(
          color: purple.withValues(alpha: prominent ? .13 : .07),
          blurRadius: prominent ? 17 : 11,
          spreadRadius: -5,
          offset: const Offset(0, 5),
        ),
      ],
    );
  }

  static ThemeData theme() {
    final scheme = ColorScheme.fromSeed(
      seedColor: purple,
      brightness: Brightness.dark,
      primary: purpleBright,
      secondary: red,
      surface: surface,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      colorScheme: scheme,
      dividerColor: border,
      cardColor: surface,
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        foregroundColor: text,
        elevation: 0,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          color: text,
          fontSize: 18,
          fontWeight: FontWeight.w800,
          letterSpacing: .2,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: purple.withValues(alpha: .22),
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((states) =>
          TextStyle(
            color: states.contains(WidgetState.selected) ? purpleBright : muted,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          )),
        iconTheme: WidgetStateProperty.resolveWith((states) =>
          IconThemeData(
            color: states.contains(WidgetState.selected) ? purpleBright : muted,
            size: 21,
          )),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceRaised,
        hintStyle: const TextStyle(color: muted, fontSize: 13),
        labelStyle: const TextStyle(color: muted),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: purpleBright, width: 1.3),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: purple,
          foregroundColor: Colors.white,
          disabledBackgroundColor: surfaceRaised,
          disabledForegroundColor: muted,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: purpleBright,
          side: const BorderSide(color: border),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surfaceRaised,
        selectedColor: purple.withValues(alpha: .28),
        disabledColor: surface,
        side: const BorderSide(color: border),
        labelStyle: const TextStyle(color: text, fontWeight: FontWeight.w600),
        secondaryLabelStyle: const TextStyle(color: purpleBright),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: surfaceRaised,
        contentTextStyle: TextStyle(color: text),
        behavior: SnackBarBehavior.floating,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: purpleBright),
      textTheme: Typography.material2021(platform: TargetPlatform.android).white.apply(
        bodyColor: text,
        displayColor: text,
      ),
    );
  }
}
