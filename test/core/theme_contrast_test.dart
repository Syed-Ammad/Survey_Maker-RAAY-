import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:raay/core/theme/colors.dart';

double _contrastRatio(Color foreground, Color background) {
  final l1 = foreground.computeLuminance();
  final l2 = background.computeLuminance();
  final lighter = math.max(l1, l2);
  final darker = math.min(l1, l2);
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  group('AppColors WCAG 2.2 AA contrast checks (>= 4.5:1)', () {
    test('body and primary text pairs meet 4.5:1', () {
      expect(_contrastRatio(AppColors.ink, AppColors.background), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(AppColors.ink, AppColors.surface), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(AppColors.muted, AppColors.surface), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(AppColors.onPrimary, AppColors.primary), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(AppColors.onPrimary, AppColors.primaryPressed), greaterThanOrEqualTo(4.5));
    });

    test('semantic status tag pairs meet 4.5:1', () {
      expect(_contrastRatio(AppColors.successText, AppColors.successTint), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(AppColors.flagText, AppColors.flagTint), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(AppColors.errorText, AppColors.errorTint), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(AppColors.infoText, AppColors.infoTint), greaterThanOrEqualTo(4.5));
    });
  });
}
