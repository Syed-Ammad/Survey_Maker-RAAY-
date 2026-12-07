import 'package:flutter/material.dart';
import 'package:raay/core/theme/colors.dart';
import 'package:raay/core/theme/spacing.dart';
import 'package:raay/core/theme/typography.dart';
import 'package:raay/core/utils/l10n_x.dart';
import 'package:raay/core/widgets/raay_button.dart';
import 'package:raay/core/widgets/raay_card.dart';

/// Empty state card with icon illustration, message, and optional actions.
class RaayEmptyState extends StatelessWidget {
  const RaayEmptyState({
    required this.title,
    required this.body,
    this.icon = Icons.inbox_outlined,
    this.primaryLabel,
    this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
    super.key,
  });

  final String title;
  final String body;
  final IconData icon;
  final String? primaryLabel;
  final VoidCallback? onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    return RaayCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: AppColors.infoTint,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 28, color: AppColors.primary),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTypography.heading,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            body,
            textAlign: TextAlign.center,
            style: AppTypography.label,
          ),
          if (primaryLabel != null && onPrimary != null) ...[
            const SizedBox(height: AppSpacing.md),
            RaayButton(label: primaryLabel!, onPressed: onPrimary),
          ],
          if (secondaryLabel != null && onSecondary != null) ...[
            const SizedBox(height: AppSpacing.xs),
            RaayButton(
              label: secondaryLabel!,
              onPressed: onSecondary,
              variant: RaayButtonVariant.textLink,
              expand: false,
            ),
          ],
        ],
      ),
    );
  }
}

/// Plain-language error card with Retry action.
class RaayErrorState extends StatelessWidget {
  const RaayErrorState({
    required this.onRetry,
    this.title,
    this.body,
    super.key,
  });

  final VoidCallback onRetry;
  final String? title;
  final String? body;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return RaayCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: AppColors.errorTint,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.error_outline,
              size: 28,
              color: AppColors.errorText,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            title ?? l10n.errorDefaultTitle,
            textAlign: TextAlign.center,
            style: AppTypography.heading,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            body ?? l10n.errorDefaultBody,
            textAlign: TextAlign.center,
            style: AppTypography.label,
          ),
          const SizedBox(height: AppSpacing.md),
          RaayButton(
            label: l10n.retry,
            onPressed: onRetry,
            variant: RaayButtonVariant.secondary,
          ),
        ],
      ),
    );
  }
}

/// Subtle offline banner ("You're offline. Showing saved data.").
class RaayOfflineBanner extends StatelessWidget {
  const RaayOfflineBanner({this.message, super.key});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final text = message ?? context.l10n.offlineBanner;
    return Semantics(
      liveRegion: true,
      label: text,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs + 2,
        ),
        decoration: BoxDecoration(
          color: AppColors.flagTint,
          borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
        ),
        child: Row(
          children: [
            const Icon(Icons.wifi_off, size: 18, color: AppColors.flagText),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(
                text,
                style: AppTypography.tag.copyWith(color: AppColors.flagText),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Demo-mode banner shown when exploring without a verified account.
class RaayDemoBanner extends StatelessWidget {
  const RaayDemoBanner({this.onTap, super.key});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = context.l10n.demoBanner;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: AppSpacing.minTapTarget),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs + 2,
          ),
          decoration: BoxDecoration(
            color: AppColors.infoTint,
            borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.card_giftcard_outlined,
                size: 18,
                color: AppColors.infoText,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  text,
                  style: AppTypography.tag.copyWith(color: AppColors.infoText),
                ),
              ),
              if (onTap != null)
                const Icon(
                  Icons.chevron_right,
                  size: 18,
                  color: AppColors.infoText,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Rounded loading placeholder box respecting reduced-motion settings.
class RaaySkeleton extends StatefulWidget {
  const RaaySkeleton({
    this.width = double.infinity,
    this.height = 16,
    this.radius = AppSpacing.inputRadius,
    super.key,
  });

  final double width;
  final double height;
  final double radius;

  @override
  State<RaaySkeleton> createState() => _RaaySkeletonState();
}

class _RaaySkeletonState extends State<RaaySkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
      _controller.value = 0.5;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final alpha = 0.55 + (_controller.value * 0.35);
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: AppColors.disabledFill.withValues(alpha: alpha),
            borderRadius: BorderRadius.circular(widget.radius),
          ),
        );
      },
    );
  }
}

/// Standard skeleton card matching survey/response card proportions.
class RaaySkeletonCard extends StatelessWidget {
  const RaaySkeletonCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.loading,
      child: const RaayCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RaaySkeleton(width: 140, height: 14),
            SizedBox(height: AppSpacing.sm),
            RaaySkeleton(height: 18),
            SizedBox(height: AppSpacing.xs),
            RaaySkeleton(width: 210, height: 14),
          ],
        ),
      ),
    );
  }
}
