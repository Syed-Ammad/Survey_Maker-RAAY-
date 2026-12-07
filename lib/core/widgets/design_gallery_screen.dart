import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:raay/app/providers.dart';
import 'package:raay/core/theme/colors.dart';
import 'package:raay/core/theme/spacing.dart';
import 'package:raay/core/theme/typography.dart';
import 'package:raay/core/utils/l10n_x.dart';
import 'package:raay/core/widgets/widgets.dart';

/// Debug showcase screen rendering every core design-system component & state.
class DesignGalleryScreen extends ConsumerStatefulWidget {
  const DesignGalleryScreen({super.key});

  @override
  ConsumerState<DesignGalleryScreen> createState() =>
      _DesignGalleryScreenState();
}

class _DesignGalleryScreenState extends ConsumerState<DesignGalleryScreen> {
  final TextEditingController _titleController = TextEditingController();
  bool _chipSelected = true;
  bool _toggleValue = true;
  String _modeValue = 'exchange';
  int _stepperValue = 150;
  int _bottomIndex = 0;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = ref.watch(localeProvider);

    return Scaffold(
      appBar: RaayTopBar(
        title: l10n.galleryTitle,
        actions: [
          IconButton(
            constraints: const BoxConstraints(
              minWidth: AppSpacing.minTapTarget,
              minHeight: AppSpacing.minTapTarget,
            ),
            tooltip: l10n.gallerySwitchLocale,
            onPressed: () {
              ref.read(localeProvider.notifier).state =
                  locale.languageCode == 'en'
                      ? const Locale('ur')
                      : const Locale('en');
            },
            icon: const Icon(Icons.translate, color: AppColors.ink),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenMargin),
        children: [
          const RaayOfflineBanner(),
          const SizedBox(height: AppSpacing.sm),
          RaayDemoBanner(
            onTap: () => RaayToast.show(context, message: l10n.demoBanner),
          ),
          const SizedBox(height: AppSpacing.sectionGap),
          Text(l10n.galleryButtons, style: AppTypography.heading),
          const SizedBox(height: AppSpacing.sm),
          RaayButton(
            label: l10n.galleryPrimaryButton,
            onPressed: () =>
                RaayToast.show(context, message: l10n.galleryPrimaryButton),
          ),
          const SizedBox(height: AppSpacing.sm),
          RaayButton(
            label: l10n.gallerySecondaryButton,
            variant: RaayButtonVariant.secondary,
            onPressed: () {},
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: RaayButton(
                  label: l10n.galleryDisabledButton,
                  onPressed: null,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: RaayButton(
                  label: l10n.galleryLoadingButton,
                  isLoading: true,
                  onPressed: () {},
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              RaayButton(
                label: l10n.galleryTextLink,
                variant: RaayButtonVariant.textLink,
                expand: false,
                onPressed: () {},
              ),
              RaayButton(
                label: l10n.galleryDestructiveButton,
                variant: RaayButtonVariant.destructive,
                expand: false,
                onPressed: () {},
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sectionGap),
          Text(l10n.galleryCards, style: AppTypography.heading),
          const SizedBox(height: AppSpacing.sm),
          RaayHeroCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.galleryHeroLabel,
                  style: AppTypography.label.copyWith(
                    color: AppColors.onPrimary.withValues(alpha: 0.9),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  '120',
                  style: AppTypography.title.copyWith(
                    color: AppColors.onPrimary,
                    fontSize: 32,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  l10n.galleryHeroCaption,
                  style: AppTypography.label.copyWith(
                    color: AppColors.onPrimary.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.cardGap),
          RaayCard(
            onTap: () {},
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.galleryCardTitle,
                        style: AppTypography.heading,
                      ),
                    ),
                    const RaayTag(kind: RaayTagKind.live),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(l10n.galleryCardSubtitle, style: AppTypography.label),
                const SizedBox(height: AppSpacing.sm),
                const RaayProgressBar(progress: 87 / 150),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sectionGap),
          Text(l10n.galleryTagsChips, style: AppTypography.heading),
          const SizedBox(height: AppSpacing.sm),
          const Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              RaayTag(kind: RaayTagKind.live),
              RaayTag(kind: RaayTagKind.flagged),
              RaayTag(kind: RaayTagKind.rejected),
              RaayTag(kind: RaayTagKind.accepted),
              RaayTag(kind: RaayTagKind.pending),
              RaayTag(kind: RaayTagKind.exchange),
              RaayTag(kind: RaayTagKind.paid),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              RaayChip(
                label: l10n.tagExchange,
                selected: _chipSelected,
                onTap: () => setState(() => _chipSelected = !_chipSelected),
              ),
              RaayChip(
                label: l10n.tagPaid,
                selected: !_chipSelected,
                onTap: () => setState(() => _chipSelected = !_chipSelected),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sectionGap),
          Text(l10n.galleryInputsControls, style: AppTypography.heading),
          const SizedBox(height: AppSpacing.sm),
          RaayTextField(
            controller: _titleController,
            label: l10n.galleryTextFieldLabel,
            hint: l10n.galleryTextFieldHint,
            helperText: l10n.galleryTextFieldHelper,
            errorText: _titleController.text.isNotEmpty &&
                    _titleController.text.trim().length < 3
                ? l10n.galleryTextFieldError
                : null,
            maxLength: 120,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AppSpacing.sm),
          RaayCard(
            child: Column(
              children: [
                RaayToggle(
                  label: l10n.galleryToggleLabel,
                  subtitle: l10n.galleryToggleSubtitle,
                  value: _toggleValue,
                  onChanged: (v) => setState(() => _toggleValue = v),
                ),
                const Divider(),
                const SizedBox(height: AppSpacing.xs),
                RaayStepper(
                  label: l10n.galleryStepperLabel,
                  value: _stepperValue,
                  min: 10,
                  max: 1000,
                  step: 10,
                  onChanged: (v) => setState(() => _stepperValue = v),
                ),
                const SizedBox(height: AppSpacing.md),
                RaayProgressBar(
                  progress: 0.3,
                  label: l10n.galleryProgressLabel,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          RaayRadioCard<String>(
            value: 'exchange',
            groupValue: _modeValue,
            title: l10n.galleryRadioExchangeTitle,
            subtitle: l10n.galleryRadioExchangeSubtitle,
            trailing: const RaayTag(kind: RaayTagKind.exchange),
            onSelected: (v) => setState(() => _modeValue = v),
          ),
          const SizedBox(height: AppSpacing.sm),
          RaayRadioCard<String>(
            value: 'paid',
            groupValue: _modeValue,
            title: l10n.galleryRadioPaidTitle,
            subtitle: l10n.galleryRadioPaidSubtitle,
            trailing: const RaayTag(kind: RaayTagKind.paid),
            onSelected: (v) => setState(() => _modeValue = v),
          ),
          const SizedBox(height: AppSpacing.sectionGap),
          Text(l10n.galleryStatesOverlays, style: AppTypography.heading),
          const SizedBox(height: AppSpacing.sm),
          const RaaySkeletonCard(),
          const SizedBox(height: AppSpacing.sm),
          RaayEmptyState(
            title: l10n.emptyDefaultTitle,
            body: l10n.emptyDefaultBody,
            primaryLabel: l10n.galleryShowToast,
            onPrimary: () => RaayToast.show(
              context,
              message: l10n.galleryToastMessage,
              actionLabel: l10n.undo,
              onAction: () {},
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          RaayErrorState(onRetry: () {}),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: RaayButton(
                  label: l10n.galleryShowSheet,
                  variant: RaayButtonVariant.secondary,
                  onPressed: () {
                    showRaayBottomSheet<void>(
                      context: context,
                      title: l10n.gallerySheetTitle,
                      builder: (ctx) => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.gallerySheetBody,
                            style: AppTypography.body,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          RaayButton(
                            label: l10n.close,
                            onPressed: () => Navigator.of(ctx).pop(),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: RaayButton(
                  label: l10n.galleryShowDialog,
                  variant: RaayButtonVariant.secondary,
                  onPressed: () async {
                    await showRaayConfirmDialog(
                      context: context,
                      title: l10n.galleryDialogTitle,
                      body: l10n.galleryDialogBody,
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
      bottomNavigationBar: RaayBottomBar(
        currentIndex: _bottomIndex,
        onTap: (index) => setState(() => _bottomIndex = index),
      ),
    );
  }
}
