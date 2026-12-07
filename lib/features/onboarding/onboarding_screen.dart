import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:raay/app/providers.dart';
import 'package:raay/app/router.dart';
import 'package:raay/core/theme/colors.dart';
import 'package:raay/core/theme/spacing.dart';
import 'package:raay/core/theme/typography.dart';
import 'package:raay/core/utils/l10n_x.dart';
import 'package:raay/core/widgets/widgets.dart';

/// Screen 01: Onboarding (3 slides, stacked widget illustrations, no Skip button).
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _pageIndex = 0;
  bool _loadingDemo = false;

  static const _slides = [
    (
      title: 'Create surveys in minutes',
      subtitle: 'Build manually or let AI draft your questions.',
      icon: Icons.auto_awesome_outlined,
    ),
    (
      title: 'Reach genuine people',
      subtitle: 'Every response is checked for quality.',
      icon: Icons.verified_user_outlined,
    ),
    (
      title: 'Earn as you answer',
      subtitle: 'Collect credits and spend them on your own survey.',
      icon: Icons.stars_outlined,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int index) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (disableAnimations) {
      _pageController.jumpToPage(index);
    } else {
      _pageController.animateToPage(
        index,
        duration: AppSpacing.routeMotion,
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _enterDemo() async {
    setState(() => _loadingDemo = true);
    try {
      await ref.read(authRepositoryProvider).enterDemoMode();
      if (mounted) context.go(AppRoutes.home);
    } finally {
      if (mounted) setState(() => _loadingDemo = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.auroraGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.screenMargin),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSpacing.xs),
                Center(
                  child: Text(l10n.appTitle, style: AppTypography.wordmark),
                ),
                const SizedBox(height: AppSpacing.md),
                const _OnboardingHeroIllustration(),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  height: 112,
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _slides.length,
                    onPageChanged: (i) => setState(() => _pageIndex = i),
                    itemBuilder: (context, index) {
                      final slide = _slides[index];
                      return Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            slide.title,
                            textAlign: TextAlign.center,
                            style: AppTypography.title,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            slide.subtitle,
                            textAlign: TextAlign.center,
                            style: AppTypography.label,
                          ),
                        ],
                      );
                    },
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_slides.length, (i) {
                    final active = i == _pageIndex;
                    return Semantics(
                      button: true,
                      selected: active,
                      label: 'Slide ${i + 1} of ${_slides.length}',
                      child: InkWell(
                        onTap: () => _goToPage(i),
                        borderRadius: BorderRadius.circular(AppSpacing.tagRadius),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 14,
                          ),
                          child: AnimatedContainer(
                            duration: MediaQuery.disableAnimationsOf(context)
                                ? Duration.zero
                                : AppSpacing.fadeMotion,
                            width: active ? 24 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: active
                                  ? AppColors.primary
                                  : AppColors.border,
                              borderRadius: BorderRadius.circular(
                                AppSpacing.tagRadius,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: AppSpacing.sm),
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.successTint,
                      borderRadius: BorderRadius.circular(AppSpacing.tagRadius),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.card_giftcard_outlined,
                          size: 16,
                          color: AppColors.successText,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          'Rs 100 welcome bonus (demo credit)',
                          style: AppTypography.tag.copyWith(
                            color: AppColors.successText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                RaayButton(
                  label: 'Sign up',
                  onPressed: () => context.push('${AppRoutes.authOtp}?mode=signup'),
                ),
                const SizedBox(height: AppSpacing.sm),
                RaayButton(
                  label: 'Try demo account',
                  variant: RaayButtonVariant.secondary,
                  isLoading: _loadingDemo,
                  onPressed: _enterDemo,
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  'Explore with sample surveys, no sign-up',
                  textAlign: TextAlign.center,
                  style: AppTypography.tag.copyWith(color: AppColors.muted),
                ),
                const SizedBox(height: AppSpacing.sm),
                Center(
                  child: RaayButton(
                    label: 'I already have an account',
                    variant: RaayButtonVariant.textLink,
                    expand: false,
                    onPressed: () =>
                        context.push('${AppRoutes.authOtp}?mode=login'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingHeroIllustration extends StatelessWidget {
  const _OnboardingHeroIllustration();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 240,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        boxShadow: AppSpacing.primaryButtonShadow,
      ),
      child: Stack(
        children: [
          Positioned(
            top: 8,
            left: 8,
            right: 52,
            child: RaayCard(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Row(
                children: [
                  const Icon(Icons.star, color: AppColors.flag, size: 18),
                  const Icon(Icons.star, color: AppColors.flag, size: 18),
                  const Icon(Icons.star, color: AppColors.flag, size: 18),
                  const Icon(Icons.star, color: AppColors.flag, size: 18),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      'Genuine insights',
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.tag.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 76,
            left: 24,
            right: 12,
            child: RaayCard(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '87 / 150 responses',
                    style: AppTypography.tag.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const RaayProgressBar(progress: 87 / 150),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 8,
            left: 8,
            right: 60,
            child: RaayCard(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs + 2,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.verified_outlined,
                    color: AppColors.successText,
                    size: 18,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      'Verified responses only',
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.tag.copyWith(
                        color: AppColors.successText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
