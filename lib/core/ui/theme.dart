import 'package:flutter/material.dart';

/// Charte de la PWA : le noir porte tout, le vert dit « tu gagnes », l'or reste rare.
abstract final class BakkoColors {
  static const ink = Color(0xFF0F172A);
  static const muted = Color(0xFF64748B);
  static const line = Color(0xFFE6E9EE);
  static const surface = Color(0xFFF4F5F7);
  static const green = Color(0xFF00D26A);
  static const greenInk = Color(0xFF037A42);
  static const greenSoft = Color(0xFFE8F8EF);
  static const goldInk = Color(0xFF8A5A00);
  static const goldSoft = Color(0xFFFDF6DC);
  static const danger = Color(0xFFC9363B);
  static const dangerSoft = Color(0xFFFDECEC);
}

const _radius = BorderRadius.all(Radius.circular(16));

/// Police du système : aucun fichier à charger avant le premier rendu.
final bakkoTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: BakkoColors.green).copyWith(
    primary: BakkoColors.green,
    onPrimary: BakkoColors.ink,
    secondary: BakkoColors.ink,
    surface: Colors.white,
    onSurface: BakkoColors.ink,
    onSurfaceVariant: BakkoColors.muted,
    error: BakkoColors.danger,
    outlineVariant: BakkoColors.line,
  ),
  scaffoldBackgroundColor: BakkoColors.surface,
  splashFactory: InkRipple.splashFactory,
  appBarTheme: const AppBarTheme(
    backgroundColor: BakkoColors.surface,
    surfaceTintColor: Colors.transparent,
    titleTextStyle: TextStyle(color: BakkoColors.ink, fontSize: 18, fontWeight: FontWeight.w700),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(54),
      shape: const RoundedRectangleBorder(borderRadius: _radius),
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: BakkoColors.ink,
      minimumSize: const Size.fromHeight(50),
      side: const BorderSide(color: BakkoColors.line),
      shape: const RoundedRectangleBorder(borderRadius: _radius),
      textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
    ),
  ),
  textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: BakkoColors.greenInk)),
  inputDecorationTheme: const InputDecorationTheme(
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(borderRadius: _radius, borderSide: BorderSide(color: BakkoColors.line)),
    enabledBorder: OutlineInputBorder(borderRadius: _radius, borderSide: BorderSide(color: BakkoColors.line)),
    focusedBorder: OutlineInputBorder(borderRadius: _radius, borderSide: BorderSide(color: BakkoColors.ink, width: 2)),
  ),
  navigationBarTheme: const NavigationBarThemeData(backgroundColor: Colors.white, indicatorColor: BakkoColors.greenSoft),
  progressIndicatorTheme: const ProgressIndicatorThemeData(color: BakkoColors.greenInk),
);
