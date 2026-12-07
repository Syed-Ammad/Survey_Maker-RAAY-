import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:raay/app/providers.dart';
import 'package:raay/app/router.dart';
import 'package:raay/core/theme/colors.dart';
import 'package:raay/core/theme/spacing.dart';
import 'package:raay/core/theme/typography.dart';
import 'package:raay/core/widgets/widgets.dart';
import 'package:raay/data/models/models.dart';
import 'package:raay/features/create/draft_state.dart';

/// Screen 06: AI draft review with Edit, Remove+Undo, Re-prompt (1-step history), Reject, Accept.
class AiDraftReviewScreen extends ConsumerStatefulWidget {
  const AiDraftReviewScreen({super.key});

  @override
  ConsumerState<AiDraftReviewScreen> createState() =>
      _AiDraftReviewScreenState();
}

class _AiDraftReviewScreenState extends ConsumerState<AiDraftReviewScreen> {
  final TextEditingController _repromptController = TextEditingController();
  bool _reprompting = false;

  @override
  void dispose() {
    _repromptController.dispose();
    super.dispose();
  }

  Future<void> _reprompt() async {
    final instruction = _repromptController.text.trim();
    if (instruction.isEmpty) return;
    setState(() => _reprompting = true);
    try {
      final draftState = ref.read(surveyDraftProvider);
      final next = await ref.read(aiRepositoryProvider).generateSurveyDraft(
        studyDescription: draftState.aiStudyDescription.isNotEmpty
            ? draftState.aiStudyDescription
            : draftState.draft.title,
        audience: draftState.draft.audience.group,
        ageRange:
            '${draftState.draft.audience.ageMin}-${draftState.draft.audience.ageMax}',
        questionCount: draftState.draft.questions.length.clamp(5, 20),
        rePromptInstruction: instruction,
      );
      if (!mounted) return;
      ref.read(surveyDraftProvider.notifier).replaceAiQuestions(next);
      _repromptController.clear();
      RaayToast.show(context, message: 'Draft updated.');
    } finally {
      if (mounted) setState(() => _reprompting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final draftState = ref.watch(surveyDraftProvider);
    final draft = draftState.draft;
    final hasAttentionCheck = draft.questions.any((q) => q.isAttentionCheck);

    return Scaffold(
      appBar: const RaayTopBar(title: 'AI draft'),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenMargin),
        children: [
          Text(
            '${draft.questions.length} questions · about ${draft.estimatedMinutes} min',
            style: AppTypography.label,
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: AppColors.flagTint,
              borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.auto_awesome_outlined,
                  size: 18,
                  color: AppColors.flagText,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    'AI-generated. Please check every question before publishing.',
                    style: AppTypography.tag.copyWith(color: AppColors.flagText),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          ...draft.questions.map(
            (q) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: RaayCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        RaayTag(
                          kind: q.isAttentionCheck
                              ? RaayTagKind.flagged
                              : RaayTagKind.exchange,
                          labelOverride: q.isAttentionCheck
                              ? 'Attention check'
                              : _questionTypeLabel(q.type),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: () => context.push(
                            '${AppRoutes.createManualQuestion}?qid=${q.id}',
                          ),
                          child: const Text('Edit'),
                        ),
                        IconButton(
                          tooltip: 'Remove question',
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
                          icon: const Icon(Icons.close, color: AppColors.muted),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(q.text, style: AppTypography.body),
                  ],
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: RaayButton(
              label: '+ Add question',
              variant: RaayButtonVariant.textLink,
              expand: false,
              onPressed: () => context.push(AppRoutes.createManualQuestion),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          RaayCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                RaayTextField(
                  controller: _repromptController,
                  label: 'Ask AI to change',
                  hint: 'e.g. Make it shorter',
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: RaayButton(
                        label: 'Re-prompt',
                        variant: RaayButtonVariant.secondary,
                        isLoading: _reprompting,
                        onPressed: _reprompt,
                      ),
                    ),
                    if (draftState.previousAiQuestions != null) ...[
                      const SizedBox(width: AppSpacing.xs),
                      RaayButton(
                        label: 'Undo',
                        variant: RaayButtonVariant.textLink,
                        expand: false,
                        onPressed: () => ref
                            .read(surveyDraftProvider.notifier)
                            .undoAiReprompt(),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: RaayButton(
                  label: 'Reject',
                  variant: RaayButtonVariant.secondary,
                  onPressed: () {
                    ref.read(surveyDraftProvider.notifier).startNew();
                    context.go(AppRoutes.home);
                    context.push(AppRoutes.create);
                  },
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: RaayButton(
                  label: 'Accept',
                  onPressed: draft.questions.length >= 3 && hasAttentionCheck
                      ? () => context.push(AppRoutes.createReview)
                      : null,
                ),
              ),
            ],
          ),
          if (!hasAttentionCheck) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Include at least one attention-check question before accepting.',
              style: AppTypography.tag.copyWith(color: AppColors.flagText),
            ),
          ],
        ],
      ),
    );
  }

  String _questionTypeLabel(QuestionType type) => switch (type) {
    QuestionType.dropdown => 'Dropdown',
    QuestionType.likert => 'Rating 1-5',
    QuestionType.singleChoice => 'Choice',
    QuestionType.multiChoice => 'Checkbox',
    QuestionType.openText => 'Open text',
    QuestionType.rating => 'Rating 1-5',
    QuestionType.yesNo => 'Yes/No',
  };
}
