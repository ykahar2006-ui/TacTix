import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color pitchGreen = Color(0xFF1B5E20);
  static const Color pitchGreenLight = Color(0xFF2E7D32);
  static const Color pitchLine = Color(0xFFE8F5E9);
  static const Color accentGold = Color(0xFFFFD600);
  static const Color accentOrange = Color(0xFFFF6D00);
  static const Color accentRed = Color(0xFFD50000);
  static const Color accentBlue = Color(0xFF0288D1);
  static const Color bgDark = Color(0xFF0A0E1A);
  static const Color bgCard = Color(0xFF111827);
  static const Color bgSurface = Color(0xFF1C2333);
  static const Color bgElevated = Color(0xFF243040);
  static const Color textPrimary = Color(0xFFF1F5F9);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFF475569);
  static const Color borderColor = Color(0xFF2D3748);
  static const Color dividerColor = Color(0xFF1E2A3B);
  static const Color playerHome = Color(0xFF1565C0);
  static const Color playerGoalkeeper = Color(0xFFE65100);

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: accentGold,
        secondary: pitchGreenLight,
        surface: bgCard,
        error: accentRed,
        onPrimary: bgDark,
        onSecondary: textPrimary,
        onSurface: textPrimary,
      ),
      scaffoldBackgroundColor: bgDark,
      cardColor: bgCard,
      dividerColor: dividerColor,
      textTheme: _buildTextTheme(),
      appBarTheme: _buildAppBarTheme(),
      cardTheme: _buildCardTheme(),
      elevatedButtonTheme: _buildElevatedButtonTheme(),
      inputDecorationTheme: _buildInputDecorationTheme(),
      dialogTheme: _buildDialogTheme(),
      snackBarTheme: _buildSnackBarTheme(),
    );
  }

  static TextTheme _buildTextTheme() {
    return TextTheme(
      displayLarge: GoogleFonts.rajdhani(fontSize: 57, fontWeight: FontWeight.w700, color: textPrimary),
      headlineLarge: GoogleFonts.rajdhani(fontSize: 32, fontWeight: FontWeight.w700, color: textPrimary),
      headlineMedium: GoogleFonts.rajdhani(fontSize: 28, fontWeight: FontWeight.w600, color: textPrimary),
      headlineSmall: GoogleFonts.rajdhani(fontSize: 24, fontWeight: FontWeight.w600, color: textPrimary),
      titleLarge: GoogleFonts.rajdhani(fontSize: 22, fontWeight: FontWeight.w600, color: textPrimary),
      titleMedium: GoogleFonts.rajdhani(fontSize: 16, fontWeight: FontWeight.w600, color: textPrimary),
      titleSmall: GoogleFonts.rajdhani(fontSize: 14, fontWeight: FontWeight.w600, color: textSecondary),
      bodyLarge: GoogleFonts.inter(fontSize: 16, color: textPrimary),
      bodyMedium: GoogleFonts.inter(fontSize: 14, color: textPrimary),
      bodySmall: GoogleFonts.inter(fontSize: 12, color: textSecondary),
      labelLarge: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: textPrimary),
    );
  }

  static AppBarTheme _buildAppBarTheme() => const AppBarTheme(
    backgroundColor: Colors.transparent,
    foregroundColor: textPrimary,
    elevation: 0,
    scrolledUnderElevation: 0,
  );

  static CardTheme _buildCardTheme() => CardTheme(
    color: bgCard,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: borderColor, width: 1),
    ),
  );

  static ElevatedButtonThemeData _buildElevatedButtonTheme() =>
      ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: pitchGreenLight,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      );

  static InputDecorationTheme _buildInputDecorationTheme() =>
      InputDecorationTheme(
        filled: true,
        fillColor: Colors.white.withOpacity(0.08),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: pitchGreenLight, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 14),
        labelStyle: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 14),
      );

  static DialogTheme _buildDialogTheme() => DialogTheme(
    backgroundColor: bgCard,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
  );

  static SnackBarThemeData _buildSnackBarTheme() => SnackBarThemeData(
    backgroundColor: bgElevated,
    contentTextStyle: const TextStyle(color: textPrimary),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    behavior: SnackBarBehavior.floating,
  );
}
