import 'package:flutter/material.dart';

/// Single source of truth for the Tabibak palette (matches every HTML design).
class AppColors {
  AppColors._();

  // Brand
  static const Color primary = Color(0xFF1B7A7E);
  static const Color secondary = Color(0xFF0F5A5E);
  static const Color accent = Color(0xFF0F5256);
  /// Full-width primary action in the English auth screens (Next / Login).
  static const Color action = Color(0xFF12777D);

  // Background field + soft blobs
  static const Color background = Color(0xFFF4FAFA);
  static const Color blobA = Color(0xFFCDE8E9);
  static const Color blobB = Color(0xFFDDF0F0);
  static const Color blobC = Color(0xFFD5EBEE);

  // Text
  static const Color textPrimary = Color(0xFF153A3D);
  static const Color textSecondary = Color(0xFF587779);
  static const Color textDisabled = Color(0xFF8AA5A7);

  // Borders
  static const Color fieldBorder = Color(0xFF5FA5A8);
  static const Color cardBorder = primary;
  static const Color divider = Color(0xFFD3E6E6);
  static const Color badgeBorder = Color(0xFF8CC3C4);

  // Tints
  static const Color primarySoft = Color(0xFFE6F3F3);
  static const Color accentSoft = Color(0xFFE3F2F2);
  static const Color iconDisc = Color(0xFFDDF6F7);
  static const Color selectedTint = Color(0xFFEAF7F7);
  static const Color cardGradientEnd = Color(0xFFF2FBFB);
  static const Color offBackground = Color(0xFFE4EEEE);

  // Teal steps (map markers, avatars, charts)
  static const Color tealMid = Color(0xFF2A8589);
  static const Color tealDeep = Color(0xFF2F6B6D);
  static const Color tealLight = Color(0xFF4DB7B2);

  // Status
  static const Color error = Color(0xFFB42318);
  static const Color overlay = Color(0x73153A3D); // ink @ 45%

  static const Color headerGradientStart = Color(0xFF1F8286);
  static const Color headerGradientEnd = Color(0xFF125F63);
  static const Color shadowTeal = Color(0x1A0F5A5E); // secondary @ 10%
  static const Color shadowInk = Color(0x0D153A3D); // ink @ 5%
  static const Color errorSoft = Color(0xFFFDECEA);

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Colors.white, cardGradientEnd],
  );
}
