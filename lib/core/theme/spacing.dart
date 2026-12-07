import 'package:flutter/material.dart';
import 'package:raay/core/theme/colors.dart';

/// 8 px grid spacing, shape radii, elevation shadows, and tap-target constants.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;

  static const double screenMargin = 16;
  static const double cardPadding = 16;
  static const double cardGap = 16;
  static const double sectionGap = 24;

  static const double cardRadius = 16;
  static const double buttonRadius = 14;
  static const double tagRadius = 999;
  static const double inputRadius = 12;
  static const double sheetRadius = 24;

  static const double minTapTarget = 48;
  static const double primaryButtonHeight = 52;
  static const double buttonHeight = 48;

  static const Duration fastMotion = Duration(milliseconds: 100);
  static const Duration routeMotion = Duration(milliseconds: 300);
  static const Duration fadeMotion = Duration(milliseconds: 200);

  static List<BoxShadow> get cardShadow => [
    BoxShadow(
      color: AppColors.ink.withValues(alpha: 0.08),
      offset: const Offset(0, 4),
      blurRadius: 16,
    ),
  ];

  static List<BoxShadow> get primaryButtonShadow => [
    BoxShadow(
      color: AppColors.primary.withValues(alpha: 0.25),
      offset: const Offset(0, 6),
      blurRadius: 16,
    ),
  ];
}
