import 'package:flutter/material.dart';
import 'package:raay/core/theme/colors.dart';
import 'package:raay/core/theme/spacing.dart';
import 'package:raay/core/theme/typography.dart';
import 'package:raay/core/utils/l10n_x.dart';

/// Semantic status tag kinds defined in brief Section 4.4.
enum RaayTagKind {
  live,
  flagged,
  rejected,
  accepted,
  pending,
  exchange,
  paid,
}

/// Pill tag pairing a tinted surface with high-contrast text and icon.
class RaayTag extends StatelessWidget {
  const RaayTag({
    required this.kind,
    this.labelOverride,
    super.key,
  });

  final RaayTagKind kind;
  final String? labelOverride;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ({Color bg, Color fg, IconData icon, String text}) spec = switch (kind) {
      RaayTagKind.live => (
        bg: AppColors.successTint,
        fg: AppColors.successText,
        icon: Icons.circle,
        text: l10n.tagLive,
      ),
      RaayTagKind.accepted => (
        bg: AppColors.successTint,
        fg: AppColors.successText,
        icon: Icons.check_circle_outline,
        text: l10n.tagAccepted,
      ),
      RaayTagKind.flagged => (
        bg: AppColors.flagTint,
        fg: AppColors.flagText,
        icon: Icons.flag_outlined,
        text: l10n.tagFlagged,
      ),
      RaayTagKind.pending => (
        bg: AppColors.flagTint,
        fg: AppColors.flagText,
        icon: Icons.schedule_outlined,
        text: l10n.tagPending,
      ),
      RaayTagKind.rejected => (
        bg: AppColors.errorTint,
        fg: AppColors.errorText,
        icon: Icons.error_outline,
        text: l10n.tagRejected,
      ),
      RaayTagKind.exchange => (
        bg: AppColors.infoTint,
        fg: AppColors.infoText,
        icon: Icons.swap_horiz,
        text: l10n.tagExchange,
      ),
      RaayTagKind.paid => (
        bg: AppColors.infoTint,
        fg: AppColors.infoText,
        icon: Icons.payments_outlined,
        text: l10n.tagPaid,
      ),
    };

    final displayLabel = labelOverride ?? spec.text;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs + 1,
      ),
      decoration: BoxDecoration(
        color: spec.bg,
        borderRadius: BorderRadius.circular(AppSpacing.tagRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            spec.icon,
            size: kind == RaayTagKind.live ? 8 : 13,
            color: spec.fg,
          ),
          const SizedBox(width: AppSpacing.xxs + 2),
          Flexible(
            child: Text(
              displayLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.tag.copyWith(color: spec.fg),
            ),
          ),
        ],
      ),
    );
  }
}
