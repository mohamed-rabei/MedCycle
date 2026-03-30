import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTheme {
  static const Color primaryColor = AppColors.primary;
  static const Color backgroundColor = Colors.transparent;

  static ThemeData getTheme(Locale locale) {
    bool isArabic = locale.languageCode == 'ar';

    // Fonts:
    // Arabic: Cairo (Headings) + Almarai (Body)
    // English: Poppins (Headings) + Inter (Body)
    String fontFamily = isArabic
        ? GoogleFonts.almarai().fontFamily!
        : GoogleFonts.inter().fontFamily!;
    TextTheme baseTextTheme = isArabic
        ? GoogleFonts.almaraiTextTheme()
        : GoogleFonts.interTextTheme();

    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        secondary: AppColors.secondary,
        surface: AppColors.surface,
        error: AppColors.error,
        brightness: Brightness.light,
      ),
      fontFamily: fontFamily,
      textTheme: baseTextTheme.copyWith(
        // DISPLAY: Large punchy headers
        displayLarge: isArabic
            ? GoogleFonts.cairo(
                fontSize: 32,
                fontWeight: FontWeight.w900,
                color: AppColors.primary,
                letterSpacing: -0.5,
                height: 1.2,
              )
            : GoogleFonts.poppins(
                fontSize: 32,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
                letterSpacing: -0.5,
                height: 1.2,
              ),
        displayMedium: isArabic
            ? GoogleFonts.cairo(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
                height: 1.3,
              )
            : GoogleFonts.poppins(
                fontSize: 28,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
                height: 1.3,
              ),
        displaySmall: isArabic
            ? GoogleFonts.cairo(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
                height: 1.4,
              )
            : GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
                height: 1.4,
              ),

        // HEADLINES: Screen Section Titles
        headlineLarge: isArabic
            ? GoogleFonts.cairo(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
                height: 1.3,
              )
            : GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
                height: 1.3,
              ),
        headlineMedium: isArabic
            ? GoogleFonts.cairo(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
                height: 1.4,
              )
            : GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
                height: 1.4,
              ),
        headlineSmall: isArabic
            ? GoogleFonts.cairo(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
                height: 1.4,
              )
            : GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: AppColors.textDark,
                height: 1.4,
              ),

        // TITLES: Card titles, App Bar
        titleLarge: isArabic
            ? GoogleFonts.almarai(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
                height: 1.4,
              )
            : GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
                height: 1.4,
              ),
        titleMedium: isArabic
            ? GoogleFonts.almarai(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
                height: 1.4,
              )
            : GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
                height: 1.4,
              ),
        titleSmall: isArabic
            ? GoogleFonts.almarai(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textGrey,
                height: 1.4,
              )
            : GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textGrey,
                height: 1.4,
              ),

        // BODY: Readable descriptions and inputs
        bodyLarge: isArabic
            ? GoogleFonts.almarai(
                fontSize: 16,
                color: AppColors.textDark,
                fontWeight: FontWeight.w500,
                height: 1.6,
              )
            : GoogleFonts.inter(
                fontSize: 16,
                color: AppColors.textDark,
                fontWeight: FontWeight.w400,
                height: 1.6,
              ),
        bodyMedium: isArabic
            ? GoogleFonts.almarai(
                fontSize: 14,
                color: AppColors.textGrey,
                height: 1.6,
              )
            : GoogleFonts.inter(
                fontSize: 14,
                color: AppColors.textGrey,
                height: 1.6,
              ),
        bodySmall: isArabic
            ? GoogleFonts.almarai(
                fontSize: 12,
                color: AppColors.textGrey,
                height: 1.5,
              )
            : GoogleFonts.inter(
                fontSize: 12,
                color: AppColors.textGrey,
                height: 1.5,
              ),

        // LABEL: Buttons and metadata
        labelLarge: isArabic
            ? GoogleFonts.almarai(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 0.5,
              )
            : GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                letterSpacing: 0.5,
              ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.inputFill,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        hintStyle: isArabic
            ? GoogleFonts.almarai(
                color: AppColors.textGrey, fontSize: 14, height: 1.4)
            : GoogleFonts.inter(
                color: AppColors.textGrey, fontSize: 14, height: 1.4),
        labelStyle: isArabic
            ? GoogleFonts.almarai(
                color: AppColors.textGrey,
                fontWeight: FontWeight.w500,
                fontSize: 14,
                height: 1.4)
            : GoogleFonts.inter(
                color: AppColors.textGrey,
                fontWeight: FontWeight.w500,
                fontSize: 14,
                height: 1.4),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.inputBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.inputBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
      ),
    );
  }
}
