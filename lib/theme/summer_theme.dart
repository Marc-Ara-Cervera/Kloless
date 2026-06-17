import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SummerTheme {
  // Brand Colors from DESIGN.md (Summer Vitality)
  static const Color primary = Color(0xFFA33D25); // Sunset Orange
  static const Color primaryShadow = Color(0xFF731B06);

  static const Color secondary = Color(0xFF2A6A45); // Mint Green
  static const Color secondaryShadow = Color(0xFF163E25);

  static const Color tertiary = Color(0xFF1B6968); // Pool Blue
  static const Color tertiaryShadow = Color(0xFF0F4343);

  static const Color errorRed = Color(0xFFBA1A1A);
  static const Color errorRedShadow = Color(0xFF83000A);

  static const Color warningOrange = Color(0xFFFF9600);
  static const Color warningOrangeShadow = Color(0xFFE58700);

  static const Color backgroundLight = Color(0xFFF9F9F9); // Neutral Off-White
  static const Color backgroundGrey = Color(0xFFEEEEEE); // Neutral container
  static const Color textDark = Color(0xFF1A1C1C); // On-surface
  static const Color textGrey = Color(0xFF57423D); // On-surface-variant

  static const Color cardShadowColor = Color(0xFFDEC0B9); // Outline-variant

  // Alias de compatibilidad para pantallas no refactorizadas aún
  static const Color pinkWatermelon = primary;
  static const Color yellowSunshine = Color(0xFFFF8264); // Primary Container (Sunset Light)
  static const Color blueOcean = tertiary;
  static const Color greenPalm = secondary;
  static const Color orangeSunset = primary;

  static const Color primaryGreen = secondary;
  static const Color primaryGreenShadow = secondaryShadow;
  static const Color secondaryBlue = tertiary;
  static const Color secondaryBlueShadow = tertiaryShadow;
  static const Color primaryBlue = tertiary;
  static const Color primaryBlueShadow = tertiaryShadow;

  static ThemeData get theme {
    final isTest = Platform.environment.containsKey('FLUTTER_TEST');

    final textTheme = isTest
        ? const TextTheme(
            displayLarge: TextStyle(fontSize: 40, fontWeight: FontWeight.w900, height: 48 / 40, letterSpacing: -0.02 * 40),
            headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, height: 40 / 32),
            headlineMedium: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, height: 32 / 24),
            titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, height: 28 / 20),
            titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, height: 24 / 16),
            bodyLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w400, height: 26 / 18),
            bodyMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, height: 24 / 16),
            bodySmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, height: 20 / 14),
            labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, height: 20 / 14, letterSpacing: 0.01 * 14),
            labelSmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, height: 16 / 12),
          )
        : TextTheme(
            displayLarge: GoogleFonts.montserrat(fontSize: 40, fontWeight: FontWeight.w900, height: 48 / 40, letterSpacing: -0.02 * 40),
            headlineLarge: GoogleFonts.montserrat(fontSize: 32, fontWeight: FontWeight.w700, height: 40 / 32),
            headlineMedium: GoogleFonts.montserrat(fontSize: 24, fontWeight: FontWeight.w700, height: 32 / 24),
            titleLarge: GoogleFonts.plusJakartaSans(fontSize: 20, fontWeight: FontWeight.w600, height: 28 / 20),
            titleMedium: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w700, height: 24 / 16),
            bodyLarge: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w400, height: 26 / 18),
            bodyMedium: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w400, height: 24 / 16),
            bodySmall: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w400, height: 20 / 14),
            labelLarge: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w600, height: 20 / 14, letterSpacing: 0.01 * 14),
            labelSmall: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w700, height: 16 / 12),
          );

    return ThemeData(
      primaryColor: primary,
      scaffoldBackgroundColor: backgroundLight,
      colorScheme: const ColorScheme.light(
        primary: primary,
        secondary: secondary,
        error: errorRed,
        surface: backgroundLight,
      ),
      textTheme: textTheme.apply(
        bodyColor: textDark,
        displayColor: textDark,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: backgroundLight,
        foregroundColor: textDark,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: isTest
            ? const TextStyle(color: textDark, fontSize: 20, fontWeight: FontWeight.bold)
            : GoogleFonts.montserrat(color: textDark, fontSize: 20, fontWeight: FontWeight.bold),
        iconTheme: const IconThemeData(color: textGrey),
      ),
    );
  }
}

class WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    var path = Path();
    path.lineTo(0, size.height - 40);
    
    var firstControlPoint = Offset(size.width / 4, size.height);
    var firstEndPoint = Offset(size.width / 2, size.height - 40);
    path.quadraticBezierTo(firstControlPoint.dx, firstControlPoint.dy, 
        firstEndPoint.dx, firstEndPoint.dy);
        
    var secondControlPoint = Offset(size.width * 3 / 4, size.height - 80);
    var secondEndPoint = Offset(size.width, size.height - 40);
    path.quadraticBezierTo(secondControlPoint.dx, secondControlPoint.dy, 
        secondEndPoint.dx, secondEndPoint.dy);
        
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class SunPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = SummerTheme.yellowSunshine
      ..style = PaintingStyle.fill;
    
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 4;
    
    canvas.drawCircle(center, radius, paint);
    
    final rayPaint = Paint()
      ..color = SummerTheme.orangeSunset
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
      
    for (int i = 0; i < 8; i++) {
      canvas.drawLine(
        Offset(center.dx, center.dy - radius - 10),
        Offset(center.dx, center.dy - radius - 30),
        rayPaint,
      );
      canvas.translate(center.dx, center.dy);
      canvas.rotate(3.14159 / 4);
      canvas.translate(-center.dx, -center.dy);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
