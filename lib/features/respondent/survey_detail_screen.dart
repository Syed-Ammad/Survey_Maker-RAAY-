import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:raay/app/providers.dart';
import 'package:raay/core/theme/colors.dart';
import 'package:raay/core/theme/spacing.dart';
import 'package:raay/core/theme/typography.dart';
import 'package:raay/core/widgets/demo_gate_sheet.dart';
import 'package:raay/core/widgets/widgets.dart';
import 'package:raay/data/models/models.dart';

final _surveyDetailProvider = FutureProvider.family<SurveyModel?, String>(
  (ref, id) => ref.read(surveyRepositoryProvider).getSurvey(id),
);

/// Screen 09: Survey detail with eligibility row, quality notice, and plain-language consent sheet.
class SurveyDetailScreen extends ConsumerWidget {
  const SurveyDetailScreen({required this.surveyId, super.key});

  final String surveyId;

  Future<void> _openConsentAndStart(
    BuildContext context,
    WidgetRef ref,
    SurveyModel survey,
  ) async {
    final user = ref.read(authRepositoryProvider).currentUser;
    if (user == null || user.isDemo) {
      await showDemoSignUpSheet(context, actionName: 'answer this survey');
      return;
    }

    var agreed = false;
    final proceed = await showRaayBottomSheet<bool>(
      context: context,
      title: 'Before you start',
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'What is collected: your answers, time per question, and a hashed device check (never your raw identity).',
              style: AppTypography.body,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              survey.anonymous
                  ? 'This survey is anonymous: your answers are not linked to your profile for the researcher.'
                  : 'The researcher sees only an anonymous respondent code and your reputation tier.',
              style: AppTypography.label,
            ),
            const SizedBox(height: AppSpacing.md),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: agreed,
              onChanged: (v) => setState(() => agreed = v ?? false),
              title: Text(
                'I understand and consent to participate in this survey.',
                style: AppTypography.body,
              ),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            const SizedBox(height: AppSpacing.md),
            RaayButton(
              label: 'Continue to survey',
              onPressed: agreed ? () => Navigator.of(ctx).pop(true) : null,
            ),
          ],
        ),
      ),
    );

    if (proceed == true && context.mounted) {
      await context.push('/surveys/${survey.id}/answer');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncSurvey = ref.watch(_surveyDetailProvider(surveyId));
    final user = ref.watch(authRepositoryProvider).currentUser;

    return Scaffold(
      appBar: const RaayTopBar(title: 'Survey details'),
      body: asyncSurvey.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(AppSpacing.screenMargin),
          child: RaaySkeletonCard(),
        ),
        error: (_, _) => Padding(
          padding: const EdgeInsets.all(AppSpacing.screenMargin),
          child: RaayErrorState(
            onRetry: () => ref.invalidate(_surveyDetailProvider(surveyId)),
          ),
        ),
        data: (survey) {
          if (survey == null) {
            return const Padding(
              padding: EdgeInsets.all(AppSpacing.screenMargin),
              child: RaayEmptyState(
                title: 'Survey not found',
                body: 'This survey may have been removed or closed.',
              ),
            );
          }

          final ageOk = user == null ||
              (user.age >= survey.audience.ageMin &&
                  user.age <= survey.audience.ageMax);
          final isOwner = user?.uid == survey.ownerId;
          final eligible = ageOk && !isOwner && survey.status == SurveyStatus.live;

          return ListView(
            padding: const EdgeInsets.all(AppSpacing.screenMargin),
            children: [
              Text(survey.title, style: AppTypography.title),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: AppColors.infoTint,
                    child: Text(
                      survey.ownerShortName.isNotEmpty
                          ? survey.ownerShortName[0]
                          : 'R',
                      style: AppTypography.heading.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          survey.ownerShortName,
                          style: AppTypography.body.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '★ ${survey.ownerReputation.toStringAsFixed(1)} · ${survey.ownerStudiesCount} studies',
                          style: AppTypography.label,
                        ),
                      ],
                    ),
                  ),
                  RaayTag(
                    kind: survey.mode == CollectionMode.paid
                        ? RaayTagKind.paid
                        : RaayTagKind.exchange,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: _InfoBox('Time', '${survey.estimatedMinutes} min'),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: _InfoBox(
                      'Reward',
                      survey.mode == CollectionMode.paid
                          ? 'PKR ${survey.paidRewardPkr}'
                          : '${survey.exchangeReward} credits',
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: _InfoBox('Questions', '${survey.questions.length}'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              RaayCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('About this survey', style: AppTypography.heading),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      survey.description.isEmpty
                          ? 'Share your genuine perspective in a few minutes.'
                          : survey.description,
                      style: AppTypography.body,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: eligible ? AppColors.successTint : AppColors.errorTint,
                  borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
                ),
                child: Row(
                  children: [
                    Icon(
                      eligible ? Icons.check_circle_outline : Icons.block,
                      color:
                          eligible ? AppColors.successText : AppColors.errorText,
                      size: 18,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        eligible
                            ? 'You are eligible: ${survey.audience.displayLabel}'
                            : isOwner
                                ? 'Not eligible: you own this survey.'
                                : 'Not eligible: audience is ${survey.audience.displayLabel}.',
                        style: AppTypography.tag.copyWith(
                          color: eligible
                              ? AppColors.successText
                              : AppColors.errorText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  'Quality check: Your answers and device are checked so only genuine responses are counted.',
                  style: AppTypography.label,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              RaayButton(
                label: 'Start survey',
                onPressed: eligible
                    ? () => _openConsentAndStart(context, ref, survey)
                    : null,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _InfoBox extends StatelessWidget {
  const _InfoBox(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return RaayCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        children: [
          Text(value, style: AppTypography.heading, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          Text(label, style: AppTypography.tag.copyWith(color: AppColors.muted)),
        ],
      ),
    );
  }
}
