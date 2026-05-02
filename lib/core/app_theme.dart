import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color primaryColor = Color(0xFF7B61FF);
  static const Color bgStart = Color(0xFF0B0F1A);
  static const Color bgEnd = Color(0xFF1A1040);
  static const Color surfaceColor = Color(0xFF1E1E2E);
  static const double borderRadius = 20.0;

  static BoxShadow get purpleGlow => BoxShadow(
    color: primaryColor.withValues(alpha: 0.3),
    blurRadius: 20,
    spreadRadius: 2,
    offset: const Offset(0, 4),
  );

  static LinearGradient get mainGradient => const LinearGradient(
    colors: [bgStart, bgEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: bgStart,
      colorScheme: const ColorScheme.dark(
        primary: primaryColor,
        secondary: primaryColor,
        surface: Color(0xFF161B2A),
        onSurface: Colors.white,
        onPrimary: Colors.white,
      ),
      textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme),
      cardTheme: CardThemeData(
        color: const Color(0xFF161B2A),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.05), width: 1),
        ),
        elevation: 0,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Color(0xFF0B0F1A),
        selectedItemColor: primaryColor,
        unselectedItemColor: Colors.grey,
        elevation: 0,
      ),
    );
  }
}
