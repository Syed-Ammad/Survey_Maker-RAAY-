import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:raay/app/providers.dart';
import 'package:raay/app/router.dart';
import 'package:raay/core/theme/spacing.dart';
import 'package:raay/core/theme/typography.dart';
import 'package:raay/core/widgets/widgets.dart';
import 'package:raay/data/models/models.dart';

final _mySurveysProvider = FutureProvider<
    List<({SurveyModel survey, int accepted, int flagged})>>((ref) async {
  ref.watch(dataVersionProvider);
  final user = ref.watch(authRepositoryProvider).currentUser;
  if (user == null) return const [];
  final surveys = await ref.read(surveyRepositoryProvider).listMySurveys(user.uid);
  final respRepo = ref.read(responseRepositoryProvider);
  final items = <({SurveyModel survey, int accepted, int flagged})>[];
  for (final s in surveys) {
    final responses = await respRepo.listResponsesForSurvey(s.id);
    items.add((
      survey: s,
      accepted: responses.where((r) => r.status == ResponseStatus.accepted).length,
      flagged: responses
          .where((r) =>
              r.status == ResponseStatus.flagged ||
              r.status == ResponseStatus.appealed)
          .length,
    ));
  }
  return items;
});

/// Screen 04: My surveys with Live, Drafts, and Closed tabs + empty state.
class MySurveysScreen extends ConsumerStatefulWidget {
  const MySurveysScreen({super.key});

  @override
  ConsumerState<MySurveysScreen> createState() => _MySurveysScreenState();
}

class _MySurveysScreenState extends ConsumerState<MySurveysScreen> {
  SurveyStatus _selectedTab = SurveyStatus.live;

  @override
  Widget build(BuildContext context) {
    final asyncItems = ref.watch(_mySurveysProvider);

    return Scaffold(
      appBar: const RaayTopBar(title: 'My surveys', showBack: false),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenMargin,
              vertical: AppSpacing.xs,
            ),
            child: Row(
              children: [
                RaayChip(
                  label: 'Live',
                  selected: _selectedTab == SurveyStatus.live,
                  onTap: () => setState(() => _selectedTab = SurveyStatus.live),
                ),
                const SizedBox(width: AppSpacing.xs),
                RaayChip(
                  label: 'Drafts',
                  selected: _selectedTab == SurveyStatus.draft,
                  onTap: () => setState(() => _selectedTab = SurveyStatus.draft),
                ),
                const SizedBox(width: AppSpacing.xs),
                RaayChip(
                  label: 'Closed',
                  selected: _selectedTab == SurveyStatus.closed,
                  onTap: () => setState(() => _selectedTab = SurveyStatus.closed),
                ),
              ],
            ),
          ),
          Expanded(
            child: asyncItems.when(
              loading: () => ListView(
                padding: const EdgeInsets.all(AppSpacing.screenMargin),
                children: const [RaaySkeletonCard(), SizedBox(height: 16), RaaySkeletonCard()],
              ),
              error: (_, _) => Padding(
                padding: const EdgeInsets.all(AppSpacing.screenMargin),
                child: RaayErrorState(
                  onRetry: () => ref.read(dataVersionProvider.notifier).state++,
                ),
              ),
              data: (all) {
                final filtered = all
                    .where((item) => item.survey.status == _selectedTab)
                    .toList();
                if (filtered.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.screenMargin),
                      child: RaayEmptyState(
                        title: 'No surveys yet',
                        body:
                            'Create your first survey or answer surveys to earn credits.',
                        primaryLabel: 'Create your first survey',
                        onPrimary: () => context.push(AppRoutes.create),
                        secondaryLabel: 'Browse surveys',
                        onSecondary: () => context.go(AppRoutes.surveys),
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.screenMargin),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.cardGap),
                  itemBuilder: (context, index) {
                    final item = filtered[index];
                    final s = item.survey;
                    return RaayCard(
                      onTap: () {
                        if (s.status == SurveyStatus.draft) {
                          context.push('${AppRoutes.createManual}?draftId=${s.id}');
                        } else {
                          context.push('/surveys/${s.id}/responses');
                        }
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(s.title, style: AppTypography.heading),
                              ),
                              RaayTag(
                                kind: switch (s.status) {
                                  SurveyStatus.live => RaayTagKind.live,
                                  SurveyStatus.paused => RaayTagKind.flagged,
                                  SurveyStatus.draft => RaayTagKind.pending,
                                  SurveyStatus.closed => RaayTagKind.accepted,
                                },
                                labelOverride: switch (s.status) {
                                  SurveyStatus.live => 'Live',
                                  SurveyStatus.paused => 'Paused',
                                  SurveyStatus.draft => 'Draft',
                                  SurveyStatus.closed => 'Closed',
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            '${s.questions.length} questions · ${s.estimatedMinutes} min',
                            style: AppTypography.label,
                          ),
                          if (s.status != SurveyStatus.draft) ...[
                            const SizedBox(height: AppSpacing.sm),
                            RaayProgressBar(
                              progress: s.targetResponses > 0
                                  ? item.accepted / s.targetResponses
                                  : 0,
                              label:
                                  '${item.accepted} / ${s.targetResponses} responses',
                            ),
                            if (item.flagged > 0) ...[
                              const SizedBox(height: AppSpacing.xs),
                              RaayTag(
                                kind: RaayTagKind.flagged,
                                labelOverride: '${item.flagged} flagged',
                              ),
                            ],
                          ],
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
