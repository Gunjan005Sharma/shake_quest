// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design tokens for ShakeQuest's kinetic neo-arcade visual language.
abstract final class ShakeQuestColors {
  static const obsidian = Color(0xFF0D0F14);
  static const surfaceDark = Color(0xFF171A22);
  static const gridLine = Color(0xFF232836);
  static const voltageLime = Color(0xFFD8FF2B);
  static const voltageLimeDark = Color(0xFFB4DB00);
  static const paper = Color(0xFFF7F4EA);
  static const ink = Color(0xFF111318);
  static const mutedInk = Color(0xFF565B68);
  static const subtleLight = Color(0xFFB5BAC7);
  static const coral = Color(0xFFFF5A36);
  static const coralSoft = Color(0xFFFFEAE4);
  static const teal = Color(0xFF2EF2C9);
}

abstract final class ShakeQuestTheme {
  static ThemeData build() {
    final baseTextTheme = GoogleFonts.plusJakartaSansTextTheme(
      ThemeData.dark().textTheme,
    );

    final colorScheme = const ColorScheme.dark(
      primary: ShakeQuestColors.voltageLime,
      onPrimary: ShakeQuestColors.ink,
      secondary: ShakeQuestColors.teal,
      onSecondary: ShakeQuestColors.ink,
      error: ShakeQuestColors.coral,
      onError: ShakeQuestColors.paper,
      surface: ShakeQuestColors.obsidian,
      onSurface: ShakeQuestColors.paper,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: ShakeQuestColors.obsidian,
      textTheme: baseTextTheme.copyWith(
        displayLarge: GoogleFonts.unbounded(
          fontSize: 44,
          fontWeight: FontWeight.w900,
          height: 0.96,
          letterSpacing: -1.5,
          color: ShakeQuestColors.paper,
        ),
        displayMedium: GoogleFonts.unbounded(
          fontSize: 30,
          fontWeight: FontWeight.w800,
          height: 1.05,
          letterSpacing: -0.8,
          color: ShakeQuestColors.paper,
        ),
        titleLarge: GoogleFonts.unbounded(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
          color: ShakeQuestColors.ink,
        ),
        bodyLarge: GoogleFonts.plusJakartaSans(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: ShakeQuestColors.ink,
        ),
        bodyMedium: GoogleFonts.plusJakartaSans(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: ShakeQuestColors.subtleLight,
        ),
        labelLarge: GoogleFonts.unbounded(
          fontSize: 14,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.6,
          color: ShakeQuestColors.ink,
        ),
      ),
    );
  }
}

/// Hard-offset ink border shadow used on tactile cards and buttons.
BoxDecoration neoCardDecoration({
  Color fill = ShakeQuestColors.paper,
  Color borderColor = ShakeQuestColors.ink,
  Color shadowColor = ShakeQuestColors.voltageLime,
  double radius = 20,
  double borderWidth = 3,
  Offset shadowOffset = const Offset(7, 7),
}) {
  return BoxDecoration(
    color: fill,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: borderColor, width: borderWidth),
    boxShadow: [
      BoxShadow(
        color: shadowColor,
        offset: shadowOffset,
        blurRadius: 0,
      ),
    ],
  );
}
