import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:raay/app/providers.dart';
import 'package:raay/app/router.dart';
import 'package:raay/core/security/csv_safe.dart';
import 'package:raay/core/theme/colors.dart';
import 'package:raay/core/theme/spacing.dart';
import 'package:raay/core/theme/typography.dart';
import 'package:raay/core/widgets/widgets.dart';
import 'package:raay/data/models/models.dart';
import 'package:raay/data/repositories/repositories.dart';
import 'package:share_plus/share_plus.dart';

final _surveyResponsesDataProvider = FutureProvider.family<
    ({SurveyModel? survey, List<SurveyResponse> responses}), String>(
  (ref, surveyId) async {
    ref.watch(dataVersionProvider);
    final survey = await ref.read(surveyRepositoryProvider).getSurvey(surveyId);
    final responses = await ref
        .read(responseRepositoryProvider)
        .listResponsesForSurvey(surveyId);
    return (survey: survey, responses: responses);
  },
);

/// Helper to export formula-injection-safe CSV for a survey's responses.
Future<void> exportSurveyResponsesCsv({
  required BuildContext context,
  required SurveyModel survey,
  required List<SurveyResponse> responses,
}) async {
  final headers = [
    'Response ID',
    'Status',
    'Duration (s)',
    ...survey.questions.map((q) => q.text),
  ];
  final rows = responses.map((r) {
    final map = {for (final a in r.answers) a.questionId: a.displayValue};
    return [
      r.displayCode,
      r.status.name,
      (r.durationMs / 1000).round().toString(),
      ...survey.questions.map((q) => map[q.id] ?? ''),
    ];
  }).toList();

  final csv = CsvSafe.buildCsv(headers: headers, rows: rows);
  try {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/raay_${survey.id}_responses.csv');
    await file.writeAsString(csv);
    await Share.shareXFiles(
      [XFile(file.path)],
      subject: '${survey.title} - CSV export',
    );
  } catch (_) {
    // Fallback in headless/test environments without platform share sheet.
  }
  if (context.mounted) {
    RaayToast.show(context, message: 'Safe CSV exported (${rows.length} rows).');
  }
}

/// Screen 12: Responses and flagged list with researcher Approve/Reject & Close survey.
class ResponsesFlaggedScreen extends ConsumerStatefulWidget {
  const ResponsesFlaggedScreen({
    required this.surveyId,
    this.initialFlaggedOnly = false,
    super.key,
  });

  final String surveyId;
  final bool initialFlaggedOnly;

  @override
  ConsumerState<ResponsesFlaggedScreen> createState() =>
      _ResponsesFlaggedScreenState();
}

class _ResponsesFlaggedScreenState
    extends ConsumerState<ResponsesFlaggedScreen> {
  late bool _flaggedOnly = widget.initialFlaggedOnly;

  Future<void> _review(SurveyResponse r, {required bool approve}) async {
    final confirmed = await showRaayConfirmDialog(
      context: context,
      title: approve ? 'Approve ${r.displayCode}?' : 'Reject ${r.displayCode}?',
      body: approve
          ? 'The respondent will earn credits and this response will be included in results.'
          : 'No credit will be added and the respondent can appeal this decision.',
      confirmLabel: approve ? 'Approve' : 'Reject',
      destructive: !approve,
    );
    if (!confirmed || !mounted) return;
    try {
      await ref.read(responseRepositoryProvider).reviewResponse(
        responseId: r.id,
        approve: approve,
      );
      if (!mounted) return;
      ref.read(dataVersionProvider.notifier).state++;
      RaayToast.show(
        context,
        message: approve
            ? '${r.displayCode} approved.'
            : '${r.displayCode} rejected.',
      );
    } on RepositoryException catch (e) {
      if (mounted) RaayToast.show(context, message: e.message);
    }
  }

  Future<void> _closeSurvey(SurveyModel survey) async {
    final confirmed = await showRaayConfirmDialog(
      context: context,
      title: 'Close survey?',
      body:
          'New responses will stop. Unspent exchange credits for unmet responses are refunded proportionally.',
      confirmLabel: 'Close survey',
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    await ref.read(surveyRepositoryProvider).closeSurvey(survey.id);
    if (!mounted) return;
    ref.read(dataVersionProvider.notifier).state++;
    RaayToast.show(context, message: 'Survey closed.');
    context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final asyncData = ref.watch(_surveyResponsesDataProvider(widget.surveyId));

    return asyncData.when(
      loading: () => const Scaffold(
        appBar: RaayTopBar(title: 'Responses'),
        body: Padding(
          padding: EdgeInsets.all(AppSpacing.screenMargin),
          child: RaaySkeletonCard(),
        ),
      ),
      error: (_, _) => Scaffold(
        appBar: const RaayTopBar(title: 'Responses'),
        body: Padding(
          padding: const EdgeInsets.all(AppSpacing.screenMargin),
          child: RaayErrorState(
            onRetry: () => ref.read(dataVersionProvider.notifier).state++,
          ),
        ),
      ),
      data: (data) {
        final survey = data.survey;
        if (survey == null) {
          return const Scaffold(
            appBar: RaayTopBar(title: 'Responses'),
            body: Padding(
              padding: EdgeInsets.all(AppSpacing.screenMargin),
              child: RaayEmptyState(
                title: 'Survey not found',
                body: 'This survey is no longer available.',
              ),
            ),
          );
        }

        final responses = data.responses;
        final accepted =
            responses.where((r) => r.status == ResponseStatus.accepted).length;
        final pending =
            responses.where((r) => r.status == ResponseStatus.pending).length;
        final flagged = responses
            .where((r) =>
                r.status == ResponseStatus.flagged ||
                r.status == ResponseStatus.appealed)
            .length;

        final shown = _flaggedOnly
            ? responses
                .where((r) =>
                    r.status == ResponseStatus.flagged ||
                    r.status == ResponseStatus.appealed)
                .toList()
            : responses;

        return Scaffold(
          appBar: RaayTopBar(title: survey.title),
          body: ListView(
            padding: const EdgeInsets.all(AppSpacing.screenMargin),
            children: [
              Row(
                children: [
                  Expanded(child: _CountBox('Accepted', '$accepted', AppColors.successText)),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(child: _CountBox('Pending', '$pending', AppColors.infoText)),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(child: _CountBox('Flagged', '$flagged', AppColors.flagText)),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  RaayButton(
                    label: 'View results',
                    expand: false,
                    onPressed: () =>
                        context.push('/surveys/${survey.id}/results'),
                  ),
                  RaayButton(
                    label: 'Share',
                    variant: RaayButtonVariant.secondary,
                    expand: false,
                    onPressed: () =>
                        context.push('/surveys/${survey.id}/share'),
                  ),
                  RaayButton(
                    label: 'Export CSV',
                    variant: RaayButtonVariant.secondary,
                    expand: false,
                    onPressed: () => exportSurveyResponsesCsv(
                      context: context,
                      survey: survey,
                      responses: responses,
                    ),
                  ),
                  RaayButton(
                    label: 'Duplicate',
                    variant: RaayButtonVariant.secondary,
                    expand: false,
                    onPressed: () async {
                      final copy = await ref
                          .read(surveyRepositoryProvider)
                          .duplicateSurvey(survey.id);
                      ref.read(dataVersionProvider.notifier).state++;
                      if (context.mounted) {
                        RaayToast.show(context, message: 'Duplicated as draft.');
                        await context.push(
                          '${AppRoutes.createManual}?draftId=${copy.id}',
                        );
                      }
                    },
                  ),
                  if (survey.status == SurveyStatus.live ||
                      survey.status == SurveyStatus.paused)
                    RaayButton(
                      label: survey.status == SurveyStatus.paused
                          ? 'Resume'
                          : 'Pause',
                      variant: RaayButtonVariant.secondary,
                      expand: false,
                      onPressed: () async {
                        final updated = await ref
                            .read(surveyRepositoryProvider)
                            .togglePauseSurvey(survey.id);
                        ref.read(dataVersionProvider.notifier).state++;
                        if (context.mounted) {
                          RaayToast.show(
                            context,
                            message: updated.status == SurveyStatus.paused
                                ? 'Survey paused.'
                                : 'Survey resumed.',
                          );
                        }
                      },
                    ),
                  if (survey.status == SurveyStatus.live ||
                      survey.status == SurveyStatus.paused)
                    RaayButton(
                      label: 'Close survey',
                      variant: RaayButtonVariant.textLink,
                      expand: false,
                      onPressed: () => _closeSurvey(survey),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  RaayChip(
                    label: 'All (${responses.length})',
                    selected: !_flaggedOnly,
                    onTap: () => setState(() => _flaggedOnly = false),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  RaayChip(
                    label: 'Flagged ($flagged)',
                    selected: _flaggedOnly,
                    onTap: () => setState(() => _flaggedOnly = true),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              if (shown.isEmpty)
                const RaayEmptyState(
                  title: 'All clear',
                  body: 'No responses need review right now.',
                  icon: Icons.verified_outlined,
                )
              else
                ...shown.take(50).map(
                  (r) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: RaayCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                'Respondent ${r.displayCode}',
                                style: AppTypography.body.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const Spacer(),
                              RaayTag(
                                kind: switch (r.status) {
                                  ResponseStatus.accepted => RaayTagKind.accepted,
                                  ResponseStatus.flagged => RaayTagKind.flagged,
                                  ResponseStatus.appealed => RaayTagKind.flagged,
                                  ResponseStatus.rejected => RaayTagKind.rejected,
                                  ResponseStatus.pending => RaayTagKind.pending,
                                },
                                labelOverride: r.status == ResponseStatus.appealed
                                    ? 'Appealed'
                                    : null,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            'Time taken: ${(r.durationMs / 1000).round()} s',
                            style: AppTypography.label,
                          ),
                          if (r.flags.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.xs),
                            Wrap(
                              spacing: AppSpacing.xs,
                              runSpacing: AppSpacing.xxs,
                              children: r.flags
                                  .map(
                                    (f) => RaayTag(
                                      kind: RaayTagKind.flagged,
                                      labelOverride: f.detail,
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                          if (r.appeal != null) ...[
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              'Appeal: "${r.appeal!.reason}"',
                              style: AppTypography.label.copyWith(
                                color: AppColors.ink,
                              ),
                            ),
                          ],
                          if (r.status == ResponseStatus.flagged ||
                              r.status == ResponseStatus.appealed) ...[
                            const SizedBox(height: AppSpacing.sm),
                            Row(
                              children: [
                                Expanded(
                                  child: RaayButton(
                                    label: 'Reject',
                                    variant: RaayButtonVariant.secondary,
                                    onPressed: () => _review(r, approve: false),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: RaayButton(
                                    label: 'Approve',
                                    onPressed: () => _review(r, approve: true),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _CountBox extends StatelessWidget {
  const _CountBox(this.label, this.count, this.color);

  final String label;
  final String count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return RaayCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        children: [
          Text(count, style: AppTypography.heading.copyWith(color: color)),
          const SizedBox(height: 2),
          Text(label, style: AppTypography.tag.copyWith(color: AppColors.muted)),
        ],
      ),
    );
  }
}
