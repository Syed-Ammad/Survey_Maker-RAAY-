import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:raay/app/providers.dart';
import 'package:raay/core/theme/colors.dart';
import 'package:raay/core/theme/spacing.dart';
import 'package:raay/core/theme/typography.dart';
import 'package:raay/core/widgets/widgets.dart';
import 'package:raay/data/models/models.dart';
import 'package:raay/features/responses/responses_flagged_screen.dart';

final _resultsDataProvider = FutureProvider.family<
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

/// Screen 20: Results summary with quality donut chart, per-question charts, table toggle, and safe CSV export.
class ResultsSummaryScreen extends ConsumerStatefulWidget {
  const ResultsSummaryScreen({required this.surveyId, super.key});

  final String surveyId;

  @override
  ConsumerState<ResultsSummaryScreen> createState() =>
      _ResultsSummaryScreenState();
}

class _ResultsSummaryScreenState extends ConsumerState<ResultsSummaryScreen> {
  bool _includePending = false;
  bool _tableView = false;

  @override
  Widget build(BuildContext context) {
    final asyncData = ref.watch(_resultsDataProvider(widget.surveyId));

    return Scaffold(
      appBar: RaayTopBar(
        title: 'Results',
        actions: [
          IconButton(
            tooltip: _tableView ? 'Chart view' : 'Table view',
            onPressed: () => setState(() => _tableView = !_tableView),
            icon: Icon(
              _tableView ? Icons.bar_chart : Icons.table_chart_outlined,
              color: AppColors.ink,
            ),
          ),
        ],
      ),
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
        data: (data) {
          final survey = data.survey;
          if (survey == null) {
            return const Padding(
              padding: EdgeInsets.all(AppSpacing.screenMargin),
              child: RaayEmptyState(
                title: 'Survey not found',
                body: 'Return to My surveys to choose another study.',
              ),
            );
          }

          final all = data.responses;
          final accepted =
              all.where((r) => r.status == ResponseStatus.accepted).toList();
          final pending =
              all.where((r) => r.status == ResponseStatus.pending).toList();
          final flagged = all
              .where((r) =>
                  r.status == ResponseStatus.flagged ||
                  r.status == ResponseStatus.appealed)
              .toList();
          final rejected =
              all.where((r) => r.status == ResponseStatus.rejected).toList();

          final included =
              _includePending ? [...accepted, ...pending] : accepted;
          final completion = survey.targetResponses > 0
              ? ((accepted.length / survey.targetResponses) * 100)
                  .round()
                  .clamp(0, 100)
              : 0;

          return ListView(
            padding: const EdgeInsets.all(AppSpacing.screenMargin),
            children: [
              Text(survey.title, style: AppTypography.title),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                '${accepted.length} accepted responses · $completion% complete',
                style: AppTypography.label,
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.xs,
                children: [
                  RaayChip(
                    label: 'Accepted',
                    selected: !_includePending,
                    onTap: () => setState(() => _includePending = false),
                  ),
                  RaayChip(
                    label: 'Include pending',
                    selected: _includePending,
                    onTap: () => setState(() => _includePending = true),
                  ),
                  RaayChip(
                    label: 'Table view',
                    selected: _tableView,
                    onTap: () => setState(() => _tableView = !_tableView),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              _QualityDonutCard(
                accepted: accepted.length,
                pending: pending.length,
                flagged: flagged.length,
                rejected: rejected.length,
              ),
              const SizedBox(height: AppSpacing.md),
              if (included.isEmpty)
                const RaayEmptyState(
                  title: 'No accepted responses yet.',
                  body:
                      'Responses appear here once they pass quality checks or are approved.',
                )
              else
                ...survey.questions.map(
                  (q) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.cardGap),
                    child: _QuestionResultCard(
                      question: q,
                      responses: included,
                      tableView: _tableView,
                    ),
                  ),
                ),
              const SizedBox(height: AppSpacing.sm),
              RaayButton(
                label: 'Export CSV',
                onPressed: () => exportSurveyResponsesCsv(
                  context: context,
                  survey: survey,
                  responses: included,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              RaayButton(
                label: 'Back to responses',
                variant: RaayButtonVariant.secondary,
                onPressed: () => context.pop(),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _QualityDonutCard extends StatelessWidget {
  const _QualityDonutCard({
    required this.accepted,
    required this.pending,
    required this.flagged,
    required this.rejected,
  });

  final int accepted;
  final int pending;
  final int flagged;
  final int rejected;

  @override
  Widget build(BuildContext context) {
    final total = accepted + pending + flagged + rejected;
    return Semantics(
      label:
          'Response quality breakdown: $accepted accepted, $pending pending, $flagged flagged, $rejected rejected',
      child: RaayCard(
        child: Row(
          children: [
            SizedBox(
              width: 110,
              height: 110,
              child: total == 0
                  ? const Center(child: Icon(Icons.pie_chart_outline))
                  : PieChart(
                      PieChartData(
                        centerSpaceRadius: 28,
                        sectionsSpace: 2,
                        sections: [
                          if (accepted > 0)
                            PieChartSectionData(
                              value: accepted.toDouble(),
                              color: AppColors.success,
                              radius: 20,
                              showTitle: false,
                            ),
                          if (pending > 0)
                            PieChartSectionData(
                              value: pending.toDouble(),
                              color: AppColors.primary,
                              radius: 20,
                              showTitle: false,
                            ),
                          if (flagged > 0)
                            PieChartSectionData(
                              value: flagged.toDouble(),
                              color: AppColors.flag,
                              radius: 20,
                              showTitle: false,
                            ),
                          if (rejected > 0)
                            PieChartSectionData(
                              value: rejected.toDouble(),
                              color: AppColors.error,
                              radius: 20,
                              showTitle: false,
                            ),
                        ],
                      ),
                    ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Response quality', style: AppTypography.heading),
                  const SizedBox(height: AppSpacing.xs),
                  Text('Accepted: $accepted', style: AppTypography.label),
                  Text('Pending: $pending', style: AppTypography.label),
                  Text('Flagged: $flagged', style: AppTypography.label),
                  Text('Rejected: $rejected', style: AppTypography.label),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuestionResultCard extends StatelessWidget {
  const _QuestionResultCard({
    required this.question,
    required this.responses,
    required this.tableView,
  });

  final QuestionModel question;
  final List<SurveyResponse> responses;
  final bool tableView;

  @override
  Widget build(BuildContext context) {
    final values = <String>[];
    for (final r in responses) {
      final ans = r.answers.cast<AnswerItem?>().firstWhere(
        (a) => a?.questionId == question.id,
        orElse: () => null,
      );
      if (ans == null) continue;
      if (ans.value is List) {
        values.addAll((ans.value as List).map((e) => e.toString()));
      } else {
        final s = ans.displayValue.trim();
        if (s.isNotEmpty) values.add(s);
      }
    }

    if (question.type == QuestionType.openText) {
      final themes = _extractThemes(values);
      return RaayCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(question.text, style: AppTypography.heading),
            const SizedBox(height: AppSpacing.xs),
            Text('Common themes', style: AppTypography.label),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: themes
                  .map(
                    (t) => RaayTag(
                      kind: RaayTagKind.exchange,
                      labelOverride: t,
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: AppSpacing.sm),
            ...values.take(3).map(
              (v) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: Text('• $v', style: AppTypography.body),
              ),
            ),
            if (values.length > 3)
              RaayButton(
                label: 'View all answers (${values.length})',
                variant: RaayButtonVariant.textLink,
                expand: false,
                onPressed: () {
                  showRaayBottomSheet<void>(
                    context: context,
                    title: question.text,
                    builder: (_) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: values
                          .map(
                            (v) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Text('• $v', style: AppTypography.body),
                            ),
                          )
                          .toList(),
                    ),
                  );
                },
              ),
          ],
        ),
      );
    }

    final counts = <String, int>{};
    if (question.type == QuestionType.likert ||
        question.type == QuestionType.rating) {
      for (var i = 1; i <= 5; i++) {
        counts['$i'] = 0;
      }
    } else {
      for (final opt in question.options) {
        counts[opt] = 0;
      }
    }
    for (final v in values) {
      counts[v] = (counts[v] ?? 0) + 1;
    }
    final total = values.isEmpty ? 1 : values.length;

    double? avg;
    if (question.type == QuestionType.likert ||
        question.type == QuestionType.rating) {
      final nums = values.map(double.tryParse).whereType<double>().toList();
      if (nums.isNotEmpty) {
        avg = nums.reduce((a, b) => a + b) / nums.length;
      }
    }

    return RaayCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(question.text, style: AppTypography.heading),
          if (avg != null) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              'Average: ${avg.toStringAsFixed(2)} / 5',
              style: AppTypography.label.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          if (tableView)
            Table(
              border: TableBorder.all(color: AppColors.border),
              children: [
                TableRow(
                  decoration: const BoxDecoration(color: AppColors.infoTint),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text('Option', style: AppTypography.tag),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text('Count', style: AppTypography.tag),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text('Percent', style: AppTypography.tag),
                    ),
                  ],
                ),
                ...counts.entries.map((e) {
                  final pct = ((e.value / total) * 100).round();
                  return TableRow(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(e.key, style: AppTypography.label),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text('${e.value}', style: AppTypography.label),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text('$pct%', style: AppTypography.label),
                      ),
                    ],
                  );
                }),
              ],
            )
          else
            ...counts.entries.map((e) {
              final frac = e.value / total;
              final pct = (frac * 100).round();
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            e.key,
                            style: AppTypography.label.copyWith(
                              color: AppColors.ink,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          '${e.value} ($pct%)',
                          style: AppTypography.tag.copyWith(
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    RaayProgressBar(progress: frac, height: 10),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  List<String> _extractThemes(List<String> texts) {
    const stopWords = {
      'the', 'and', 'for', 'with', 'that', 'this', 'from', 'more', 'have',
      'your', 'response', 'would', 'should', 'could', 'about', 'into',
    };
    final freq = <String, int>{};
    for (final t in texts) {
      for (final word in t.toLowerCase().split(RegExp(r'[^a-z]+'))) {
        if (word.length < 4 || stopWords.contains(word)) continue;
        freq[word] = (freq[word] ?? 0) + 1;
      }
    }
    final sorted = freq.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    if (sorted.isEmpty) return const ['Feedback'];
    return sorted.take(4).map((e) => e.key).toList();
  }
}
