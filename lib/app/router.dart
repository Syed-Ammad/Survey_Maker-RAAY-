import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:raay/core/theme/spacing.dart';
import 'package:raay/core/theme/typography.dart';
import 'package:raay/core/utils/l10n_x.dart';
import 'package:raay/core/widgets/design_gallery_screen.dart';
import 'package:raay/core/widgets/widgets.dart';

/// Canonical route paths from Section 6.1 of RAAY_AGENT_BRIEF.md.
abstract final class AppRoutes {
  static const String onboarding = '/onboarding';
  static const String authOtp = '/auth/otp';
  static const String home = '/home';
  static const String mySurveys = '/my-surveys';
  static const String create = '/create';
  static const String createAi = '/create/ai';
  static const String createAiDraft = '/create/ai/draft';
  static const String createManual = '/create/manual';
  static const String createManualQuestion = '/create/manual/question';
  static const String createTemplates = '/create/templates';
  static const String createReview = '/create/review';
  static const String surveys = '/surveys';
  static const String surveyDetail = '/surveys/:id';
  static const String fillSurvey = '/surveys/:id/answer';
  static const String surveyDone = '/surveys/:id/done';
  static const String surveyResponses = '/surveys/:id/responses';
  static const String surveyResults = '/surveys/:id/results';
  static const String surveyShare = '/surveys/:id/share';
  static const String flagged = '/flagged';
  static const String rejectedResponse = '/responses/:rid/rejected';
  static const String profile = '/profile';
  static const String editProfile = '/profile/edit';
  static const String settings = '/settings';
  static const String settingsPrivacy = '/settings/privacy';
  static const String settingsPayout = '/settings/payout';
  static const String settingsHelp = '/settings/help';
  static const String settingsTerms = '/settings/terms';
  static const String gallery = '/gallery';
}

/// Slide-from-right transition respecting "remove animations" system setting.
CustomTransitionPage<void> buildSlidePage({
  required BuildContext context,
  required GoRouterState state,
  required Widget child,
}) {
  final disableAnimations = MediaQuery.disableAnimationsOf(context);
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration:
        disableAnimations ? Duration.zero : AppSpacing.routeMotion,
    reverseTransitionDuration:
        disableAnimations ? Duration.zero : AppSpacing.routeMotion,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (disableAnimations) return child;
      final tween = Tween<Offset>(
        begin: const Offset(1, 0),
        end: Offset.zero,
      ).chain(CurveTween(curve: Curves.easeOut));
      return SlideTransition(position: animation.drive(tween), child: child);
    },
  );
}

/// Root GoRouter provider (skeleton in Milestone 0/1; wired to screens in Milestones 3-8).
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
      ShellRoute(
        builder: (context, state, child) => _MainShellScaffold(
          location: state.uri.path,
          child: child,
        ),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: _FoundationHomePlaceholder(),
            ),
          ),
          GoRoute(
            path: AppRoutes.mySurveys,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: _FoundationHomePlaceholder(),
            ),
          ),
          GoRoute(
            path: AppRoutes.surveys,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: _FoundationHomePlaceholder(),
            ),
          ),
          GoRoute(
            path: AppRoutes.flagged,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: _FoundationHomePlaceholder(),
            ),
          ),
          GoRoute(
            path: AppRoutes.profile,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: _FoundationHomePlaceholder(),
            ),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.gallery,
        pageBuilder: (context, state) => buildSlidePage(
          context: context,
          state: state,
          child: const DesignGalleryScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.create,
        pageBuilder: (context, state) => buildSlidePage(
          context: context,
          state: state,
          child: const _FoundationHomePlaceholder(showBack: true),
        ),
      ),
    ],
  );
});

class _MainShellScaffold extends StatelessWidget {
  const _MainShellScaffold({required this.location, required this.child});

  final String location;
  final Widget child;

  int get _currentIndex {
    if (location.startsWith(AppRoutes.surveys)) return 1;
    if (location.startsWith(AppRoutes.flagged)) return 3;
    if (location.startsWith(AppRoutes.profile)) return 4;
    return 0;
  }

  void _onTap(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go(AppRoutes.home);
      case 1:
        context.go(AppRoutes.surveys);
      case 2:
        context.push(AppRoutes.create);
      case 3:
        context.go(AppRoutes.flagged);
      case 4:
        context.go(AppRoutes.profile);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: RaayBottomBar(
        currentIndex: _currentIndex,
        onTap: (index) => _onTap(context, index),
      ),
    );
  }
}

class _FoundationHomePlaceholder extends StatelessWidget {
  const _FoundationHomePlaceholder({this.showBack = false});

  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: RaayTopBar(title: l10n.appTitle, showBack: showBack),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.screenMargin),
        child: Center(
          child: RaayCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.milestonePlaceholderTitle,
                  style: AppTypography.title,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.milestonePlaceholderSubtitle,
                  style: AppTypography.label,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.lg),
                RaayButton(
                  label: l10n.openDesignGallery,
                  onPressed: () => context.push(AppRoutes.gallery),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
