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
import 'package:raay/features/create/draft_state.dart';

/// Screen 16: AI generate survey draft screen.
class AiGenerateScreen extends ConsumerStatefulWidget {
  const AiGenerateScreen({super.key});

  @override
  ConsumerState<AiGenerateScreen> createState() => _AiGenerateScreenState();
}

class _AiGenerateScreenState extends ConsumerState<AiGenerateScreen> {
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _ageController =
      TextEditingController(text: '18-25');
  AudienceGroup _audience = AudienceGroup.universityStudents;
  int _responsesNeeded = 150;
  int _questionCount = 10;
  bool _generating = false;
  bool _cancelled = false;
  String? _descError;

  @override
  void dispose() {
    _descController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  Future<void> _generate() async {
    final desc = _descController.text.trim();
    if (!InputValidators.isValidAiPrompt(desc)) {
      setState(
        () => _descError =
            'Describe your study in at least ${AppLimits.aiPromptMin} characters.',
      );
      return;
    }
    setState(() {
      _descError = null;
      _generating = true;
      _cancelled = false;
    });

    try {
      final questions = await ref.read(aiRepositoryProvider).generateSurveyDraft(
        studyDescription: desc,
        audience: _audience,
        ageRange: _ageController.text.trim(),
        questionCount: _questionCount,
      );
      if (!mounted || _cancelled) return;
      ref.read(surveyDraftProvider.notifier).setAiDraft(
        description: desc,
        audience: _audience,
        targetResponses: _responsesNeeded,
        questions: questions,
      );
      await context.push(AppRoutes.createAiDraft);
    } catch (_) {
      if (mounted) {
        RaayToast.show(
          context,
          message: 'AI was unavailable. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _generating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_generating) {
      return Scaffold(
        appBar: const RaayTopBar(title: 'Generate with AI'),
        body: Padding(
          padding: const EdgeInsets.all(AppSpacing.screenMargin),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Creating your draft…', style: AppTypography.title),
              const SizedBox(height: AppSpacing.md),
              const RaaySkeletonCard(),
              const SizedBox(height: AppSpacing.cardGap),
              const RaaySkeletonCard(),
              const Spacer(),
              RaayButton(
                label: 'Cancel',
                variant: RaayButtonVariant.secondary,
                onPressed: () => setState(() {
                  _cancelled = true;
                  _generating = false;
                }),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: const RaayTopBar(title: 'Generate with AI'),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenMargin),
        children: [
          RaayTextField(
            controller: _descController,
            label: 'Describe your study',
            hint:
                'e.g. Studying how university students manage online classes and internet issues',
            helperText: '20 to 1000 characters',
            errorText: _descError,
            maxLength: AppLimits.aiPromptMax,
            maxLines: 4,
            onChanged: (_) {
              if (_descError != null) setState(() => _descError = null);
            },
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Target audience',
            style: AppTypography.label.copyWith(
              color: AppColors.ink,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          DropdownButtonFormField<AudienceGroup>(
            initialValue: _audience,
            decoration: const InputDecoration(),
            items: AudienceGroup.values
                .map(
                  (g) => DropdownMenuItem(value: g, child: Text(g.label)),
                )
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _audience = v);
            },
          ),
          const SizedBox(height: AppSpacing.md),
          RaayTextField(
            controller: _ageController,
            label: 'Age range',
            hint: '18-25',
          ),
          const SizedBox(height: AppSpacing.md),
          RaayCard(
            child: Column(
              children: [
                RaayStepper(
                  label: 'Responses needed',
                  value: _responsesNeeded,
                  min: 10,
                  max: 1000,
                  step: 10,
                  onChanged: (v) => setState(() => _responsesNeeded = v),
                ),
                const Divider(),
                const SizedBox(height: AppSpacing.xs),
                RaayStepper(
                  label: 'Number of questions',
                  value: _questionCount,
                  min: AppLimits.minAiQuestions,
                  max: AppLimits.maxAiQuestions,
                  onChanged: (v) => setState(() => _questionCount = v),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          RaayButton(
            label: 'Generate draft',
            leadingIcon: Icons.auto_awesome_outlined,
            onPressed: _generate,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'AI creates a draft. You can edit it.',
            textAlign: TextAlign.center,
            style: AppTypography.label,
          ),
        ],
      ),
    );
  }
}
