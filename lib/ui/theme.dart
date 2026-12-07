import 'package:flutter/material.dart';

class TuwenColors {
  static const bg = Color(0xFF0B1020);
  static const panel = Color(0xFF121A2F);
  static const chip = Color(0xFF1C2744);
  static const text = Color(0xFFEEF2FF);
  static const muted = Color(0xFF93A0BF);
  static const accent = Color(0xFFFF5A7A);
  static const ok = Color(0xFF3DDEA4);
  static const warn = Color(0xFFFFC857);
  static const line = Color(0x14FFFFFF);
}

ThemeData buildTuwenTheme() {
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: TuwenColors.bg,
    colorScheme: const ColorScheme.dark(
      primary: TuwenColors.accent,
      secondary: TuwenColors.ok,
      surface: TuwenColors.panel,
      onSurface: TuwenColors.text,
    ),
  );
  return base.copyWith(
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: TuwenColors.text,
      elevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: TuwenColors.panel,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: TuwenColors.line),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: TuwenColors.chip,
      hintStyle: const TextStyle(color: TuwenColors.muted),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: TuwenColors.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: TuwenColors.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: TuwenColors.accent),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: TuwenColors.accent,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: TuwenColors.text,
        minimumSize: const Size.fromHeight(44),
        side: const BorderSide(color: TuwenColors.line),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
  );
}
