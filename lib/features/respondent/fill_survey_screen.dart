import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:raay/app/providers.dart';
import 'package:raay/core/theme/colors.dart';
import 'package:raay/core/theme/spacing.dart';
import 'package:raay/core/theme/typography.dart';
import 'package:raay/core/widgets/widgets.dart';
import 'package:raay/data/models/models.dart';
import 'package:raay/data/repositories/repositories.dart';

/// Screen 10: Fill survey one question per screen with local draft auto-resume and timestamps.
class FillSurveyScreen extends ConsumerStatefulWidget {
  const FillSurveyScreen({required this.surveyId, super.key});

  final String surveyId;

  @override
  ConsumerState<FillSurveyScreen> createState() => _FillSurveyScreenState();
}

class _FillSurveyScreenState extends ConsumerState<FillSurveyScreen> {
  SurveyModel? _survey;
  bool _loading = true;
  bool _submitting = false;
  int _index = 0;
  final Map<String, Object> _answers = {};
  final Map<String, int> _timestamps = {};
  final TextEditingController _openController = TextEditingController();
  late final DateTime _startedAt;

  @override
  void initState() {
    super.initState();
    _startedAt = DateTime.now();
    unawaited(_init());
  }

  Future<void> _init() async {
    final survey =
        await ref.read(surveyRepositoryProvider).getSurvey(widget.surveyId);
    final saved = await ref
        .read(responseRepositoryProvider)
        .loadDraftAnswers(widget.surveyId);
    if (!mounted) return;
    setState(() {
      _survey = survey;
      _answers.addAll(saved);
      _loading = false;
    });
    _syncOpenController();
  }

  @override
  void dispose() {
    _openController.dispose();
    super.dispose();
  }

  void _syncOpenController() {
    final survey = _survey;
    if (survey == null || survey.questions.isEmpty) return;
    final q = survey.questions[_index];
    if (q.type == QuestionType.openText) {
      _openController.text = (_answers[q.id] as String?) ?? '';
    }
  }

  void _setAnswer(String questionId, Object value) {
    setState(() {
      _answers[questionId] = value;
      _timestamps[questionId] = DateTime.now().millisecondsSinceEpoch;
    });
    unawaited(
      ref
          .read(responseRepositoryProvider)
          .saveDraftAnswers(widget.surveyId, _answers),
    );
  }

  bool _isAnswered(QuestionModel q) {
    if (!q.required) return true;
    final val = _answers[q.id];
    if (val == null) return false;
    if (val is String) return val.trim().isNotEmpty;
    if (val is List) return val.isNotEmpty;
    return true;
  }

  Future<void> _submit() async {
    final survey = _survey;
    if (survey == null) return;
    setState(() => _submitting = true);
    try {
      final durationMs =
          DateTime.now().difference(_startedAt).inMilliseconds.clamp(1000, 3600000);
      final items = survey.questions
          .where((q) => _answers.containsKey(q.id))
          .map(
            (q) => AnswerItem(
              questionId: q.id,
              value: _answers[q.id]!,
              answeredAtMs:
                  _timestamps[q.id] ?? DateTime.now().millisecondsSinceEpoch,
            ),
          )
          .toList();

      await ref.read(responseRepositoryProvider).submitResponse(
        surveyId: survey.id,
        answers: items,
        durationMs: durationMs,
      );
      if (!mounted) return;
      ref.read(dataVersionProvider.notifier).state++;
      context.go('/surveys/${survey.id}/done?reward=${survey.exchangeReward}');
    } on RepositoryException catch (e) {
      if (mounted) RaayToast.show(context, message: e.message);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        appBar: RaayTopBar(title: 'Loading'),
        body: Padding(
          padding: EdgeInsets.all(AppSpacing.screenMargin),
          child: RaaySkeletonCard(),
        ),
      );
    }
    final survey = _survey;
    if (survey == null || survey.questions.isEmpty) {
      return const Scaffold(
        appBar: RaayTopBar(title: 'Survey'),
        body: Padding(
          padding: EdgeInsets.all(AppSpacing.screenMargin),
          child: RaayEmptyState(
            title: 'No questions available',
            body: 'Return to the survey list to pick another study.',
          ),
        ),
      );
    }

    final q = survey.questions[_index];
    final isLast = _index == survey.questions.length - 1;
    final canProceed = _isAnswered(q);

    return Scaffold(
      appBar: RaayTopBar(
        title: 'Question ${_index + 1} of ${survey.questions.length}',
        actions: [
          TextButton(
            onPressed: () async {
              await ref
                  .read(responseRepositoryProvider)
                  .saveDraftAnswers(widget.surveyId, _answers);
              if (context.mounted) {
                RaayToast.show(context, message: 'Progress saved.');
                context.pop();
              }
            },
            child: const Text('Save & exit'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenMargin,
              vertical: AppSpacing.xs,
            ),
            child: RaayProgressBar(
              progress: (_index + 1) / survey.questions.length,
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.screenMargin),
              children: [
                Text(q.text, style: AppTypography.title),
                const SizedBox(height: AppSpacing.xs),
                if (!q.required)
                  Text('Optional', style: AppTypography.label),
                const SizedBox(height: AppSpacing.md),
                _buildQuestionInput(q),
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
                      label: 'Back',
                      variant: RaayButtonVariant.secondary,
                      onPressed: _index > 0
                          ? () {
                              setState(() => _index--);
                              _syncOpenController();
                            }
                          : () => context.pop(),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: RaayButton(
                      label: isLast ? 'Submit' : 'Next',
                      isLoading: _submitting,
                      onPressed: canProceed
                          ? () {
                              if (isLast) {
                                unawaited(_submit());
                              } else {
                                setState(() => _index++);
                                _syncOpenController();
                              }
                            }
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

  Widget _buildQuestionInput(QuestionModel q) {
    final current = _answers[q.id];
    switch (q.type) {
      case QuestionType.singleChoice:
      case QuestionType.yesNo:
        final options = q.options.isNotEmpty ? q.options : const ['Yes', 'No'];
        return Column(
          children: options
              .map(
                (opt) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: RaayRadioCard<String>(
                    value: opt,
                    groupValue: (current as String?) ?? '',
                    title: opt,
                    onSelected: (v) => _setAnswer(q.id, v),
                  ),
                ),
              )
              .toList(),
        );

      case QuestionType.dropdown:
        final options = q.options;
        return DropdownButtonFormField<String>(
          initialValue: options.contains(current) ? current as String : null,
          hint: const Text('Select an option'),
          items: options
              .map((o) => DropdownMenuItem(value: o, child: Text(o)))
              .toList(),
          onChanged: (v) {
            if (v != null) _setAnswer(q.id, v);
          },
        );

      case QuestionType.likert:
      case QuestionType.rating:
        final selected = current?.toString();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(5, (i) {
                final val = '${i + 1}';
                return RaayChip(
                  label: val,
                  selected: selected == val,
                  onTap: () => _setAnswer(q.id, val),
                );
              }),
            ),
            const SizedBox(height: AppSpacing.xs),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(child: Text(q.scaleMinLabel, style: AppTypography.label)),
                Flexible(
                  child: Text(
                    q.scaleMaxLabel,
                    textAlign: TextAlign.end,
                    style: AppTypography.label,
                  ),
                ),
              ],
            ),
          ],
        );

      case QuestionType.multiChoice:
        final selectedList = current is List
            ? current.map((e) => e.toString()).toSet()
            : <String>{};
        return Column(
          children: q.options.map((opt) {
            final checked = selectedList.contains(opt);
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: RaayCard(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                child: CheckboxListTile(
                  value: checked,
                  title: Text(opt, style: AppTypography.body),
                  controlAffinity: ListTileControlAffinity.leading,
                  onChanged: (v) {
                    final next = Set<String>.from(selectedList);
                    if (v == true) {
                      next.add(opt);
                    } else {
                      next.remove(opt);
                    }
                    _setAnswer(q.id, next.toList());
                  },
                ),
              ),
            );
          }).toList(),
        );

      case QuestionType.openText:
        return RaayTextField(
          controller: _openController,
          hint: 'Write your answer here...',
          maxLines: 4,
          maxLength: q.maxLength,
          onChanged: (v) => _setAnswer(q.id, v),
        );
    }
  }
}
