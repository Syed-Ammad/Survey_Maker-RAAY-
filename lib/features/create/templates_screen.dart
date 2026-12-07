import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:raay/app/providers.dart';
import 'package:raay/app/router.dart';
import 'package:raay/core/theme/spacing.dart';
import 'package:raay/core/theme/typography.dart';
import 'package:raay/core/widgets/widgets.dart';
import 'package:raay/data/models/models.dart';
import 'package:raay/features/create/draft_state.dart';

final _templatesProvider = FutureProvider<List<SurveyTemplate>>((ref) {
  return ref.read(templateRepositoryProvider).listTemplates();
});

/// Screen 22: Templates gallery with search, category chips, preview sheet, and Use template.
class TemplatesScreen extends ConsumerStatefulWidget {
  const TemplatesScreen({super.key});

  @override
  ConsumerState<TemplatesScreen> createState() => _TemplatesScreenState();
}

class _TemplatesScreenState extends ConsumerState<TemplatesScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _category = 'All';

  static const _categories = ['All', 'Education', 'Business', 'Events', 'Research'];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _useTemplate(SurveyTemplate tpl) {
    ref.read(surveyDraftProvider.notifier).loadTemplate(tpl);
    RaayToast.show(context, message: 'Template loaded. Edit anything.');
    context.pushReplacement(AppRoutes.createManual);
  }

  void _previewTemplate(SurveyTemplate tpl) {
    showRaayBottomSheet<void>(
      context: context,
      title: tpl.name,
      builder: (ctx) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${tpl.questions.length} questions · about ${tpl.minutes} min',
            style: AppTypography.label,
          ),
          const SizedBox(height: AppSpacing.md),
          ...tpl.questions.asMap().entries.map(
            (e) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Text(
                '${e.key + 1}. ${e.value.text}',
                style: AppTypography.body,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          RaayButton(
            label: 'Use template',
            onPressed: () {
              Navigator.of(ctx).pop();
              _useTemplate(tpl);
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final asyncTemplates = ref.watch(_templatesProvider);

    return Scaffold(
      appBar: const RaayTopBar(title: 'Templates'),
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
              hint: 'Search templates',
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
              itemCount: _categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.xs),
              itemBuilder: (context, i) {
                final cat = _categories[i];
                return Center(
                  child: RaayChip(
                    label: cat,
                    selected: _category == cat,
                    onTap: () => setState(() => _category = cat),
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: asyncTemplates.when(
              loading: () => ListView(
                padding: const EdgeInsets.all(AppSpacing.screenMargin),
                children: const [RaaySkeletonCard(), SizedBox(height: 16), RaaySkeletonCard()],
              ),
              error: (_, _) => Padding(
                padding: const EdgeInsets.all(AppSpacing.screenMargin),
                child: RaayErrorState(
                  onRetry: () => ref.invalidate(_templatesProvider),
                ),
              ),
              data: (templates) {
                final q = _searchController.text.trim().toLowerCase();
                final filtered = templates.where((t) {
                  final matchCat =
                      _category == 'All' || t.category == _category;
                  final matchQuery =
                      q.isEmpty || t.name.toLowerCase().contains(q);
                  return matchCat && matchQuery;
                }).toList();

                if (filtered.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(AppSpacing.screenMargin),
                      child: RaayEmptyState(
                        title: 'No templates match',
                        body: 'Try another search term or category.',
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.screenMargin),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.cardGap),
                  itemBuilder: (context, i) {
                    final tpl = filtered[i];
                    return RaayCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  tpl.name,
                                  style: AppTypography.heading,
                                ),
                              ),
                              RaayTag(
                                kind: RaayTagKind.exchange,
                                labelOverride: tpl.category,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            '${tpl.questions.length} questions · about ${tpl.minutes} min',
                            style: AppTypography.label,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Row(
                            children: [
                              Expanded(
                                child: RaayButton(
                                  label: 'Preview',
                                  variant: RaayButtonVariant.secondary,
                                  onPressed: () => _previewTemplate(tpl),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: RaayButton(
                                  label: 'Use template',
                                  onPressed: () => _useTemplate(tpl),
                                ),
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
        ],
      ),
    );
  }
}
