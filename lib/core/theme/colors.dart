import 'package:flutter/material.dart';

/// Indigo Calm palette tokens (defined once; never hard-code hex elsewhere).
abstract final class AppColors {
  static const Color primary = Color(0xFF4F46E5);
  static const Color primaryPressed = Color(0xFF4338CA);
  static const Color gradientEnd = Color(0xFF7C3AED);

  static const Color ink = Color(0xFF1E1B4B);
  static const Color muted = Color(0xFF6B6A85);
  static const Color background = Color(0xFFF3F2FF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE8E8F0);

  static const Color success = Color(0xFF10B981);
  static const Color successTint = Color(0xFFD1FAE5);
  static const Color successText = Color(0xFF065F46);

  static const Color flag = Color(0xFFF59E0B);
  static const Color flagTint = Color(0xFFFEF3C7);
  static const Color flagText = Color(0xFF92400E);

  static const Color error = Color(0xFFEF4444);
  static const Color errorTint = Color(0xFFFEE2E2);
  static const Color errorText = Color(0xFF991B1B);

  static const Color infoTint = Color(0xFFEEF0FF);
  static const Color infoText = Color(0xFF4338CA);

  static const Color disabledFill = Color(0xFFECECF3);
  static const Color disabledText = Color(0xFFA3A2BA);

  static const Color auroraStart = Color(0xFFEEF0FF);
  static const Color auroraEnd = Color(0xFFFBF7FF);

  static const Color onPrimary = Color(0xFFFFFFFF);

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, gradientEnd],
  );

  static const LinearGradient auroraGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [auroraStart, auroraEnd],
  );
}
