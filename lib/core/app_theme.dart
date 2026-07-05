import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Premium Obsidian & Ember Orange Brand Identity
  static const Color bgLight = Color(0xFF08090D);       // Obsidian Black Background
  static const Color surface = Color(0xFF13161F);       // Carbon Gray Card Surface
  static const Color primary = Color(0xFFFF5200);       // Vibrant Ember Orange
  static const Color accent = Color(0xFFFFB000);        // Forge Gold/Amber
  static const Color textPrimary = Color(0xFFF5F6F8);    // Frost White Text
  static const Color textSecondary = Color(0xFF8E95A5);  // Muted Slate Text
  static const Color border = Color(0xFF1E2230);         // Thin Carbon Border

  // Stats Card Accents (Neon Highlights)
  static const Color accentPurple = Color(0xFF9F72FF);
  static const Color accentOrange = Color(0xFFFF8E3C);
  static const Color accentRed = Color(0xFFFF4D4D);
  static const Color accentBlue = Color(0xFF00E5FF);     // Cyber Teal

  // Soft Pastel/Dark Glass Tint Helpers
  static const Color pastelPurple = Color(0xFF1E1832);
  static const Color pastelGreen = Color(0xFF13281E);
  static const Color pastelOrange = Color(0xFF281E15);
  static const Color pastelBlue = Color(0xFF112630);

  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.dark, // High-fidelity dark mode
      scaffoldBackgroundColor: bgLight,
      primaryColor: primary,
      cardColor: surface,
      dividerColor: border,
      colorScheme: const ColorScheme.dark(
        primary: primary,
        secondary: accent,
        surface: surface,
        background: bgLight,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: bgLight,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: textPrimary),
        titleTextStyle: GoogleFonts.poppins(
          color: textPrimary,
          fontSize: 22,
          fontWeight: FontWeight.bold,
          letterSpacing: -0.5,
        ),
      ),
      textTheme: TextTheme(
        displayLarge: GoogleFonts.poppins(
          color: textPrimary,
          fontSize: 28,
          fontWeight: FontWeight.bold,
          letterSpacing: -0.5,
        ),
        titleLarge: GoogleFonts.poppins(
          color: textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.bold,
          letterSpacing: -0.2,
        ),
        titleMedium: GoogleFonts.poppins(
          color: textPrimary,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: GoogleFonts.inter(
          color: textPrimary,
          fontSize: 15,
        ),
        bodyMedium: GoogleFonts.inter(
          color: textSecondary,
          fontSize: 13,
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: primary,
        unselectedItemColor: textSecondary,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          textStyle: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 14),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(100), // Pill buttons
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: border, width: 1),
        ),
      ),
    );
  }
}
