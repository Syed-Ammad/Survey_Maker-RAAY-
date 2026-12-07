import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:raay/app/providers.dart';
import 'package:raay/core/theme/spacing.dart';
import 'package:raay/core/widgets/design_gallery_screen.dart';
import 'package:raay/core/widgets/widgets.dart';
import 'package:raay/features/auth/phone_otp_screen.dart';
import 'package:raay/features/auth/profile_setup_screen.dart';
import 'package:raay/features/create/add_edit_question_screen.dart';
import 'package:raay/features/create/ai_draft_review_screen.dart';
import 'package:raay/features/create/ai_generate_screen.dart';
import 'package:raay/features/create/choose_method_screen.dart';
import 'package:raay/features/create/manual_builder_screen.dart';
import 'package:raay/features/create/review_publish_screen.dart';
import 'package:raay/features/create/templates_screen.dart';
import 'package:raay/features/home/home_screen.dart';
import 'package:raay/features/my_surveys/my_surveys_screen.dart';
import 'package:raay/features/notifications/notifications_screen.dart';
import 'package:raay/features/onboarding/onboarding_screen.dart';
import 'package:raay/features/onboarding/welcome_celebration_screen.dart';
import 'package:raay/features/profile/profile_screen.dart';
import 'package:raay/features/profile/settings_screen.dart';
import 'package:raay/features/profile/utility_screens.dart';
import 'package:raay/features/respondent/confirmation_screen.dart';
import 'package:raay/features/respondent/fill_survey_screen.dart';
import 'package:raay/features/respondent/rejected_response_screen.dart';
import 'package:raay/features/respondent/survey_detail_screen.dart';
import 'package:raay/features/respondent/survey_list_screen.dart';
import 'package:raay/features/responses/flagged_tab_screen.dart';
import 'package:raay/features/responses/responses_flagged_screen.dart';
import 'package:raay/features/responses/results_summary_screen.dart';
import 'package:raay/features/sharing/share_survey_screen.dart';

/// Canonical route paths from Section 6.1 of RAAY_AGENT_BRIEF.md.
abstract final class AppRoutes {
  static const String onboarding = '/onboarding';
  static const String authOtp = '/auth/otp';
  static const String profileSetup = '/auth/profile-setup';
  static const String welcomeCelebration = '/auth/welcome';
  static const String notifications = '/notifications';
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

/// Full GoRouter configuration wiring all screens (01-22, U1-U6, /gallery, profile setup, welcome, notifications).
final routerProvider = Provider<GoRouter>((ref) {
  final authRepo = ref.read(authRepositoryProvider);

  return GoRouter(
    initialLocation:
        authRepo.currentUser != null ? AppRoutes.home : AppRoutes.onboarding,
    redirect: (context, state) {
      final signedIn = authRepo.currentUser != null;
      final path = state.uri.path;
      final isPublic =
          path == AppRoutes.onboarding ||
          path == AppRoutes.authOtp ||
          path == AppRoutes.gallery;

      if (!signedIn && !isPublic) {
        return AppRoutes.onboarding;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.onboarding,
        pageBuilder: (context, state) => const NoTransitionPage(
          child: OnboardingScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.authOtp,
        pageBuilder: (context, state) => buildSlidePage(
          context: context,
          state: state,
          child: PhoneOtpScreen(
            mode: state.uri.queryParameters['mode'] ?? 'signup',
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.profileSetup,
        pageBuilder: (context, state) => buildSlidePage(
          context: context,
          state: state,
          child: const ProfileSetupScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.welcomeCelebration,
        pageBuilder: (context, state) => const NoTransitionPage(
          child: WelcomeCelebrationScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        pageBuilder: (context, state) => buildSlidePage(
          context: context,
          state: state,
          child: const NotificationsScreen(),
        ),
      ),
      ShellRoute(
        builder: (context, state, child) => _MainShellScaffold(
          location: state.uri.path,
          child: child,
        ),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            pageBuilder: (context, state) => NoTransitionPage(
              child: HomeScreen(
                showTour: state.uri.queryParameters['tour'] == 'true',
              ),
            ),
          ),
          GoRoute(
            path: AppRoutes.mySurveys,
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: MySurveysScreen()),
          ),
          GoRoute(
            path: AppRoutes.surveys,
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: SurveyListScreen()),
          ),
          GoRoute(
            path: AppRoutes.flagged,
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: FlaggedTabScreen()),
          ),
          GoRoute(
            path: AppRoutes.profile,
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: ProfileScreen()),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.create,
        pageBuilder: (context, state) => buildSlidePage(
          context: context,
          state: state,
          child: const ChooseMethodScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.createAi,
        pageBuilder: (context, state) => buildSlidePage(
          context: context,
          state: state,
          child: const AiGenerateScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.createAiDraft,
        pageBuilder: (context, state) => buildSlidePage(
          context: context,
          state: state,
          child: const AiDraftReviewScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.createManual,
        pageBuilder: (context, state) => buildSlidePage(
          context: context,
          state: state,
          child: ManualBuilderScreen(
            draftId: state.uri.queryParameters['draftId'],
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.createManualQuestion,
        pageBuilder: (context, state) => buildSlidePage(
          context: context,
          state: state,
          child: AddEditQuestionScreen(
            questionId: state.uri.queryParameters['qid'],
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.createTemplates,
        pageBuilder: (context, state) => buildSlidePage(
          context: context,
          state: state,
          child: const TemplatesScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.createReview,
        pageBuilder: (context, state) => buildSlidePage(
          context: context,
          state: state,
          child: const ReviewPublishScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.surveyShare,
        pageBuilder: (context, state) => buildSlidePage(
          context: context,
          state: state,
          child: ShareSurveyScreen(
            surveyId: state.pathParameters['id']!,
            firstPublish: state.uri.queryParameters['firstPublish'] == 'true',
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.surveyResponses,
        pageBuilder: (context, state) => buildSlidePage(
          context: context,
          state: state,
          child: ResponsesFlaggedScreen(
            surveyId: state.pathParameters['id']!,
            initialFlaggedOnly:
                state.uri.queryParameters['filter'] == 'flagged',
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.surveyResults,
        pageBuilder: (context, state) => buildSlidePage(
          context: context,
          state: state,
          child: ResultsSummaryScreen(surveyId: state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: AppRoutes.fillSurvey,
        pageBuilder: (context, state) => buildSlidePage(
          context: context,
          state: state,
          child: FillSurveyScreen(surveyId: state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: AppRoutes.surveyDone,
        pageBuilder: (context, state) => buildSlidePage(
          context: context,
          state: state,
          child: ConfirmationScreen(
            rewardCredits:
                int.tryParse(state.uri.queryParameters['reward'] ?? '8') ?? 8,
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.surveyDetail,
        pageBuilder: (context, state) => buildSlidePage(
          context: context,
          state: state,
          child: SurveyDetailScreen(surveyId: state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: AppRoutes.rejectedResponse,
        pageBuilder: (context, state) => buildSlidePage(
          context: context,
          state: state,
          child: RejectedResponseScreen(
            responseId: state.pathParameters['rid']!,
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.settings,
        pageBuilder: (context, state) => buildSlidePage(
          context: context,
          state: state,
          child: const SettingsScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.settingsPrivacy,
        pageBuilder: (context, state) => buildSlidePage(
          context: context,
          state: state,
          child: const WhatWeCheckScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.settingsPayout,
        pageBuilder: (context, state) => buildSlidePage(
          context: context,
          state: state,
          child: const PayoutMethodScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.editProfile,
        pageBuilder: (context, state) => buildSlidePage(
          context: context,
          state: state,
          child: const EditProfileScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.settingsHelp,
        pageBuilder: (context, state) => buildSlidePage(
          context: context,
          state: state,
          child: const HelpSupportScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.settingsTerms,
        pageBuilder: (context, state) => buildSlidePage(
          context: context,
          state: state,
          child: const TermsScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.gallery,
        pageBuilder: (context, state) => buildSlidePage(
          context: context,
          state: state,
          child: const DesignGalleryScreen(),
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
