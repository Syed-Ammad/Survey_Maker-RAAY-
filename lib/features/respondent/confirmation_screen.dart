import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:raay/app/router.dart';
import 'package:raay/core/theme/colors.dart';
import 'package:raay/core/theme/spacing.dart';
import 'package:raay/core/theme/typography.dart';
import 'package:raay/core/widgets/widgets.dart';

/// Screen 11: Response submission confirmation screen.
class ConfirmationScreen extends StatelessWidget {
  const ConfirmationScreen({required this.rewardCredits, super.key});

  final int rewardCredits;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screenMargin),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 84,
                  height: 84,
                  decoration: const BoxDecoration(
                    color: AppColors.successTint,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check,
                    size: 44,
                    color: AppColors.successText,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Response submitted!',
                textAlign: TextAlign.center,
                style: AppTypography.title,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Your answers are under quality check',
                textAlign: TextAlign.center,
                style: AppTypography.label,
              ),
              const SizedBox(height: AppSpacing.lg),
              RaayCard(
                child: Column(
                  children: [
                    Text(
                      '+ $rewardCredits credits pending',
                      style: AppTypography.heading.copyWith(
                        color: AppColors.successText,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text('Added after the check', style: AppTypography.label),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              RaayButton(
                label: 'Back to home',
                onPressed: () => context.go(AppRoutes.home),
              ),
              const SizedBox(height: AppSpacing.sm),
              RaayButton(
                label: 'Answer another survey',
                variant: RaayButtonVariant.secondary,
                onPressed: () => context.go(AppRoutes.surveys),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
