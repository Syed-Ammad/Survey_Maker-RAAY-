import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:raay/app/providers.dart';
import 'package:raay/core/theme/colors.dart';
import 'package:raay/core/theme/spacing.dart';
import 'package:raay/core/theme/typography.dart';
import 'package:raay/core/widgets/widgets.dart';
import 'package:raay/data/models/models.dart';

final _communitySurveysProvider = FutureProvider<List<SurveyModel>>((ref) async {
  ref.watch(dataVersionProvider);
  final uid = ref.watch(authRepositoryProvider).currentUser?.uid ?? '';
  return ref
      .read(surveyRepositoryProvider)
      .listCommunitySurveys(currentUid: uid);
});

/// Screen 08: Community survey list with search, filter chips, and pull-to-refresh.
class SurveyListScreen extends ConsumerStatefulWidget {
  const SurveyListScreen({super.key});

  @override
  ConsumerState<SurveyListScreen> createState() => _SurveyListScreenState();
}

class _SurveyListScreenState extends ConsumerState<SurveyListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _filter = 'All';

  static const _filters = ['All', 'Paid', 'Exchange', 'Short', 'Saved'];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final asyncSurveys = ref.watch(_communitySurveysProvider);
    final user = ref.watch(currentUserProvider).valueOrNull ??
        ref.watch(authRepositoryProvider).currentUser;
    final bookmarks = user?.bookmarkedSurveyIds ?? const <String>[];

    return Scaffold(
      appBar: const RaayTopBar(title: 'Surveys for you', showBack: false),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenMargin,
              AppSpacing.xs,
              AppSpacing.screenMargin,
              0,
            ),
            child: RaayTextField(
              controller: _searchController,
              hint: 'Search surveys',
              prefix: const Icon(Icons.search),
              onChanged: (_) => setState(() {}),
            ),
          ),
          SizedBox(
            height: 60,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenMargin,
              ),
              itemCount: _filters.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.xs),
              itemBuilder: (context, i) {
                final f = _filters[i];
                return Center(
                  child: RaayChip(
                    label: f,
                    selected: _filter == f,
                    onTap: () => setState(() => _filter = f),
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                ref.read(dataVersionProvider.notifier).state++;
              },
              child: asyncSurveys.when(
                loading: () => ListView(
                  padding: const EdgeInsets.all(AppSpacing.screenMargin),
                  children: const [
                    RaaySkeletonCard(),
                    SizedBox(height: 16),
                    RaaySkeletonCard(),
                  ],
                ),
                error: (_, _) => Padding(
                  padding: const EdgeInsets.all(AppSpacing.screenMargin),
                  child: RaayErrorState(
                    onRetry: () =>
                        ref.read(dataVersionProvider.notifier).state++,
                  ),
                ),
                data: (surveys) {
                  final query = _searchController.text.trim().toLowerCase();
                  final filtered = surveys.where((s) {
                    if (query.isNotEmpty &&
                        !s.title.toLowerCase().contains(query)) {
                      return false;
                    }
                    return switch (_filter) {
                      'Paid' => s.mode == CollectionMode.paid,
                      'Exchange' => s.mode == CollectionMode.exchange,
                      'Short' => s.estimatedMinutes < 5,
                      'Saved' => bookmarks.contains(s.id),
                      _ => true,
                    };
                  }).toList();

                  if (filtered.isEmpty) {
                    return ListView(
                      padding: const EdgeInsets.all(AppSpacing.screenMargin),
                      children: [
                        RaayEmptyState(
                          title: 'No surveys match your filters.',
                          body: 'Try switching filters or pull down to refresh.',
                          primaryLabel: 'Reset filters',
                          onPrimary: () => setState(() {
                            _filter = 'All';
                            _searchController.clear();
                          }),
                        ),
                      ],
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.screenMargin),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.cardGap),
                    itemBuilder: (context, i) {
                      final s = filtered[i];
                      final isSaved = bookmarks.contains(s.id);
                      return RaayCard(
                        onTap: () => context.push('/surveys/${s.id}'),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    s.title,
                                    style: AppTypography.heading,
                                  ),
                                ),
                                IconButton(
                                  tooltip: isSaved ? 'Remove bookmark' : 'Save survey',
                                  onPressed: () async {
                                    await ref
                                        .read(authRepositoryProvider)
                                        .toggleBookmark(s.id);
                                    ref.read(dataVersionProvider.notifier).state++;
                                  },
                                  icon: Icon(
                                    isSaved
                                        ? Icons.bookmark
                                        : Icons.bookmark_border,
                                    color: isSaved
                                        ? AppColors.primary
                                        : AppColors.muted,
                                  ),
                                ),
                                RaayTag(
                                  kind: s.mode == CollectionMode.paid
                                      ? RaayTagKind.paid
                                      : RaayTagKind.exchange,
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xxs),
                            Text(
                              '${s.ownerShortName} · ★ ${s.ownerReputation.toStringAsFixed(1)}',
                              style: AppTypography.label,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    s.mode == CollectionMode.paid
                                        ? '${s.estimatedMinutes} min · PKR ${s.paidRewardPkr}'
                                        : '${s.estimatedMinutes} min · ${s.exchangeReward} credits',
                                    style: AppTypography.body.copyWith(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                RaayButton(
                                  label: 'View',
                                  variant: RaayButtonVariant.secondary,
                                  expand: false,
                                  onPressed: () =>
                                      context.push('/surveys/${s.id}'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
