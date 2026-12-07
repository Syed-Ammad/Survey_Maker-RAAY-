import 'package:flutter/material.dart';
import 'package:raay/core/theme/colors.dart';
import 'package:raay/core/theme/spacing.dart';
import 'package:raay/core/theme/typography.dart';
import 'package:raay/core/utils/l10n_x.dart';
import 'package:raay/core/widgets/raay_button.dart';

/// Floating snackbar/toast helper with optional Undo action.
abstract final class RaayToast {
  static void show(
    BuildContext context, {
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = const Duration(seconds: 3),
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        duration: duration,
        content: Text(
          message,
          style: AppTypography.body.copyWith(color: AppColors.surface),
        ),
        action: actionLabel != null && onAction != null
            ? SnackBarAction(
                label: actionLabel,
                textColor: AppColors.infoTint,
                onPressed: onAction,
              )
            : null,
      ),
    );
  }
}

/// Opens a styled RAAY modal bottom sheet with drag handle and safe padding.
Future<T?> showRaayBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  String? title,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppSpacing.sheetRadius),
      ),
    ),
    builder: (sheetContext) {
      return SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(
            left: AppSpacing.screenMargin,
            right: AppSpacing.screenMargin,
            top: AppSpacing.sm,
            bottom:
                MediaQuery.viewInsetsOf(sheetContext).bottom + AppSpacing.lg,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(AppSpacing.tagRadius),
                    ),
                  ),
                ),
                if (title != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text(title, style: AppTypography.heading),
                ],
                const SizedBox(height: AppSpacing.md),
                builder(sheetContext),
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// Opens a confirmation dialog for irreversible or destructive actions.
Future<bool> showRaayConfirmDialog({
  required BuildContext context,
  required String title,
  required String body,
  String? confirmLabel,
  String? cancelLabel,
  bool destructive = false,
}) async {
  final l10n = context.l10n;
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        ),
        title: Text(title, style: AppTypography.heading),
        content: Text(body, style: AppTypography.body),
        actionsPadding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.md,
        ),
        actions: [
          Row(
            children: [
              Expanded(
                child: RaayButton(
                  label: cancelLabel ?? l10n.cancel,
                  variant: RaayButtonVariant.secondary,
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: RaayButton(
                  label: confirmLabel ?? l10n.confirm,
                  variant: destructive
                      ? RaayButtonVariant.destructive
                      : RaayButtonVariant.primary,
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                ),
              ),
            ],
          ),
        ],
      );
    },
  );
  return result ?? false;
}
