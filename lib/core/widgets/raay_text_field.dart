import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:raay/core/theme/colors.dart';
import 'package:raay/core/theme/spacing.dart';
import 'package:raay/core/theme/typography.dart';
import 'package:raay/core/utils/l10n_x.dart';

/// Standard RAAY text input with label, helper/error text, counter, and optional visibility toggle.
class RaayTextField extends StatefulWidget {
  const RaayTextField({
    this.controller,
    this.label,
    this.hint,
    this.helperText,
    this.errorText,
    this.maxLength,
    this.maxLines = 1,
    this.keyboardType,
    this.inputFormatters,
    this.onChanged,
    this.obscureText = false,
    this.enabled = true,
    this.prefix,
    super.key,
  });

  final TextEditingController? controller;
  final String? label;
  final String? hint;
  final String? helperText;
  final String? errorText;
  final int? maxLength;
  final int maxLines;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final bool obscureText;
  final bool enabled;
  final Widget? prefix;

  @override
  State<RaayTextField> createState() => _RaayTextFieldState();
}

class _RaayTextFieldState extends State<RaayTextField> {
  late bool _obscured = widget.obscureText;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) ...[
          Text(
            widget.label!,
            style: AppTypography.label.copyWith(
              color: AppColors.ink,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        TextField(
          controller: widget.controller,
          enabled: widget.enabled,
          obscureText: widget.obscureText && _obscured,
          maxLength: widget.maxLength,
          maxLines: widget.obscureText ? 1 : widget.maxLines,
          keyboardType: widget.keyboardType,
          inputFormatters: widget.inputFormatters,
          onChanged: widget.onChanged,
          style: AppTypography.body.copyWith(
            color: widget.enabled ? AppColors.ink : AppColors.muted,
          ),
          decoration: InputDecoration(
            hintText: widget.hint,
            helperText: widget.errorText == null ? widget.helperText : null,
            helperMaxLines: 2,
            errorText: widget.errorText,
            errorMaxLines: 2,
            fillColor:
                widget.enabled ? AppColors.surface : AppColors.disabledFill,
            prefixIcon: widget.prefix,
            suffixIcon: widget.obscureText
                ? IconButton(
                    constraints: const BoxConstraints(
                      minWidth: AppSpacing.minTapTarget,
                      minHeight: AppSpacing.minTapTarget,
                    ),
                    tooltip: _obscured ? l10n.passwordShow : l10n.passwordHide,
                    onPressed: () => setState(() => _obscured = !_obscured),
                    icon: Icon(
                      _obscured
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: AppColors.muted,
                    ),
                  )
                : null,
          ),
        ),
      ],
    );
  }
}
