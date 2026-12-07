import 'package:flutter/material.dart';
import 'package:raay/core/theme/colors.dart';
import 'package:raay/core/theme/spacing.dart';
import 'package:raay/core/theme/typography.dart';
import 'package:raay/core/widgets/raay_button.dart';
import 'package:raay/core/widgets/raay_controls.dart';

/// Interactive 4-step walkthrough tutorial with Next, Back, and Skip buttons.
Future<void> showAppTutorialDialog(BuildContext context) {
  const steps = [
    (
      icon: Icons.stars_outlined,
      title: '1. Credits & Exchange',
      body:
          'Answer genuine community surveys to earn credits, then spend 1 credit per target response on your own study — or preview simulated Paid quotes.',
    ),
    (
      icon: Icons.auto_awesome_outlined,
      title: '2. Create Surveys Fast',
      body:
          'Tap Create in the bottom bar to build manually, start from 6 ready-made templates, or generate an editable AI draft with built-in attention checks.',
    ),
    (
      icon: Icons.flag_outlined,
      title: '3. Human Quality Review',
      body:
          'Rushed, duplicate-device, or failed attention-check answers are flagged — never auto-rejected. You approve or reject every flag, and respondents can appeal.',
    ),
    (
      icon: Icons.bar_chart_outlined,
      title: '4. Statistical Reports & CSV',
      body:
          'Open Results on any survey to inspect Mean/Median/SD statistics, response trend charts, Table View, and export formula-safe CSV files.',
    ),
  ];

  var stepIndex = 0;

  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (dialogCtx) => StatefulBuilder(
      builder: (dialogCtx, setState) {
        final step = steps[stepIndex];
        final isLast = stepIndex == steps.length - 1;

        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          ),
          titlePadding: const EdgeInsets.fromLTRB(20, 16, 12, 0),
          title: Row(
            children: [
              Expanded(
                child: Text(
                  'Quick tour (${stepIndex + 1}/${steps.length})',
                  style: AppTypography.label,
                ),
              ),
              TextButton(
                onPressed: () => Navigator.of(dialogCtx).pop(),
                child: const Text('Skip'),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RaayProgressBar(progress: (stepIndex + 1) / steps.length),
              const SizedBox(height: AppSpacing.md),
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: AppColors.infoTint,
                  shape: BoxShape.circle,
                ),
                child: Icon(step.icon, size: 32, color: AppColors.primary),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                step.title,
                textAlign: TextAlign.center,
                style: AppTypography.heading,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                step.body,
                textAlign: TextAlign.center,
                style: AppTypography.body,
              ),
            ],
          ),
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          actions: [
            Row(
              children: [
                if (stepIndex > 0) ...[
                  Expanded(
                    child: RaayButton(
                      label: 'Back',
                      variant: RaayButtonVariant.secondary,
                      onPressed: () => setState(() => stepIndex--),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                ],
                Expanded(
                  child: RaayButton(
                    label: isLast ? 'Get started' : 'Next',
                    onPressed: () {
                      if (isLast) {
                        Navigator.of(dialogCtx).pop();
                      } else {
                        setState(() => stepIndex++);
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        );
      },
    ),
  );
}
