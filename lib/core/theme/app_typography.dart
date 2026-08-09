import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:arabic_font/arabic_font.dart';
import 'app_colors.dart';

class AppTypography {
  /// Base text style combining Poppins (English/Numbers) with Arabic fallbacks
  static TextStyle _baseStyle({
    required FontWeight fontWeight,
    required Color color,
    double? fontSize,
  }) {
    return GoogleFonts.poppins(
      fontWeight: fontWeight,
      color: color,
      fontSize: fontSize,
      textStyle: const TextStyle(
        fontFamilyFallback: [
          ArabicFont.dinNextLTArabic,
          'Noto Sans Arabic',
        ],
      ),
    );
  }

  static TextStyle get displayLarge => _baseStyle(
        fontWeight: FontWeight.bold,
        color: AppColors.textWhite,
        fontSize: 32,
      );

  static TextStyle get headlineLarge => _baseStyle(
        fontWeight: FontWeight.bold,
        color: AppColors.textWhite,
        fontSize: 24,
      );

  static TextStyle get titleMedium => _baseStyle(
        fontWeight: FontWeight.w600, // SemiBold
        color: AppColors.textWhite,
        fontSize: 16,
      );

  static TextStyle get bodyLarge => _baseStyle(
        fontWeight: FontWeight.w500, // Medium
        color: AppColors.textWhite,
        fontSize: 16,
      );

  static TextStyle get bodyMedium => _baseStyle(
        fontWeight: FontWeight.normal,
        color: AppColors.mutedGray,
        fontSize: 14,
      );

  static TextStyle get bodySmall => _baseStyle(
        fontWeight: FontWeight.normal,
        color: AppColors.mutedGray,
        fontSize: 12,
      );

  static TextStyle get buttonText => _baseStyle(
        fontWeight: FontWeight.bold,
        color: AppColors.textWhite,
        fontSize: 16,
      );
}
