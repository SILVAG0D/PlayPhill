import 'package:flutter/material.dart';

class AppTheme {
  // ── Phil Young's English School brand colours ──────────────────────
  static const Color pyRed    = Color(0xFFE8341A); // primary CTA red
  static const Color pyCream  = Color(0xFFF0E5D0); // warm cream background
  static const Color pyDark   = Color(0xFF141414); // footer / deep dark
  static const Color pyWhite  = Color(0xFFFFFFFF);
  static const Color pyGray   = Color(0xFF6B6B6B); // secondary text
  static const Color pyLightGray = Color(0xFFD8D2C8); // inactive elements

  static ThemeData get light => ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: pyCream,
        colorScheme: const ColorScheme.light(
          primary: pyRed,
          surface: pyWhite,
          onPrimary: pyWhite,
          onSurface: pyDark,
          onSecondaryContainer: pyRed,
        ),

        // ── App bar ────────────────────────────────────────────────
        appBarTheme: const AppBarTheme(
          backgroundColor: pyCream,
          elevation: 0,
          centerTitle: true,
          foregroundColor: pyDark,
          titleTextStyle: TextStyle(
            color: pyDark,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
          iconTheme: IconThemeData(color: pyDark),
        ),

        // ── Slider ────────────────────────────────────────────────
        sliderTheme: SliderThemeData(
          activeTrackColor: pyRed,
          inactiveTrackColor: pyLightGray,
          thumbColor: pyRed,
          overlayColor: Color(0x1AE8341A),
          trackHeight: 3,
        ),

        // ── Chips ─────────────────────────────────────────────────
        chipTheme: const ChipThemeData(
          backgroundColor: pyWhite,
          selectedColor: pyRed,
          disabledColor: Color(0xFFEAE4DA),
          labelStyle: TextStyle(color: pyDark),
          side: BorderSide(color: pyLightGray),
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        ),

        // ── Icons ─────────────────────────────────────────────────
        iconTheme: const IconThemeData(color: pyDark),

        // ── Text ──────────────────────────────────────────────────
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: pyDark),
          bodyMedium: TextStyle(color: pyGray),
          titleLarge: TextStyle(
            color: pyDark,
            fontWeight: FontWeight.bold,
          ),
        ),

        useMaterial3: true,
      );
}
