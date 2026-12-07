import 'package:flutter/material.dart';
import 'package:raay/core/theme/colors.dart';
import 'package:raay/core/theme/spacing.dart';
import 'package:raay/core/theme/typography.dart';
import 'package:raay/core/utils/l10n_x.dart';

/// Top app bar with centered title and optional router-aware back button.
class RaayTopBar extends StatelessWidget implements PreferredSizeWidget {
  const RaayTopBar({
    required this.title,
    this.showBack = true,
    this.onBack,
    this.actions,
    this.backgroundColor,
    super.key,
  });

  final String title;
  final bool showBack;
  final VoidCallback? onBack;
  final List<Widget>? actions;
  final Color? backgroundColor;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppBar(
      backgroundColor: backgroundColor ?? AppColors.background,
      centerTitle: true,
      automaticallyImplyLeading: false,
      leading: showBack
          ? IconButton(
              constraints: const BoxConstraints(
                minWidth: AppSpacing.minTapTarget,
                minHeight: AppSpacing.minTapTarget,
              ),
              tooltip: l10n.backLabel,
              onPressed: onBack ?? () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.arrow_back, color: AppColors.ink),
            )
          : null,
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.heading,
      ),
      actions: actions,
    );
  }
}

/// Five-item bottom navigation bar matching Section 4.4.
class RaayBottomBar extends StatelessWidget {
  const RaayBottomBar({
    required this.currentIndex,
    required this.onTap,
    super.key,
  });

  /// Active tab index: 0=Home, 1=Surveys, 2=Create, 3=Flagged, 4=Profile.
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = [
      (icon: Icons.home_outlined, activeIcon: Icons.home, label: l10n.navHome),
      (
        icon: Icons.list_alt_outlined,
        activeIcon: Icons.list_alt,
        label: l10n.navSurveys,
      ),
      (
        icon: Icons.add_circle_outline,
        activeIcon: Icons.add_circle,
        label: l10n.navCreate,
      ),
      (
        icon: Icons.flag_outlined,
        activeIcon: Icons.flag,
        label: l10n.navFlagged,
      ),
      (
        icon: Icons.person_outline,
        activeIcon: Icons.person,
        label: l10n.navProfile,
      ),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xs,
            vertical: AppSpacing.xs,
          ),
          child: Row(
            children: List.generate(items.length, (index) {
              final item = items[index];
              final selected = index == currentIndex;
              final fg = selected ? AppColors.infoText : AppColors.muted;

              return Expanded(
                child: Semantics(
                  button: true,
                  selected: selected,
                  label: item.label,
                  child: InkWell(
                    onTap: () => onTap(index),
                    borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: AppSpacing.minTapTarget,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                              vertical: AppSpacing.xxs,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppColors.infoTint
                                  : Colors.transparent,
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.tagRadius),
                            ),
                            child: Icon(
                              selected ? item.activeIcon : item.icon,
                              size: 22,
                              color: fg,
                            ),
                          ),
                          const SizedBox(height: 2),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              item.label,
                              maxLines: 1,
                              style: AppTypography.tag.copyWith(
                                color: fg,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
