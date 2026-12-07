import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:raay/app/providers.dart';
import 'package:raay/app/router.dart';
import 'package:raay/core/theme/colors.dart';
import 'package:raay/core/theme/spacing.dart';
import 'package:raay/core/theme/typography.dart';
import 'package:raay/core/widgets/app_tutorial_overlay.dart';
import 'package:raay/core/widgets/widgets.dart';
import 'package:raay/data/models/models.dart';

class _HomeData {
  const _HomeData({
    required this.wallet,
    required this.mySurveys,
    required this.recommended,
    required this.liveAcceptedCount,
    required this.liveFlaggedCount,
    required this.rejectedResponse,
  });

  final Wallet wallet;
  final List<SurveyModel> mySurveys;
  final List<SurveyModel> recommended;
  final int liveAcceptedCount;
  final int liveFlaggedCount;
  final SurveyResponse? rejectedResponse;
}

final _homeDataProvider = FutureProvider<_HomeData>((ref) async {
  ref.watch(dataVersionProvider);
  final user = ref.watch(authRepositoryProvider).currentUser;
  if (user == null) {
    return const _HomeData(
      wallet: Wallet(uid: '', credits: 0, creditsPending: 0, walletPkr: 0),
      mySurveys: [],
      recommended: [],
      liveAcceptedCount: 0,
      liveFlaggedCount: 0,
      rejectedResponse: null,
    );
  }
  final wallet = await ref.read(walletRepositoryProvider).getWallet(user.uid);
  final mySurveys = await ref.read(surveyRepositoryProvider).listMySurveys(user.uid);
  final recommended = await ref
      .read(surveyRepositoryProvider)
      .listCommunitySurveys(currentUid: user.uid);
  final myResponses =
      await ref.read(responseRepositoryProvider).listMyResponses(user.uid);
  final rejected = myResponses.cast<SurveyResponse?>().firstWhere(
    (r) => r?.status == ResponseStatus.rejected,
    orElse: () => null,
  );

  var accepted = 0;
  var flagged = 0;
  final liveSurvey = mySurveys.cast<SurveyModel?>().firstWhere(
    (s) => s?.status == SurveyStatus.live,
    orElse: () => null,
  );
  if (liveSurvey != null) {
    final responses = await ref
        .read(responseRepositoryProvider)
        .listResponsesForSurvey(liveSurvey.id);
    accepted = responses.where((r) => r.status == ResponseStatus.accepted).length;
    flagged = responses
        .where((r) =>
            r.status == ResponseStatus.flagged ||
            r.status == ResponseStatus.appealed)
        .length;
  }

  return _HomeData(
    wallet: wallet,
    mySurveys: mySurveys,
    recommended: recommended.take(2).toList(),
    liveAcceptedCount: accepted,
    liveFlaggedCount: flagged,
    rejectedResponse: rejected,
  );
});

/// Screen 03: Home screen with credits hero card, active survey card, stats, notifications, and recommendations.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({this.showTour = false, super.key});

  final bool showTour;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _tourShown = false;

  @override
  void initState() {
    super.initState();
    if (widget.showTour) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted || _tourShown) return;
        _tourShown = true;
        await showAppTutorialDialog(context);
        await ref
            .read(authRepositoryProvider)
            .updateProfile(tutorialSeen: true);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider).valueOrNull ??
        ref.watch(authRepositoryProvider).currentUser;
    final asyncData = ref.watch(_homeDataProvider);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.auroraGradient),
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: () async {
              ref.read(dataVersionProvider.notifier).state++;
            },
            child: asyncData.when(
              loading: () => ListView(
                padding: const EdgeInsets.all(AppSpacing.screenMargin),
                children: const [
                  RaaySkeletonCard(),
                  SizedBox(height: AppSpacing.cardGap),
                  RaaySkeletonCard(),
                ],
              ),
              error: (err, _) => Padding(
                padding: const EdgeInsets.all(AppSpacing.screenMargin),
                child: RaayErrorState(
                  onRetry: () => ref.read(dataVersionProvider.notifier).state++,
                ),
              ),
              data: (data) {
                final firstName = (user?.displayName.trim().isNotEmpty == true)
                    ? user!.displayName.trim().split(' ').first
                    : 'Researcher';
                final liveSurvey = data.mySurveys.cast<SurveyModel?>().firstWhere(
                  (s) => s?.status == SurveyStatus.live,
                  orElse: () => null,
                );

                return ListView(
                  padding: const EdgeInsets.all(AppSpacing.screenMargin),
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Hi, $firstName',
                            style: AppTypography.title,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Notifications',
                          constraints: const BoxConstraints(
                            minWidth: AppSpacing.minTapTarget,
                            minHeight: AppSpacing.minTapTarget,
                          ),
                          onPressed: () => context.push(AppRoutes.notifications),
                          icon: const Icon(
                            Icons.notifications_outlined,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(width: 4),
                        RaayChip(
                          label: '${data.wallet.credits} credits',
                          selected: true,
                          onTap: () => context.go(AppRoutes.profile),
                        ),
                      ],
                    ),
                    if (user?.isDemo == true) ...[
                      const SizedBox(height: AppSpacing.sm),
                      RaayDemoBanner(
                        onTap: () =>
                            context.push('${AppRoutes.authOtp}?mode=signup'),
                      ),
                    ],
                    if (data.rejectedResponse != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      InkWell(
                        onTap: () => context.push(
                          '/responses/${data.rejectedResponse!.id}/rejected',
                        ),
                        borderRadius:
                            BorderRadius.circular(AppSpacing.inputRadius),
                        child: Container(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          decoration: BoxDecoration(
                            color: AppColors.errorTint,
                            borderRadius: BorderRadius.circular(
                              AppSpacing.inputRadius,
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.error_outline,
                                size: 18,
                                color: AppColors.errorText,
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Expanded(
                                child: Text(
                                  'A response was rejected. See why',
                                  style: AppTypography.tag.copyWith(
                                    color: AppColors.errorText,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right,
                                size: 18,
                                color: AppColors.errorText,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    RaayHeroCard(
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Your credits',
                                  style: AppTypography.label.copyWith(
                                    color: AppColors.onPrimary.withValues(alpha: 0.9),
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xxs),
                                Text(
                                  '${data.wallet.credits}',
                                  style: AppTypography.title.copyWith(
                                    color: AppColors.onPrimary,
                                    fontSize: 32,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xxs),
                                Text(
                                  'Earn by answering',
                                  style: AppTypography.tag.copyWith(
                                    color: AppColors.onPrimary.withValues(alpha: 0.9),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Material(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(
                              AppSpacing.tagRadius,
                            ),
                            child: InkWell(
                              onTap: () => context.go(AppRoutes.surveys),
                              borderRadius: BorderRadius.circular(
                                AppSpacing.tagRadius,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.md,
                                  vertical: AppSpacing.sm,
                                ),
                                child: Text(
                                  'Answer surveys',
                                  style: AppTypography.tag.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.cardGap),
                    if (liveSurvey != null) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('My survey', style: AppTypography.heading),
                          RaayButton(
                            label: 'View all',
                            variant: RaayButtonVariant.textLink,
                            expand: false,
                            onPressed: () => context.go(AppRoutes.mySurveys),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      RaayCard(
                        onTap: () => context.push(
                          '/surveys/${liveSurvey.id}/responses',
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    liveSurvey.title,
                                    style: AppTypography.heading,
                                  ),
                                ),
                                const RaayTag(kind: RaayTagKind.live),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            RaayProgressBar(
                              progress: liveSurvey.targetResponses > 0
                                  ? data.liveAcceptedCount /
                                      liveSurvey.targetResponses
                                  : 0,
                              label:
                                  '${data.liveAcceptedCount} / ${liveSurvey.targetResponses} responses',
                            ),
                            if (data.liveFlaggedCount > 0) ...[
                              const SizedBox(height: AppSpacing.sm),
                              InkWell(
                                onTap: () => context.push(
                                  '/surveys/${liveSurvey.id}/responses?filter=flagged',
                                ),
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.tagRadius,
                                ),
                                child: RaayTag(
                                  kind: RaayTagKind.flagged,
                                  labelOverride:
                                      '${data.liveFlaggedCount} flagged',
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.cardGap),
                    ],
                    RaayButton(
                      label: 'Create survey',
                      leadingIcon: Icons.add,
                      onPressed: () => context.push(AppRoutes.create),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    RaayButton(
                      label: 'Answer surveys',
                      variant: RaayButtonVariant.secondary,
                      onPressed: () => context.go(AppRoutes.surveys),
                    ),
                    const SizedBox(height: AppSpacing.sectionGap),
                    Text('Your stats', style: AppTypography.heading),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Expanded(
                          child: _StatTile(
                            label: 'Earned',
                            value: '${data.wallet.credits}',
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: _StatTile(
                            label: 'Answered',
                            value: '${user?.answeredCount ?? 0}',
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: _StatTile(
                            label: 'Reputation',
                            value: user?.reputation.toStringAsFixed(1) ?? '4.0',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sectionGap),
                    Text('Recommended for you', style: AppTypography.heading),
                    const SizedBox(height: AppSpacing.sm),
                    if (data.recommended.isEmpty)
                      RaayEmptyState(
                        title: 'No recommendations right now',
                        body: 'Check the Surveys tab for new studies.',
                        primaryLabel: 'Browse surveys',
                        onPrimary: () => context.go(AppRoutes.surveys),
                      )
                    else
                      ...data.recommended.map(
                        (s) => Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: RaayCard(
                            onTap: () => context.push('/surveys/${s.id}'),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        s.title,
                                        style: AppTypography.body.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: AppSpacing.xxs),
                                      Text(
                                        s.mode == CollectionMode.paid
                                            ? '${s.estimatedMinutes} min · PKR ${s.paidRewardPkr}'
                                            : '${s.estimatedMinutes} min · ${s.exchangeReward} credits',
                                        style: AppTypography.label,
                                      ),
                                    ],
                                  ),
                                ),
                                RaayTag(
                                  kind: s.mode == CollectionMode.paid
                                      ? RaayTagKind.paid
                                      : RaayTagKind.exchange,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return RaayCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        children: [
          Text(value, style: AppTypography.heading),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTypography.tag.copyWith(color: AppColors.muted),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
