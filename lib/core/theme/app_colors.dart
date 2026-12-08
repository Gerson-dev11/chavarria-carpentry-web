import 'package:flutter/material.dart';

/// Paleta cromática de Carpintería Chavarría.
abstract final class AppColors {
  static const Color background = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSecondary = Color(0xFFF2F2F2);
  static const Color surfaceMuted = Color(0xFFF7F7F7);
  static const Color darkSurface = Color(0xFF151515);

  static const Color primary = Color(0xFF151515);
  static const Color primaryHover = Color(0xFF2B2B2B);
  static const Color primaryPressed = Color(0xFF000000);
  static const Color onPrimary = Color(0xFFFFFFFF);

  static const Color accent = Color(0xFFF29A00);
  static const Color accentHover = Color(0xFFD88400);
  static const Color accentSoft = Color(0xFFFFF3DD);

  static const Color textPrimary = Color(0xFF151515);
  static const Color textSecondary = Color(0xFF626262);
  static const Color textMuted = Color(0xFF8C8C8C);

  static const Color border = Color(0xFFE5E5E5);
  static const Color borderStrong = Color(0xFFD0D0D0);

  static const Color success = Color(0xFF2E6B47);
  static const Color successSoft = Color(0xFFE6F2EB);
  static const Color warning = Color(0xFFF29A00);
  static const Color warningSoft = Color(0xFFFFF3DD);
  static const Color error = Color(0xFFB33A3A);
  static const Color errorSoft = Color(0xFFF9E6E6);

  static const Color scrim = Color.fromRGBO(21, 21, 21, 0.55);
}
