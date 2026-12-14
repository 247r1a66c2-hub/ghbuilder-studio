import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SleepTheme {
  static const Color midnightBg = Color(0xFF0B0F17);
  static const Color surfaceCard = Color(0xFF131A26);
  static const Color surfaceElevated = Color(0xFF1A2333);
  static const Color borderHairline = Color(0x14E2E8F0);
  static const Color textPrimary = Color(0xFFF1F5F9);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color moonAmber = Color(0xFFE8B86D);
  static const Color remIndigo = Color(0xFF7C96C9);
  static const Color deepSlateBlue = Color(0xFF4F6D9A);
  static const Color lightMist = Color(0xFFA8C5DA);
  static const Color awakeCoral = Color(0xFFD98A6C);

  static ThemeData get darkTheme {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: midnightBg,
      colorScheme: const ColorScheme.dark(
        primary: moonAmber,
        secondary: remIndigo,
        surface: surfaceCard,
        onPrimary: midnightBg,
        onSurface: textPrimary,
      ),
      textTheme: GoogleFonts.plusJakartaSansTextTheme(base.textTheme).copyWith(
        displaySmall: GoogleFonts.fraunces(
          fontSize: 32,
          fontWeight: FontWeight.w500,
          color: textPrimary,
          letterSpacing: -0.5,
        ),
        headlineMedium: GoogleFonts.fraunces(
          fontSize: 24,
          fontWeight: FontWeight.w500,
          color: textPrimary,
        ),
        titleMedium: GoogleFonts.plusJakartaSans(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        bodyMedium: GoogleFonts.plusJakartaSans(
          fontSize: 14,
          color: textSecondary,
          height: 1.5,
        ),
      ),
      cardTheme: CardThemeData(
        color: surfaceCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: borderHairline),
        ),
      ),
    );
  }
}
