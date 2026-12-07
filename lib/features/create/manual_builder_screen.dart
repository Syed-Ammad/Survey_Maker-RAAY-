import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:raay/app/providers.dart';
import 'package:raay/app/router.dart';
import 'package:raay/core/constants/limits.dart';
import 'package:raay/core/constants/pricing.dart';
import 'package:raay/core/security/input_validators.dart';
import 'package:raay/core/theme/colors.dart';
import 'package:raay/core/theme/spacing.dart';
import 'package:raay/core/theme/typography.dart';
import 'package:raay/core/widgets/widgets.dart';
import 'package:raay/data/models/models.dart';
import 'package:raay/features/create/draft_state.dart';

/// Screen 17: Manual builder with reorderable questions, 5s auto-save, demographics block, and validation.
class ManualBuilderScreen extends ConsumerStatefulWidget {
  const ManualBuilderScreen({this.draftId, super.key});

  final String? draftId;

  @override
  ConsumerState<ManualBuilderScreen> createState() =>
      _ManualBuilderScreenState();
}

class _ManualBuilderScreenState extends ConsumerState<ManualBuilderScreen> {
  final TextEditingController _titleController = TextEditingController();
  Timer? _autoSaveTimer;
  bool _loadedFromId = false;

  @override
  void initState() {
    super.initState();
    final current = ref.read(surveyDraftProvider).draft;
    _titleController.text = current.title;
    if (widget.draftId != null) {
      unawaited(_loadDraftById(widget.draftId!));
    }
    _autoSaveTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      unawaited(ref.read(surveyDraftProvider.notifier).saveDraftToRepository());
    });
  }

  Future<void> _loadDraftById(String id) async {
    if (_loadedFromId) return;
    _loadedFromId = true;
    final found = await ref.read(surveyRepositoryProvider).getSurvey(id);
    if (found != null && mounted) {
      ref.read(surveyDraftProvider.notifier).loadExisting(found);
      _titleController.text = found.title;
    }
  }

  @override
  void dispose() {
    _autoSaveTimer?.cancel();
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _insertDemographics() async {
    final block =
        await ref.read(templateRepositoryProvider).getDemographicsBlock();
    if (!mounted) return;
    ref.read(surveyDraftProvider.notifier).appendQuestions(block.questions);
    RaayToast.show(
      context,
      message:
          'Demographics block added (all optional). Do not collect sensitive data without approval.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(surveyDraftProvider).draft;
    if (_titleController.text != draft.title && draft.title.isNotEmpty) {
      _titleController.value = TextEditingValue(
        text: draft.title,
        selection: TextSelection.collapsed(offset: draft.title.length),
      );
    }

    final canPublish =
        InputValidators.isValidSurveyTitle(draft.title) &&
        draft.questions.length >= AppLimits.minQuestionsToPublish;

    return Scaffold(
      appBar: RaayTopBar(
        title: 'Build survey',
        actions: [
          PopupMenuButton<String>(
            tooltip: 'More options',
            onSelected: (value) {
              if (value == 'demographics') {
                unawaited(_insertDemographics());
              } else if (value == 'template') {
                context.push(AppRoutes.createTemplates);
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'demographics',
                child: Text('Insert demographics block'),
              ),
              PopupMenuItem(
                value: 'template',
                child: Text('Start from a template'),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.screenMargin),
              children: [
                RaayTextField(
                  controller: _titleController,
                  label: 'Survey title',
                  hint: 'e.g. Campus dining feedback',
                  maxLength: AppLimits.titleMax,
                  onChanged: (v) =>
                      ref.read(surveyDraftProvider.notifier).updateMeta(title: v),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Audience',
                  style: AppTypography.label.copyWith(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                DropdownButtonFormField<AudienceGroup>(
                  initialValue: draft.audience.group,
                  items: AudienceGroup.values
                      .map((g) => DropdownMenuItem(value: g, child: Text(g.label)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      ref.read(surveyDraftProvider.notifier).updateMeta(
                        audience: SurveyAudience(
                          group: v,
                          ageMin: draft.audience.ageMin,
                          ageMax: draft.audience.ageMax,
                        ),
                      );
                    }
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'Questions (${draft.questions.length})',
                  style: AppTypography.heading,
                ),
                const SizedBox(height: AppSpacing.sm),
                if (draft.questions.isEmpty)
                  RaayEmptyState(
                    title: 'No questions yet',
                    body: 'No questions yet. Add one or start from a template.',
                    primaryLabel: '+ Add question',
                    onPrimary: () =>
                        context.push(AppRoutes.createManualQuestion),
                    secondaryLabel: 'Start from a template',
                    onSecondary: () => context.push(AppRoutes.createTemplates),
                  )
                else
                  ReorderableListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: draft.questions.length,
                    onReorder: (oldIndex, newIndex) => ref
                        .read(surveyDraftProvider.notifier)
                        .reorderQuestions(oldIndex, newIndex),
                    itemBuilder: (context, index) {
                      final q = draft.questions[index];
                      return Padding(
                        key: ValueKey(q.id),
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: RaayCard(
                          child: Row(
                            children: [
                              ReorderableDragStartListener(
                                index: index,
                                child: const Padding(
                                  padding: EdgeInsets.only(right: AppSpacing.xs),
                                  child: Icon(
                                    Icons.drag_indicator,
                                    color: AppColors.muted,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    RaayTag(
                                      kind: q.isAttentionCheck
                                          ? RaayTagKind.flagged
                                          : RaayTagKind.exchange,
                                      labelOverride: q.isAttentionCheck
                                          ? 'Attention check'
                                          : q.type.jsonKey.replaceAll('_', ' '),
                                    ),
                                    const SizedBox(height: AppSpacing.xxs),
                                    Text(q.text, style: AppTypography.body),
                                  ],
                                ),
                              ),
                              TextButton(
                                onPressed: () => context.push(
                                  '${AppRoutes.createManualQuestion}?qid=${q.id}',
                                ),
                                child: const Text('Edit'),
                              ),
                              IconButton(
                                tooltip: 'Delete question',
                                constraints: const BoxConstraints(
                                  minWidth: AppSpacing.minTapTarget,
                                  minHeight: AppSpacing.minTapTarget,
                                ),
                                onPressed: () {
                                  final removed = ref
                                      .read(surveyDraftProvider.notifier)
                                      .removeQuestion(q.id);
                                  if (removed != null) {
                                    RaayToast.show(
                                      context,
                                      message: 'Question removed',
                                      actionLabel: 'Undo',
                                      onAction: () => ref
                                          .read(surveyDraftProvider.notifier)
                                          .insertQuestionAt(
                                            removed.index,
                                            removed.removed,
                                          ),
                                    );
                                  }
                                },
                                icon: const Icon(
                                  Icons.close,
                                  color: AppColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                const SizedBox(height: AppSpacing.sm),
                RaayButton(
                  label: '+ Add question',
                  variant: RaayButtonVariant.secondary,
                  onPressed: () => context.push(AppRoutes.createManualQuestion),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.screenMargin),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: RaayButton(
                      label: 'Save draft',
                      variant: RaayButtonVariant.secondary,
                      onPressed: () async {
                        await ref
                            .read(surveyDraftProvider.notifier)
                            .saveDraftToRepository();
                        if (context.mounted) {
                          RaayToast.show(context, message: 'Draft saved');
                          context.go(AppRoutes.mySurveys);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: RaayButton(
                      label: 'Next: Publish',
                      onPressed: canPublish
                          ? () => context.push(AppRoutes.createReview)
                          : null,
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
