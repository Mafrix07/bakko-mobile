import 'package:flutter/material.dart';

/// Charte de la PWA (bakko-app/src/index.css) : le noir porte tout, le vert dit « tu gagnes »,
/// l'or reste rare. Garder les deux fichiers identiques.
abstract final class BakkoColors {
  static const ink = Color(0xFF0F172A);
  static const ink2 = Color(0xFF1E293B);
  static const muted = Color(0xFF64748B);
  static const faint = Color(0xFF94A3B8);
  static const line = Color(0xFFE6E9EE);
  static const surface = Color(0xFFF4F5F7);
  static const card = Colors.white;
  static const green = Color(0xFF00D26A);
  static const greenInk = Color(0xFF037A42);
  static const greenSoft = Color(0xFFE8F8EF);
  static const gold = Color(0xFFFACC15);
  static const goldInk = Color(0xFF8A5A00);
  static const goldSoft = Color(0xFFFDF6DC);
  static const danger = Color(0xFFE5484D);
  static const dangerSoft = Color(0xFFFDECEC);
  static const disabled = Color(0xFFE3E6EB);
  static const onDisabled = Color(0xFF8A94A6);
  static const photo = Color(0xFFECEEF1);
}

/// Bordure fine + ombre courte.
const cardShadow = [
  BoxShadow(color: Color(0x0F0F172A), spreadRadius: 1),
  BoxShadow(color: Color(0x0A0F172A), offset: Offset(0, 1), blurRadius: 2),
];
const floatShadow = [
  BoxShadow(color: Color(0x0A0F172A), spreadRadius: 1),
  BoxShadow(color: Color(0x4D0F172A), offset: Offset(0, 10), blurRadius: 30, spreadRadius: -14),
];

BoxDecoration cardBox([double radius = 20, Color color = BakkoColors.card]) =>
    BoxDecoration(color: color, borderRadius: BorderRadius.circular(radius), boxShadow: cardShadow);

/// Carte sombre : un aplat d'encre, à peine éclairé par le haut.
BoxDecoration nightBox([double radius = 22]) => BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color.alphaBlend(const Color(0x0DFFFFFF), BakkoColors.ink), BakkoColors.ink],
        stops: const [0, .42],
      ),
    );

/// Écran plein de célébration : encre et une seule lueur verte.
const stageBox = BoxDecoration(
  color: Color(0xFF0B1220),
  gradient: RadialGradient(
    center: Alignment.topCenter,
    radius: 1.1,
    colors: [Color(0xFF09302C), Color(0xFF0B1220)],
    stops: [0, .7],
  ),
);

const fontSans = 'PlusJakartaSans';
const _tabular = [FontFeature.tabularFigures()];

/// Style de texte : taille, graisse, couleur, interligne [h], interlettrage [ls] en em.
TextStyle ts(double size, {int w = 400, Color? c, double h = 1.5, double ls = 0, bool tabular = false}) => TextStyle(
      fontFamily: fontSans,
      fontSize: size,
      fontWeight: FontWeight.values[w ~/ 100 - 1],
      color: c,
      height: h,
      letterSpacing: ls * size,
      leadingDistribution: TextLeadingDistribution.even,
      fontFeatures: tabular ? _tabular : null,
    );

final bakkoTheme = ThemeData(
  fontFamily: fontSans,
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
  splashFactory: NoSplash.splashFactory,
  highlightColor: Colors.transparent,
  textTheme: TextTheme(bodyMedium: ts(16, c: BakkoColors.ink), bodyLarge: ts(16, c: BakkoColors.ink)),
  appBarTheme: AppBarTheme(
    backgroundColor: BakkoColors.surface,
    surfaceTintColor: Colors.transparent,
    titleTextStyle: ts(19, w: 700, c: BakkoColors.ink, ls: -.02),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: BakkoColors.ink,
      minimumSize: const Size.fromHeight(48),
      side: const BorderSide(color: BakkoColors.line),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(14))),
      textStyle: ts(15, w: 600),
    ),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(foregroundColor: BakkoColors.greenInk, textStyle: ts(14, w: 600)),
  ),
  dialogTheme: DialogThemeData(
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(24))),
    titleTextStyle: ts(20, w: 700, c: BakkoColors.ink, h: 1.25, ls: -.02),
    contentTextStyle: ts(14, c: BakkoColors.muted),
  ),
  progressIndicatorTheme: const ProgressIndicatorThemeData(color: BakkoColors.greenInk),
  textSelectionTheme: const TextSelectionThemeData(cursorColor: BakkoColors.ink, selectionHandleColor: BakkoColors.green),
);
