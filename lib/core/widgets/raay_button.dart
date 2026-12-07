import 'package:flutter/material.dart';
import 'package:raay/core/theme/colors.dart';
import 'package:raay/core/theme/spacing.dart';
import 'package:raay/core/theme/typography.dart';
import 'package:raay/core/utils/l10n_x.dart';

/// Visual hierarchy variants for [RaayButton].
enum RaayButtonVariant { primary, secondary, textLink, destructive }

/// RAAY standard button with loading (width-preserving), disabled, and pressed states.
class RaayButton extends StatefulWidget {
  const RaayButton({
    required this.label,
    required this.onPressed,
    this.variant = RaayButtonVariant.primary,
    this.isLoading = false,
    this.leadingIcon,
    this.expand = true,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final RaayButtonVariant variant;
  final bool isLoading;
  final IconData? leadingIcon;
  final bool expand;

  @override
  State<RaayButton> createState() => _RaayButtonState();
}

class _RaayButtonState extends State<RaayButton> {
  bool _isPressed = false;

  bool get _isEnabled => widget.onPressed != null && !widget.isLoading;

  double get _height => widget.variant == RaayButtonVariant.primary
      ? AppSpacing.primaryButtonHeight
      : AppSpacing.buttonHeight;

  Color _backgroundColor() {
    if (!_isEnabled) {
      return widget.variant == RaayButtonVariant.textLink
          ? Colors.transparent
          : AppColors.disabledFill;
    }
    switch (widget.variant) {
      case RaayButtonVariant.primary:
        return _isPressed ? AppColors.primaryPressed : AppColors.primary;
      case RaayButtonVariant.secondary:
        return _isPressed ? AppColors.infoTint : AppColors.surface;
      case RaayButtonVariant.textLink:
        return _isPressed
            ? AppColors.infoTint.withValues(alpha: 0.6)
            : Colors.transparent;
      case RaayButtonVariant.destructive:
        return _isPressed ? AppColors.errorText : AppColors.error;
    }
  }

  Color _foregroundColor() {
    if (!_isEnabled) {
      return widget.variant == RaayButtonVariant.textLink
          ? AppColors.disabledText
          : AppColors.disabledText;
    }
    switch (widget.variant) {
      case RaayButtonVariant.primary:
      case RaayButtonVariant.destructive:
        return AppColors.onPrimary;
      case RaayButtonVariant.secondary:
        return AppColors.ink;
      case RaayButtonVariant.textLink:
        return AppColors.primary;
    }
  }

  Border? _border() {
    if (widget.variant != RaayButtonVariant.secondary) return null;
    return Border.all(
      color: _isEnabled ? AppColors.border : AppColors.disabledFill,
    );
  }

  List<BoxShadow>? _shadows() {
    if (!_isEnabled || widget.variant != RaayButtonVariant.primary) {
      return null;
    }
    return AppSpacing.primaryButtonShadow;
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion ? Duration.zero : AppSpacing.fastMotion;
    final fg = _foregroundColor();

    final labelRow = Row(
      mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.leadingIcon != null) ...[
          Icon(widget.leadingIcon, size: 18, color: fg),
          const SizedBox(width: AppSpacing.xs),
        ],
        Flexible(
          child: Text(
            widget.label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.buttonLabel.copyWith(color: fg),
          ),
        ),
      ],
    );

    final content = Stack(
      alignment: Alignment.center,
      children: [
        // Keeps button width identical when switching into loading state.
        Opacity(opacity: widget.isLoading ? 0 : 1, child: labelRow),
        if (widget.isLoading)
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              valueColor: AlwaysStoppedAnimation<Color>(fg),
            ),
          ),
      ],
    );

    return Semantics(
      button: true,
      enabled: _isEnabled,
      label: widget.isLoading
          ? '${widget.label}, ${context.l10n.loading}'
          : widget.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _isEnabled ? (_) => setState(() => _isPressed = true) : null,
        onTapUp: _isEnabled ? (_) => setState(() => _isPressed = false) : null,
        onTapCancel:
            _isEnabled ? () => setState(() => _isPressed = false) : null,
        onTap: _isEnabled ? widget.onPressed : null,
        child: AnimatedContainer(
          duration: duration,
          curve: Curves.easeOut,
          constraints: BoxConstraints(
            minHeight: _height,
            minWidth: AppSpacing.minTapTarget,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: _backgroundColor(),
            borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
            border: _border(),
            boxShadow: _shadows(),
          ),
          child: content,
        ),
      ),
    );
  }
}
