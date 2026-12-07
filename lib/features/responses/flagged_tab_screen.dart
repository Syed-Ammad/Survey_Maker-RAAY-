import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:raay/app/providers.dart';
import 'package:raay/core/theme/colors.dart';
import 'package:raay/core/theme/spacing.dart';
import 'package:raay/core/theme/typography.dart';
import 'package:raay/core/widgets/widgets.dart';
import 'package:raay/data/models/models.dart';

class _FlaggedSurveySummary {
  const _FlaggedSurveySummary({
    required this.survey,
    required this.needsReviewCount,
    required this.resolvedCount,
    required this.reasonSummary,
  });

  final SurveyModel survey;
  final int needsReviewCount;
  final int resolvedCount;
  final String reasonSummary;
}

final _flaggedOverviewProvider =
    FutureProvider<List<_FlaggedSurveySummary>>((ref) async {
  ref.watch(dataVersionProvider);
  final user = ref.watch(authRepositoryProvider).currentUser;
  if (user == null) return const [];
  final surveys =
      await ref.read(surveyRepositoryProvider).listMySurveys(user.uid);
  final respRepo = ref.read(responseRepositoryProvider);
  final summaries = <_FlaggedSurveySummary>[];

  for (final s in surveys) {
    final resps = await respRepo.listResponsesForSurvey(s.id);
    final flagged = resps
        .where((r) =>
            r.status == ResponseStatus.flagged ||
            r.status == ResponseStatus.appealed)
        .toList();
    final resolved = resps
        .where((r) => r.decision != null)
        .length;

    final counts = <FlagCode, int>{};
    for (final r in flagged) {
      for (final f in r.flags) {
        counts[f.code] = (counts[f.code] ?? 0) + 1;
      }
    }
    final parts = <String>[];
    if ((counts[FlagCode.tooFast] ?? 0) > 0) {
      parts.add('Too fast ${counts[FlagCode.tooFast]}');
    }
    if ((counts[FlagCode.duplicateDevice] ?? 0) > 0) {
      parts.add('Duplicate device ${counts[FlagCode.duplicateDevice]}');
    }
    if ((counts[FlagCode.attentionFail] ?? 0) > 0) {
      parts.add('Attention ${counts[FlagCode.attentionFail]}');
    }
    if ((counts[FlagCode.straightLining] ?? 0) > 0) {
      parts.add('Repeated ${counts[FlagCode.straightLining]}');
    }

    summaries.add(
      _FlaggedSurveySummary(
        survey: s,
        needsReviewCount: flagged.length,
        resolvedCount: resolved,
        reasonSummary: parts.isEmpty ? 'All clear' : parts.join(' · '),
      ),
    );
  }
  return summaries;
});

/// Screen 19: Flagged tab aggregating flagged responses across all researcher surveys.
class FlaggedTabScreen extends ConsumerStatefulWidget {
  const FlaggedTabScreen({super.key});

  @override
  ConsumerState<FlaggedTabScreen> createState() => _FlaggedTabScreenState();
}

class _FlaggedTabScreenState extends ConsumerState<FlaggedTabScreen> {
  String _filter = 'Needs review';

  @override
  Widget build(BuildContext context) {
    final asyncData = ref.watch(_flaggedOverviewProvider);

    return Scaffold(
      appBar: const RaayTopBar(title: 'Flagged responses', showBack: false),
      body: asyncData.when(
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
          final totalFlagged =
              all.fold<int>(0, (sum, item) => sum + item.needsReviewCount);
          final surveysWithFlags =
              all.where((item) => item.needsReviewCount > 0).length;

          final shown = all.where((item) {
            return switch (_filter) {
              'Needs review' => item.needsReviewCount > 0,
              'Resolved' => item.needsReviewCount == 0,
              _ => true,
            };
          }).toList();

          return ListView(
            padding: const EdgeInsets.all(AppSpacing.screenMargin),
            children: [
              RaayCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Flagged in all my surveys: $totalFlagged',
                      style: AppTypography.heading,
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      'in $surveysWithFlags of ${all.length} surveys',
                      style: AppTypography.label,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.xs,
                children: ['All', 'Needs review', 'Resolved']
                    .map(
                      (f) => RaayChip(
                        label: f,
                        selected: _filter == f,
                        onTap: () => setState(() => _filter = f),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: AppSpacing.md),
              if (shown.isEmpty)
                const RaayEmptyState(
                  title: 'All clear',
                  body: 'No flagged responses match this filter.',
                  icon: Icons.check_circle_outline,
                )
              else
                ...shown.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.cardGap),
                    child: RaayCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item.survey.title,
                                  style: AppTypography.heading,
                                ),
                              ),
                              if (item.needsReviewCount == 0)
                                const Icon(
                                  Icons.check_circle,
                                  color: AppColors.successText,
                                )
                              else
                                RaayTag(
                                  kind: RaayTagKind.flagged,
                                  labelOverride:
                                      '${item.needsReviewCount} flagged of ${item.survey.targetResponses}',
                                ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(item.reasonSummary, style: AppTypography.label),
                          const SizedBox(height: AppSpacing.md),
                          RaayButton(
                            label: 'Review',
                            variant: item.needsReviewCount > 0
                                ? RaayButtonVariant.primary
                                : RaayButtonVariant.secondary,
                            onPressed: () => context.push(
                              '/surveys/${item.survey.id}/responses?filter=flagged',
                            ),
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
    );
  }
}
