import 'package:flutter/material.dart';
import 'package:raay/core/theme/colors.dart';
import 'package:raay/core/theme/spacing.dart';
import 'package:raay/core/theme/typography.dart';
import 'package:raay/core/utils/l10n_x.dart';

/// Labelled toggle row with a minimum 48 dp tap target.
class RaayToggle extends StatelessWidget {
  const RaayToggle({
    required this.label,
    required this.value,
    required this.onChanged,
    this.subtitle,
    super.key,
  });

  final String label;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: value,
      enabled: onChanged != null,
      label: label,
      child: InkWell(
        onTap: onChanged != null ? () => onChanged!(!value) : null,
        borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSpacing.minTapTarget),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xs,
              vertical: AppSpacing.xs,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: AppTypography.body.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: AppSpacing.xxs),
                        Text(subtitle!, style: AppTypography.label),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Switch(
                  value: value,
                  onChanged: onChanged,
                  activeThumbColor: AppColors.onPrimary,
                  activeTrackColor: AppColors.primary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Selectable radio card for mutually exclusive choices.
class RaayRadioCard<T> extends StatelessWidget {
  const RaayRadioCard({
    required this.value,
    required this.groupValue,
    required this.title,
    required this.onSelected,
    this.subtitle,
    this.trailing,
    this.footer,
    super.key,
  });

  final T value;
  final T groupValue;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget? footer;
  final ValueChanged<T> onSelected;

  bool get _selected => value == groupValue;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      inMutuallyExclusiveGroup: true,
      selected: _selected,
      button: true,
      label: title,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => onSelected(value),
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          child: Container(
            constraints: const BoxConstraints(
              minHeight: AppSpacing.minTapTarget,
            ),
            padding: const EdgeInsets.all(AppSpacing.cardPadding),
            decoration: BoxDecoration(
              color: _selected ? AppColors.infoTint : AppColors.surface,
              borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
              border: Border.all(
                color: _selected ? AppColors.primary : AppColors.border,
                width: _selected ? 1.5 : 1,
              ),
              boxShadow: _selected ? null : AppSpacing.cardShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Icon(
                        _selected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_off,
                        size: 20,
                        color:
                            _selected ? AppColors.primary : AppColors.muted,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: AppTypography.body.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.ink,
                            ),
                          ),
                          if (subtitle != null) ...[
                            const SizedBox(height: AppSpacing.xxs),
                            Text(subtitle!, style: AppTypography.label),
                          ],
                        ],
                      ),
                    ),
                    if (trailing != null) ...[
                      const SizedBox(width: AppSpacing.sm),
                      trailing!,
                    ],
                  ],
                ),
                if (footer != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  footer!,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Numeric stepper with 48x48 dp increment/decrement buttons.
class RaayStepper extends StatelessWidget {
  const RaayStepper({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.step = 1,
    super.key,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final int step;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final canDecrease = value - step >= min;
    final canIncrease = value + step <= max;

    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTypography.body.copyWith(fontWeight: FontWeight.w500),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                constraints: const BoxConstraints(
                  minWidth: AppSpacing.minTapTarget,
                  minHeight: AppSpacing.minTapTarget,
                ),
                tooltip: l10n.stepperDecrease,
                onPressed:
                    canDecrease ? () => onChanged(value - step) : null,
                icon: Icon(
                  Icons.remove,
                  color: canDecrease ? AppColors.ink : AppColors.disabledText,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                child: Semantics(
                  label: '$label: $value',
                  child: Text(
                    '$value',
                    style: AppTypography.body.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              IconButton(
                constraints: const BoxConstraints(
                  minWidth: AppSpacing.minTapTarget,
                  minHeight: AppSpacing.minTapTarget,
                ),
                tooltip: l10n.stepperIncrease,
                onPressed:
                    canIncrease ? () => onChanged(value + step) : null,
                icon: Icon(
                  Icons.add,
                  color: canIncrease ? AppColors.ink : AppColors.disabledText,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Rounded progress bar with optional label and semantic percentage.
class RaayProgressBar extends StatelessWidget {
  const RaayProgressBar({
    required this.progress,
    this.label,
    this.height = 8,
    this.color = AppColors.primary,
    this.trackColor = AppColors.infoTint,
    super.key,
  });

  /// Normalized progress between 0.0 and 1.0.
  final double progress;
  final String? label;
  final double height;
  final Color color;
  final Color trackColor;

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0);
    final percent = (clamped * 100).round();

    return Semantics(
      label: label,
      value: '$percent%',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label != null) ...[
            Text(label!, style: AppTypography.label),
            const SizedBox(height: AppSpacing.xs),
          ],
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.tagRadius),
            child: LinearProgressIndicator(
              value: clamped,
              minHeight: height,
              backgroundColor: trackColor,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }
}
