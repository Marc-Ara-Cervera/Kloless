import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Brand Colors from DESIGN.md
  static const Color primary = Color(0xFFA33D25);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFFFF8264);
  static const Color onPrimaryContainer = Color(0xFF731B06);
  
  static const Color secondary = Color(0xFF2A6A45);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFAEF2C2);
  static const Color onSecondaryContainer = Color(0xFF30704A);

  static const Color tertiary = Color(0xFF1B6968);
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color tertiaryContainer = Color(0xFF6CB2B0);
  static const Color onTertiaryContainer = Color(0xFF004343);

  static const Color background = Color(0xFFF9F9F9);
  static const Color onBackground = Color(0xFF1A1C1C);
  
  static const Color surface = Color(0xFFF9F9F9);
  static const Color onSurface = Color(0xFF1A1C1C);
  static const Color surfaceVariant = Color(0xFFE2E2E2);
  static const Color onSurfaceVariant = Color(0xFF57423D);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainer = Color(0xFFEEEEEE);
  static const Color surfaceContainerHigh = Color(0xFFE8E8E8);
  
  static const Color outline = Color(0xFF8A716C);
  static const Color outlineVariant = Color(0xFFDEC0B9);
  
  static const Color error = Color(0xFFBA1A1A);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF93000A);

  static ThemeData get lightTheme {
    final baseTextTheme = GoogleFonts.plusJakartaSansTextTheme();
    final displayFont = GoogleFonts.montserrat();
    final bodyFont = GoogleFonts.plusJakartaSans();

    return ThemeData(
      useMaterial3: true,
      colorScheme: const ColorScheme(
        brightness: Brightness.light,
        primary: primary,
        onPrimary: onPrimary,
        primaryContainer: primaryContainer,
        onPrimaryContainer: onPrimaryContainer,
        secondary: secondary,
        onSecondary: onSecondary,
        secondaryContainer: secondaryContainer,
        onSecondaryContainer: onSecondaryContainer,
        tertiary: tertiary,
        onTertiary: onTertiary,
        tertiaryContainer: tertiaryContainer,
        onTertiaryContainer: onTertiaryContainer,
        background: background,
        onBackground: onBackground,
        surface: surface,
        onSurface: onSurface,
        surfaceVariant: surfaceVariant,
        onSurfaceVariant: onSurfaceVariant,
        outline: outline,
        outlineVariant: outlineVariant,
        error: error,
        onError: onError,
        errorContainer: errorContainer,
        onErrorContainer: onErrorContainer,
      ),
      scaffoldBackgroundColor: background,
      textTheme: baseTextTheme.copyWith(
        displayLarge: displayFont.copyWith(fontSize: 40, fontWeight: FontWeight.w900, letterSpacing: -0.8), // display
        headlineLarge: displayFont.copyWith(fontSize: 32, fontWeight: FontWeight.w700), // headline-lg
        headlineMedium: displayFont.copyWith(fontSize: 24, fontWeight: FontWeight.w700), // headline-md
        titleLarge: bodyFont.copyWith(fontSize: 20, fontWeight: FontWeight.w600), // title-lg
        bodyLarge: bodyFont.copyWith(fontSize: 18, fontWeight: FontWeight.w400), // body-lg
        bodyMedium: bodyFont.copyWith(fontSize: 16, fontWeight: FontWeight.w400), // body-md
        labelLarge: bodyFont.copyWith(fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 0.14), // label-lg
        labelSmall: bodyFont.copyWith(fontSize: 12, fontWeight: FontWeight.w700), // label-sm
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          minimumSize: const Size(double.infinity, 56), // Oversized 56px height
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(9999), // full pill shape
          ),
          textStyle: bodyFont.copyWith(fontSize: 16, fontWeight: FontWeight.w600),
          elevation: 0,
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24), // rounded-2xl to rounded-3xl
          side: const BorderSide(color: outlineVariant, width: 1),
        ),
      ),
    );
  }
}
