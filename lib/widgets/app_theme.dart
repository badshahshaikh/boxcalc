import 'package:flutter/material.dart';

/// The dark/gold palette from the UI reference (look only, no logic copied).
abstract final class AppPalette {
  static const background = Color(0xFF1D1A17);
  static const surface = Color(0xFF2A2623);
  static const surface2 = Color(0xFF34302B);
  static const line = Color(0xFF3D3731);
  static const gold = Color(0xFFE0A63A);
  static const goldInk = Color(0xFF1D1A17);
  static const foreground = Color(0xFFF3ECE2);
  static const muted = Color(0xFFA79D90);
  static const brown = Color(0xFFB9854F);
  static const white = Color(0xFFF4F1EC);
  static const red = Color(0xFFC8452F);
  static const danger = Color(0xFFF07A66);
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppPalette.background,
    colorScheme: const ColorScheme.dark(
      primary: AppPalette.gold,
      onPrimary: AppPalette.goldInk,
      surface: AppPalette.surface,
      onSurface: AppPalette.foreground,
      error: AppPalette.danger,
    ),
    fontFamily: 'Inter',
  );

  return base.copyWith(
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppPalette.surface,
      labelStyle: const TextStyle(color: AppPalette.muted, fontSize: 13),
      hintStyle: const TextStyle(color: AppPalette.muted),
      errorStyle: const TextStyle(color: AppPalette.danger),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppPalette.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppPalette.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppPalette.gold, width: 1.5),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppPalette.gold,
        foregroundColor: AppPalette.goldInk,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
      ),
    ),
  );
}
