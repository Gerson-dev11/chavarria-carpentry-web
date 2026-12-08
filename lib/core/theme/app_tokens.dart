import 'package:flutter/material.dart';

/// Tokens de espaciado.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
  static const double xxxl = 64;
}

/// Tokens de radios de borde.
abstract final class AppRadius {
  static const double sm = 6;
  static const double md = 10;
  static const double lg = 14;
  static const double xl = 20;
  static const double pill = 999;
}

/// Tokens de elevación y sombras sutiles editoriales.
abstract final class AppShadows {
  static const List<BoxShadow> sm = [
    BoxShadow(
      color: Color.fromRGBO(40, 38, 34, 0.05),
      blurRadius: 8,
      offset: Offset(0, 2),
    ),
  ];

  static const List<BoxShadow> md = [
    BoxShadow(
      color: Color.fromRGBO(40, 38, 34, 0.08),
      blurRadius: 18,
      offset: Offset(0, 6),
    ),
  ];

  static const List<BoxShadow> lg = [
    BoxShadow(
      color: Color.fromRGBO(40, 38, 34, 0.14),
      blurRadius: 32,
      offset: Offset(0, 12),
    ),
  ];
}

/// Tokens centralizados de movimiento y microinteracciones.
abstract final class StorefrontMotionTokens {
  static const Duration micro = Duration(milliseconds: 150);
  static const Duration component = Duration(milliseconds: 220);
  static const Duration panel = Duration(milliseconds: 280);

  static const Curve curveOut = Curves.easeOutCubic;
  static const Curve curveInOut = Curves.easeInOutCubic;

  static const double maxHoverScale = 1.06;
  static const double subtleOffset = 3.0;

  static bool isReducedMotion(BuildContext context) {
    return MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  }

  static Duration effective(BuildContext context, Duration duration) {
    return isReducedMotion(context) ? Duration.zero : duration;
  }
}

/// Alias de compatibilidad para duraciones del Design System.
abstract final class AppDurations {
  static const Duration fast = StorefrontMotionTokens.micro;
  static const Duration normal = StorefrontMotionTokens.component;
  static const Duration slow = StorefrontMotionTokens.panel;

  static Duration effective(BuildContext context, Duration duration) {
    return StorefrontMotionTokens.effective(context, duration);
  }
}

/// Breakpoints responsive de la tienda web.
abstract final class AppBreakpoints {
  static const double mobileMax = 599;
  static const double tabletMin = 600;
  static const double tabletMax = 1023;
  static const double desktopMin = 1024;
  static const double desktopMax = 1439;
  static const double wideMin = 1440;
  static const double maxContentWidth = 1440;

  static bool isMobile(double width) => width < tabletMin;
  static bool isTablet(double width) => width >= tabletMin && width < desktopMin;
  static bool isDesktop(double width) => width >= desktopMin;
  static bool isWide(double width) => width >= wideMin;

  static double horizontalPadding(double width) {
    if (width < tabletMin) return AppSpacing.md;
    if (width < desktopMin) return AppSpacing.lg;
    if (width < wideMin) return AppSpacing.xl;
    return AppSpacing.xxl;
  }
}
