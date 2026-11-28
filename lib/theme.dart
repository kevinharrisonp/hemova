import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Hemova Clinical design tokens (from DESIGN.md).
class HC {
  static const surface = Color(0xFFF8F9FA);
  static const surfaceContainer = Color(0xFFEDEEEF);
  static const surfaceContainerLow = Color(0xFFF3F4F5);
  static const surfaceContainerHigh = Color(0xFFE7E8E9);
  static const surfaceContainerHighest = Color(0xFFE1E3E4);
  static const white = Color(0xFFFFFFFF);
  static const onSurface = Color(0xFF191C1D);
  static const onSurfaceVariant = Color(0xFF5D3F3B);
  static const outlineVariant = Color(0xFFE6BDB6);
  static const primary = Color(0xFF8F0000);
  static const primaryContainer = Color(0xFFBC0000);
  static const primaryFixed = Color(0xFFFFDAD4);
  static const secondary = Color(0xFF006E25);
  static const success = Color(0xFF28A745);
  static const error = Color(0xFFBA1A1A);
  static const errorContainer = Color(0xFFFFDAD6);
  static const tertiaryContainer = Color(0xFF5C5C5C);

  static const double margin = 16;
  static const double gap = 16;
  static const double sectionGap = 32;

  static List<BoxShadow> cardShadow = [
    BoxShadow(
        color: const Color(0xFFBC0000).withOpacity(0.04),
        blurRadius: 8,
        offset: const Offset(0, 2)),
  ];
  static List<BoxShadow> softShadow = [
    BoxShadow(
        color: Colors.black.withOpacity(0.04),
        blurRadius: 16,
        offset: const Offset(0, 2)),
  ];
  static List<BoxShadow> buttonShadow = [
    BoxShadow(
        color: const Color(0xFFBC0000).withOpacity(0.2),
        blurRadius: 16,
        offset: const Offset(0, 8)),
  ];
}

TextStyle inter(double size, FontWeight w,
        {Color color = HC.onSurface, double? height, double? letter}) =>
    GoogleFonts.inter(
        fontSize: size,
        fontWeight: w,
        color: color,
        height: height != null ? height / size : null,
        letterSpacing: letter);

class HText {
  static final headlineLgMobile =
      inter(26, FontWeight.w700, height: 32, letter: -0.52);
  static final headlineMd =
      inter(24, FontWeight.w600, height: 32, letter: -0.24);
  static final headlineSm = inter(20, FontWeight.w600, height: 28);
  static final bodyLg = inter(18, FontWeight.w400, height: 28);
  static final bodyMd = inter(16, FontWeight.w400, height: 24);
  static final bodySm = inter(14, FontWeight.w400, height: 20);
  static final labelLg = inter(14, FontWeight.w600, height: 20, letter: 0.28);
  static final labelSm = inter(12, FontWeight.w500, height: 16, letter: 0.6);
  static final bloodDisplay =
      inter(48, FontWeight.w800, height: 48, letter: -1.92);
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: HC.primaryContainer,
      primary: HC.primary,
      onPrimary: Colors.white,
      secondary: HC.secondary,
      error: HC.error,
      surface: HC.surface,
    ),
    scaffoldBackgroundColor: HC.surface,
  );
  return base.copyWith(
    textTheme: GoogleFonts.interTextTheme(base.textTheme),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: const Color(0xFF2E3132),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}
