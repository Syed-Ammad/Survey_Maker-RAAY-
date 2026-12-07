import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:raay/app/router.dart';
import 'package:raay/core/theme/spacing.dart';
import 'package:raay/core/theme/typography.dart';
import 'package:raay/core/utils/l10n_x.dart';
import 'package:raay/core/widgets/widgets.dart';

/// Prompts demo-mode users to verify a phone number before privileged actions.
Future<void> showDemoSignUpSheet(BuildContext context, {String? actionName}) {
  return showRaayBottomSheet<void>(
    context: context,
    title: 'Sign up to continue',
    builder: (sheetCtx) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          actionName != null
              ? 'Verify your phone number to $actionName and unlock your Rs 100 demo welcome credit.'
              : 'Verify your phone number to publish surveys, submit responses, and request demo payouts.',
          style: AppTypography.body,
        ),
        const SizedBox(height: AppSpacing.lg),
        RaayButton(
          label: 'Sign up',
          onPressed: () {
            Navigator.of(sheetCtx).pop();
            context.push('${AppRoutes.authOtp}?mode=signup');
          },
        ),
        const SizedBox(height: AppSpacing.xs),
        RaayButton(
          label: context.l10n.cancel,
          variant: RaayButtonVariant.textLink,
          onPressed: () => Navigator.of(sheetCtx).pop(),
        ),
      ],
    ),
  );
}
