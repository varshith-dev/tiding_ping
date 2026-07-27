import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class BrutalistColors {
  static const Color yellow = Color(0xFFFFE600);
  static const Color lime = Color(0xFFA3FF00);
  static const Color acidGreen = Color(0xFFA3FF00);
  static const Color cyan = Color(0xFF00E5FF);
  static const Color crimson = Color(0xFFFF2A54);
  static const Color purple = Color(0xFFB55FE6);
  static const Color orange = Color(0xFFFF6B00);
  
  static const Color bgLight = Color(0xFFF4F4F0);
  static const Color bgDark = Color(0xFF141414);
  
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF1E1E1E);
  
  static const Color borderBlack = Color(0xFF000000);
  static const Color borderWhite = Color(0xFFFFFFFF);
  
  static const Color textBlack = Color(0xFF000000);
  static const Color textWhite = Color(0xFFFFFFFF);
  static const Color textMuted = Color(0xFF666666);
}

class BrutalistTheme {
  static double borderWidth = 3.0;
  static Offset shadowOffset = const Offset(4, 4);

  static BoxDecoration cardDecoration({
    Color backgroundColor = BrutalistColors.surfaceLight,
    Color borderColor = BrutalistColors.borderBlack,
    double borderWidth = 3.0,
    Offset shadowOffset = const Offset(4, 4),
    Color shadowColor = BrutalistColors.borderBlack,
    double borderRadius = 0.0,
  }) {
    return BoxDecoration(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(color: borderColor, width: borderWidth),
      boxShadow: shadowOffset != Offset.zero
          ? [
              BoxShadow(
                color: shadowColor,
                offset: shadowOffset,
                blurRadius: 0,
              ),
            ]
          : [],
    );
  }

  static ThemeData lightTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: BrutalistColors.bgLight,
      colorScheme: const ColorScheme.light(
        primary: BrutalistColors.yellow,
        secondary: BrutalistColors.cyan,
        surface: BrutalistColors.surfaceLight,
        error: BrutalistColors.crimson,
        onPrimary: BrutalistColors.textBlack,
        onSecondary: BrutalistColors.textBlack,
        onSurface: BrutalistColors.textBlack,
      ),
      textTheme: TextTheme(
        displayLarge: GoogleFonts.spaceGrotesk(
          fontSize: 32,
          fontWeight: FontWeight.w900,
          color: BrutalistColors.textBlack,
          letterSpacing: -1.0,
        ),
        headlineMedium: GoogleFonts.spaceGrotesk(
          fontSize: 24,
          fontWeight: FontWeight.w800,
          color: BrutalistColors.textBlack,
          letterSpacing: -0.5,
        ),
        titleLarge: GoogleFonts.spaceGrotesk(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: BrutalistColors.textBlack,
        ),
        bodyLarge: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: BrutalistColors.textBlack,
        ),
        bodyMedium: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: BrutalistColors.textBlack,
        ),
        labelLarge: GoogleFonts.robotoMono(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.0,
          color: BrutalistColors.textBlack,
        ),
        labelSmall: GoogleFonts.robotoMono(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: BrutalistColors.textMuted,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: BrutalistColors.yellow,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: BrutalistColors.textBlack, size: 24),
        titleTextStyle: GoogleFonts.spaceGrotesk(
          fontSize: 22,
          fontWeight: FontWeight.w900,
          color: BrutalistColors.textBlack,
        ),
      ),
    );
  }
}
