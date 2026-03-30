import 'package:flutter/material.dart';

class AppColors {
  // Native Immersive Palette (Eco Vitality)
  // Primary: Vibrant Green (Nature, Growth, Life)
  static const Color primary = Color(0xFF2D6A4F); // Premium Deep Green
  static const Color primaryDark = Color(0xFF1B4332);

  // Secondary: Teal/Blue (Trust, Water, Cleanliness) -> Now Secondary Accent
  static const Color secondary = Color(0xFF00B0FF); // Light Blue Accent

  // Backgrounds: Clean Split
  static const Color background = Color(0xFFF5F5F5); // Light Grey base
  static const Color surface = Colors.white; // Pure white sheets

  // Accents
  static const Color accent = Color(0xFFFFAB00); // Amber for subtle highlights

  // Architecture Colors (Neutral)
  static const Color textDark = Color(0xFF212121); // Almost Black
  static const Color textGrey = Color(0xFF757575); // Standard Grey
  static const Color textLight = Colors.white;
  static Color textDim = Colors.white.withValues(alpha: 0.8);

  // Input Fields
  static const Color inputFill = Color(0xFFF9F9F9);
  static const Color inputBorder = Color(0xFFE0E0E0);

  // Shadows (Native Elevation)
  static Color shadowLow = Colors.black.withValues(alpha: 0.05);
  static Color shadowMed = Colors.black.withValues(alpha: 0.1);
  static Color shadowHigh = Colors.black.withValues(alpha: 0.2);

  // Compatibility
  static Color glassWhite = Colors.white;
  static Color glassBorder = Colors.transparent;
  static Color glassLow = Colors.transparent;
  static Color glassHigh = Colors.transparent;
  static Color primaryGlow = Colors.transparent;

  // Semantic
  static const Color success = Color(0xFF00C853);
  static const Color warning = Color(0xFFFFAB00);
  static const Color error = Color(0xFFD50000);

  // Gradients (Brand Header)
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [
      Color(0xFF40916C), // Lighter Green
      Color(0xFF2D6A4F) // Darker Green
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Compatibility
  static const Color surfaceAlt = Color(0xFFF5F5F5);
  static const LinearGradient meshGradient = LinearGradient(
    colors: [Colors.white, Colors.white],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
