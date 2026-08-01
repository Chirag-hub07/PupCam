import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class C {
  static const bg = Color(0xFF0D0F0D);
  static const surface = Color(0xFF161B16);
  static const card = Color(0xFF0F1710);
  static const primary = Color(0xFF4CAF50);
  static const priDark = Color(0xFF388E3C);
  static const gold = Color(0xFFB9925A);
  static const goldLight = Color(0xFFFFD700);
  static const red = Color(0xFFEF5350);
  static const blue = Color(0xFF29B6F6);
  static const amber = Color(0xFFFFC107);
  static const orange = Color(0xFFFF9800);

  static const textPri = Colors.white;
  static const textSec = Color(0x80FFFFFF);
  static const textMute = Color(0x40FFFFFF);
  static const textHint = Color(0x4DFFFFFF);

  static const border = Color(0x2E4CAF50);
  static const borderHi = Color(0x664CAF50);
  static const borderRed = Color(0x4DEF5350);

  static const fillGreen = Color(0x1A4CAF50);
  static const fillRed = Color(0x1AEF5350);
  static const fillBlue = Color(0x1A29B6F6);
  static const fillAmber = Color(0x1AFFC107);
  static const fillWhite = Color(0x0DFFFFFF);
  static const fillWhite2 = Color(0x1AFFFFFF);
}

class AppTheme {
  static ThemeData get theme => ThemeData(
        useMaterial3: false,
        scaffoldBackgroundColor: C.bg,
        colorScheme: const ColorScheme.dark(
          primary: C.primary,
          background: C.bg,
          surface: C.surface,
        ),
        textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: C.fillWhite,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: C.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: C.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: C.primary, width: 1.5),
          ),
          hintStyle: GoogleFonts.poppins(color: C.textHint, fontSize: 13),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        ),
      );
}

TextStyle pp(
        {double s = 14,
        FontWeight w = FontWeight.w400,
        Color c = Colors.white,
        double? h,
        double? ls}) =>
    GoogleFonts.poppins(
        fontSize: s, fontWeight: w, color: c, height: h, letterSpacing: ls);
