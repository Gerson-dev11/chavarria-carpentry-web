import 'package:final_project/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Sistema tipográfico unificado: General Sans.
abstract final class AppTypography {
  static const String fontFamily = 'GeneralSans';
  static const List<String> fontFallback = ['Inter', 'Roboto', 'sans-serif'];

  // Alias de compatibilidad hacia un único sistema tipográfico.
  static const String editorialFont = fontFamily;
  static const List<String> editorialFallback = fontFallback;
  static const String uiFont = fontFamily;
  static const List<String> uiFallback = fontFallback;

  static TextStyle display({
    required double fontSize,
    FontWeight fontWeight = FontWeight.w500,
    double height = 1.08,
    double letterSpacing = -1.5,
    Color color = AppColors.textPrimary,
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      fontFamilyFallback: fontFallback,
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: letterSpacing,
      color: color,
    );
  }

  static TextStyle editorial({
    required double fontSize,
    FontWeight fontWeight = FontWeight.w500,
    double height = 1.12,
    double letterSpacing = -1.0,
    Color color = AppColors.textPrimary,
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      fontFamilyFallback: fontFallback,
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: letterSpacing,
      color: color,
    );
  }

  static TextStyle ui({
    required double fontSize,
    FontWeight fontWeight = FontWeight.w400,
    double height = 1.5,
    double letterSpacing = 0,
    Color color = AppColors.textPrimary,
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      fontFamilyFallback: fontFallback,
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: letterSpacing,
      color: color,
    );
  }

  static TextTheme get textTheme => TextTheme(
        displayLarge: display(
          fontSize: 64,
          fontWeight: FontWeight.w500,
          height: 1.04,
          letterSpacing: -2.5,
        ),
        displayMedium: display(
          fontSize: 44,
          fontWeight: FontWeight.w500,
          height: 1.08,
          letterSpacing: -1.5,
        ),
        displaySmall: display(
          fontSize: 32,
          fontWeight: FontWeight.w500,
          height: 1.14,
          letterSpacing: -1.0,
        ),
        headlineLarge: editorial(
          fontSize: 28,
          fontWeight: FontWeight.w600,
          height: 1.16,
          letterSpacing: -0.8,
        ),
        headlineMedium: editorial(
          fontSize: 24,
          fontWeight: FontWeight.w500,
          height: 1.2,
          letterSpacing: -0.5,
        ),
        headlineSmall: editorial(
          fontSize: 22,
          fontWeight: FontWeight.w500,
          height: 1.24,
          letterSpacing: -0.5,
        ),
        titleLarge: ui(
          fontSize: 18,
          fontWeight: FontWeight.w500,
          height: 1.35,
          letterSpacing: -0.3,
        ),
        titleMedium: ui(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          height: 1.4,
          letterSpacing: -0.3,
        ),
        titleSmall: ui(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          height: 1.4,
          letterSpacing: 0,
        ),
        bodyLarge: ui(
          fontSize: 15,
          fontWeight: FontWeight.w400,
          height: 1.55,
          letterSpacing: 0,
        ),
        bodyMedium: ui(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          height: 1.5,
          letterSpacing: 0,
        ),
        bodySmall: ui(
          fontSize: 12.5,
          fontWeight: FontWeight.w400,
          height: 1.45,
          letterSpacing: 0,
          color: AppColors.textSecondary,
        ),
        labelLarge: ui(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          height: 1.2,
          letterSpacing: 0,
        ),
        labelMedium: ui(
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
          height: 1.3,
          letterSpacing: 0,
          color: AppColors.textSecondary,
        ),
        labelSmall: ui(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          height: 1.3,
          letterSpacing: 0,
          color: AppColors.textMuted,
        ),
      );
}
