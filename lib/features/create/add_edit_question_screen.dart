import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:raay/core/constants/limits.dart';
import 'package:raay/core/security/input_validators.dart';
import 'package:raay/core/theme/colors.dart';
import 'package:raay/core/theme/spacing.dart';
import 'package:raay/core/theme/typography.dart';
import 'package:raay/core/widgets/widgets.dart';
import 'package:raay/data/models/models.dart';
import 'package:raay/features/create/draft_state.dart';

/// Screen 18: Add or edit a single survey question.
class AddEditQuestionScreen extends ConsumerStatefulWidget {
  const AddEditQuestionScreen({this.questionId, super.key});

  final String? questionId;

  @override
  ConsumerState<AddEditQuestionScreen> createState() =>
      _AddEditQuestionScreenState();
}

class _AddEditQuestionScreenState extends ConsumerState<AddEditQuestionScreen> {
  final TextEditingController _textController = TextEditingController();
  final TextEditingController _minLabelController =
      TextEditingController(text: 'Strongly disagree');
  final TextEditingController _maxLabelController =
      TextEditingController(text: 'Strongly agree');
  final List<TextEditingController> _optionControllers = [];

  QuestionType _type = QuestionType.singleChoice;
  bool _required = true;
  bool _isAttentionCheck = false;
  String? _correctAnswer;
  int _maxLength = AppLimits.openAnswerMax;
  String? _error;

  bool get _isEditing => widget.questionId != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.questionId != null
        ? ref
            .read(surveyDraftProvider)
            .draft
            .questions
            .cast<QuestionModel?>()
            .firstWhere((q) => q?.id == widget.questionId, orElse: () => null)
        : null;

    if (existing != null) {
      _type = existing.type;
      _textController.text = existing.text;
      _required = existing.required;
      _isAttentionCheck = existing.isAttentionCheck;
      _correctAnswer = existing.correctAnswer;
      _maxLength = existing.maxLength;
      _minLabelController.text = existing.scaleMinLabel;
      _maxLabelController.text = existing.scaleMaxLabel;
      for (final opt in existing.options) {
        _optionControllers.add(TextEditingController(text: opt));
      }
    }
    if (_optionControllers.length < 2) {
      _optionControllers
        ..clear()
        ..add(TextEditingController(text: 'Option 1'))
        ..add(TextEditingController(text: 'Option 2'));
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    _minLabelController.dispose();
    _maxLabelController.dispose();
    for (final c in _optionControllers) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _usesOptions =>
      _type == QuestionType.dropdown ||
      _type == QuestionType.singleChoice ||
      _type == QuestionType.multiChoice;

  void _save() {
    final text = _textController.text.trim();
    if (!InputValidators.isValidQuestionText(text)) {
      setState(() => _error = 'Question text must be 3 to 200 characters.');
      return;
    }
    List<String> options = const [];
    if (_usesOptions) {
      options = _optionControllers
          .map((c) => c.text.trim())
          .where((s) => s.isNotEmpty)
          .toList();
      if (options.length < AppLimits.minOptions) {
        setState(() => _error = 'Add at least 2 non-empty options.');
        return;
      }
    } else if (_type == QuestionType.yesNo) {
      options = const ['Yes', 'No'];
    }

    String? correct = _correctAnswer;
    if (_isAttentionCheck && (correct == null || correct.isEmpty)) {
      correct = options.isNotEmpty ? options.first : '3';
    }

    final model = QuestionModel(
      id: widget.questionId ?? 'q_${DateTime.now().millisecondsSinceEpoch}',
      type: _type,
      text: text,
      options: options,
      scaleMinLabel: _minLabelController.text.trim().isEmpty
          ? 'Strongly disagree'
          : _minLabelController.text.trim(),
      scaleMaxLabel: _maxLabelController.text.trim().isEmpty
          ? 'Strongly agree'
          : _maxLabelController.text.trim(),
      required: _required,
      isAttentionCheck: _isAttentionCheck,
      correctAnswer: _isAttentionCheck ? correct : null,
      maxLength: _maxLength,
    );

    ref.read(surveyDraftProvider.notifier).upsertQuestion(model);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    const primaryTypes = [
      (type: QuestionType.dropdown, label: 'Dropdown'),
      (type: QuestionType.likert, label: 'Likert scale'),
      (type: QuestionType.singleChoice, label: 'Multiple choice'),
      (type: QuestionType.openText, label: 'Open-ended'),
    ];
    const extraTypes = [
      (type: QuestionType.rating, label: 'Rating stars'),
      (type: QuestionType.yesNo, label: 'Yes/No'),
      (type: QuestionType.multiChoice, label: 'Checkbox'),
    ];

    final currentOptions = _usesOptions
        ? _optionControllers
            .map((c) => c.text.trim())
            .where((s) => s.isNotEmpty)
            .toList()
        : _type == QuestionType.yesNo
            ? const ['Yes', 'No']
            : const ['1', '2', '3', '4', '5'];

    return Scaffold(
      appBar: RaayTopBar(title: _isEditing ? 'Edit question' : 'Add question'),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenMargin),
        children: [
          Text('Question type', style: AppTypography.heading),
          const SizedBox(height: AppSpacing.xs),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AppSpacing.xs,
            crossAxisSpacing: AppSpacing.xs,
            childAspectRatio: 3.0,
            children: primaryTypes
                .map(
                  (t) => RaayChip(
                    label: t.label,
                    selected: _type == t.type,
                    onTap: () => setState(() => _type = t.type),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: extraTypes
                .map(
                  (t) => RaayChip(
                    label: t.label,
                    selected: _type == t.type,
                    onTap: () => setState(() => _type = t.type),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: AppSpacing.md),
          RaayTextField(
            controller: _textController,
            label: 'Question text',
            hint: 'Write a clear question...',
            maxLength: AppLimits.questionTextMax,
            maxLines: 2,
            errorText: _error,
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
          ),
          const SizedBox(height: AppSpacing.md),
          if (_usesOptions) ...[
            Text('Options', style: AppTypography.heading),
            const SizedBox(height: AppSpacing.xs),
            ...List.generate(_optionControllers.length, (i) {
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: Row(
                  children: [
                    Expanded(
                      child: RaayTextField(
                        controller: _optionControllers[i],
                        hint: 'Option ${i + 1}',
                        maxLength: AppLimits.optionTextMax,
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    if (_optionControllers.length > AppLimits.minOptions)
                      IconButton(
                        tooltip: 'Remove option',
                        onPressed: () {
                          setState(() {
                            _optionControllers.removeAt(i).dispose();
                          });
                        },
                        icon: const Icon(Icons.close, color: AppColors.muted),
                      ),
                  ],
                ),
              );
            }),
            if (_optionControllers.length < AppLimits.maxOptions)
              Align(
                alignment: Alignment.centerLeft,
                child: RaayButton(
                  label: '+ Add option',
                  variant: RaayButtonVariant.textLink,
                  expand: false,
                  onPressed: () => setState(
                    () => _optionControllers.add(
                      TextEditingController(
                        text: 'Option ${_optionControllers.length + 1}',
                      ),
                    ),
                  ),
                ),
              ),
          ] else if (_type == QuestionType.likert ||
              _type == QuestionType.rating) ...[
            RaayTextField(
              controller: _minLabelController,
              label: 'Scale 1 label',
            ),
            const SizedBox(height: AppSpacing.sm),
            RaayTextField(
              controller: _maxLabelController,
              label: 'Scale 5 label',
            ),
          ] else if (_type == QuestionType.openText) ...[
            RaayStepper(
              label: 'Max answer length',
              value: _maxLength,
              min: 50,
              max: 500,
              step: 50,
              onChanged: (v) => setState(() => _maxLength = v),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          RaayCard(
            child: Column(
              children: [
                RaayToggle(
                  label: 'Required',
                  value: _required,
                  onChanged: (v) => setState(() => _required = v),
                ),
                const Divider(),
                RaayToggle(
                  label: 'Attention check',
                  subtitle: 'Flags respondents who pick the wrong answer',
                  value: _isAttentionCheck,
                  onChanged: (v) => setState(() {
                    _isAttentionCheck = v;
                    if (v && currentOptions.isNotEmpty) {
                      _correctAnswer ??= currentOptions.first;
                    }
                  }),
                ),
                if (_isAttentionCheck && currentOptions.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  DropdownButtonFormField<String>(
                    initialValue: currentOptions.contains(_correctAnswer)
                        ? _correctAnswer
                        : currentOptions.first,
                    decoration: const InputDecoration(
                      labelText: 'Correct answer',
                    ),
                    items: currentOptions
                        .map((o) => DropdownMenuItem(value: o, child: Text(o)))
                        .toList(),
                    onChanged: (v) => setState(() => _correctAnswer = v),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          RaayButton(label: 'Save question', onPressed: _save),
        ],
      ),
    );
  }
}
