import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PeaceBankTheme {
  static const sage = Color(0xFFA8D5BA);
  static const skyBlue = Color(0xFFB8D4E3);
  static const offWhite = Color(0xFFF5F0EB);
  static const charcoal = Color(0xFF2C3E50);
  static const coral = Color(0xFFE8A87C);
  static const deepNavy = Color(0xFF1A1A2E);

  static Color statusColor(double balance) {
    if (balance > 30) return sage;
    if (balance > 10) return const Color(0xFFE8D5A0);
    if (balance > 0) return coral;
    return const Color(0xFFE07A5F);
  }

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.light(
        primary: sage,
        secondary: skyBlue,
        surface: offWhite,
        onPrimary: charcoal,
        onSecondary: charcoal,
        onSurface: charcoal,
        error: coral,
      ),
      scaffoldBackgroundColor: offWhite,
      textTheme: GoogleFonts.nunitoTextTheme().apply(
        bodyColor: charcoal,
        displayColor: charcoal,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: sage.withValues(alpha: 0.3),
        labelTextStyle: WidgetStateProperty.all(
          GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ),
      cardTheme: CardTheme(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        color: Colors.white,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: sage,
          foregroundColor: charcoal,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          textStyle: GoogleFonts.nunito(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.dark(
        primary: sage,
        secondary: skyBlue,
        surface: deepNavy,
        onPrimary: charcoal,
        onSecondary: charcoal,
        onSurface: Colors.white,
        error: coral,
      ),
      scaffoldBackgroundColor: deepNavy,
      textTheme:
          GoogleFonts.nunitoTextTheme(ThemeData.dark().textTheme).apply(
        bodyColor: Colors.white,
        displayColor: Colors.white,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xFF16213E),
        indicatorColor: sage.withValues(alpha: 0.3),
        labelTextStyle: WidgetStateProperty.all(
          GoogleFonts.nunito(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
      cardTheme: CardTheme(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        color: const Color(0xFF16213E),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: sage,
          foregroundColor: charcoal,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          textStyle: GoogleFonts.nunito(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        filled: true,
        fillColor: const Color(0xFF16213E),
      ),
    );
  }
}
