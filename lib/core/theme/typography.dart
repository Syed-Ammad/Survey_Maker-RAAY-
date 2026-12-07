import 'package:flutter/material.dart';
import 'package:raay/core/theme/colors.dart';

/// Typography scale built on bundled Inter + NotoNaskhArabic (OFL).
abstract final class AppTypography {
  static const String primaryFont = 'Inter';
  static const List<String> fontFallback = ['NotoNaskhArabic'];

  static TextStyle _style({
    required double size,
    required FontWeight weight,
    required Color color,
    double height = 1.35,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: primaryFont,
      fontFamilyFallback: fontFallback,
      fontSize: size,
      fontWeight: weight,
      fontVariations: [FontVariation.weight(weight.value.toDouble())],
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static final TextStyle title = _style(
    size: 24,
    weight: FontWeight.w700,
    color: AppColors.ink,
    height: 1.25,
    letterSpacing: -0.3,
  );

  static final TextStyle heading = _style(
    size: 18,
    weight: FontWeight.w600,
    color: AppColors.ink,
    height: 1.3,
  );

  static final TextStyle body = _style(
    size: 16,
    weight: FontWeight.w400,
    color: AppColors.ink,
    height: 1.45,
  );

  static final TextStyle buttonLabel = _style(
    size: 16,
    weight: FontWeight.w600,
    color: AppColors.onPrimary,
    height: 1.2,
  );

  static final TextStyle label = _style(
    size: 14,
    weight: FontWeight.w400,
    color: AppColors.muted,
    height: 1.4,
  );

  static final TextStyle tag = _style(
    size: 12,
    weight: FontWeight.w500,
    color: AppColors.ink,
    height: 1.2,
  );

  static final TextStyle wordmark = _style(
    size: 20,
    weight: FontWeight.w700,
    color: AppColors.primary,
    height: 1.2,
    letterSpacing: 0.6,
  );

  static TextTheme get textTheme => TextTheme(
    headlineMedium: title,
    titleLarge: heading,
    titleMedium: heading.copyWith(fontSize: 16),
    bodyLarge: body,
    bodyMedium: body.copyWith(fontSize: 15),
    bodySmall: label,
    labelLarge: buttonLabel,
    labelMedium: tag,
    labelSmall: tag,
  );
}
