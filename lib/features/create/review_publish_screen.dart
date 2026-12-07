import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:raay/app/providers.dart';
import 'package:raay/app/router.dart';
import 'package:raay/core/constants/economy.dart';
import 'package:raay/core/constants/pricing.dart';
import 'package:raay/core/theme/colors.dart';
import 'package:raay/core/theme/spacing.dart';
import 'package:raay/core/theme/typography.dart';
import 'package:raay/core/widgets/demo_gate_sheet.dart';
import 'package:raay/core/widgets/widgets.dart';
import 'package:raay/data/models/models.dart';
import 'package:raay/data/repositories/repositories.dart';
import 'package:raay/features/create/draft_state.dart';

final _publishWalletProvider = FutureProvider<Wallet>((ref) async {
  ref.watch(dataVersionProvider);
  final user = ref.watch(authRepositoryProvider).currentUser;
  if (user == null) {
    return const Wallet(uid: '', credits: 0, creditsPending: 0, walletPkr: 0);
  }
  return ref.read(walletRepositoryProvider).getWallet(user.uid);
});

/// Screen 07: Review and publish (Exchange credit check, Paid quote breakdown, ethics notice).
class ReviewPublishScreen extends ConsumerStatefulWidget {
  const ReviewPublishScreen({super.key});

  @override
  ConsumerState<ReviewPublishScreen> createState() =>
      _ReviewPublishScreenState();
}

class _ReviewPublishScreenState extends ConsumerState<ReviewPublishScreen> {
  CollectionMode _mode = CollectionMode.exchange;
  CloseRule _closeRule = CloseRule.target;
  int _deadlineDays = 7;
  bool _anonymous = true;
  bool _publishing = false;

  void _showPriceBreakdown(PriceQuote quote) {
    showRaayBottomSheet<void>(
      context: context,
      title: 'Price breakdown (simulated)',
      builder: (ctx) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _BreakdownRow('Per response', 'PKR ${quote.perResponsePkr.toStringAsFixed(0)}'),
          _BreakdownRow('Target responses', '${quote.targetResponses}'),
          _BreakdownRow('Audience multiplier', '${quote.audienceMultiplier}x'),
          _BreakdownRow('Urgency multiplier', '${quote.urgencyMultiplier}x'),
          _BreakdownRow('Quality multiplier', '${quote.qualityMultiplier}x'),
          const Divider(),
          _BreakdownRow('Total (incl. 10% platform fee)', 'PKR ${quote.totalPkr}', bold: true),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Demo wallet only: no real money is charged.',
            style: AppTypography.label,
          ),
        ],
      ),
    );
  }

  void _showSurveyPreview(SurveyModel draft) {
    showRaayBottomSheet<void>(
      context: context,
      title: draft.title.isEmpty ? 'Survey preview' : draft.title,
      builder: (ctx) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...draft.questions.asMap().entries.map(
            (e) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Text('${e.key + 1}. ${e.value.text}', style: AppTypography.body),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _publish(SurveyModel draft) async {
    final user = ref.read(authRepositoryProvider).currentUser;
    if (user == null || user.isDemo) {
      await showDemoSignUpSheet(context, actionName: 'publish this survey');
      return;
    }

    final confirmed = await showRaayConfirmDialog(
      context: context,
      title: 'Publish survey?',
      body: _mode == CollectionMode.exchange
          ? 'This will deduct ${publishCostExchange(draft.targetResponses)} credits and make your survey live.'
          : 'This will publish your survey in simulated Paid mode (no real money charged).',
      confirmLabel: 'Publish survey',
    );
    if (!confirmed || !mounted) return;

    setState(() => _publishing = true);
    try {
      final live = await ref.read(surveyRepositoryProvider).publishSurvey(
        draft: draft,
        mode: _mode,
        closeRule: _closeRule,
        closesAt: DateTime.now().add(Duration(days: _deadlineDays)),
        anonymous: _anonymous,
        deadlineDays: _deadlineDays,
      );
      if (!mounted) return;
      ref.read(dataVersionProvider.notifier).state++;
      context.go('/surveys/${live.id}/share?firstPublish=true');
    } on RepositoryException catch (e) {
      if (mounted) RaayToast.show(context, message: e.message);
    } finally {
      if (mounted) setState(() => _publishing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final draftState = ref.watch(surveyDraftProvider);
    final draft = draftState.draft;
    final wallet = ref.watch(_publishWalletProvider).valueOrNull ??
        const Wallet(uid: '', credits: 0, creditsPending: 0, walletPkr: 0);

    final exchangeCost = publishCostExchange(draft.targetResponses);
    final shortCredits = (exchangeCost - wallet.credits).clamp(0, 100000);
    final quote = calculatePaidQuote(
      estimatedMinutes: draft.estimatedMinutes,
      targetResponses: draft.targetResponses,
      audience: draft.audience.group,
      deadlineDays: _deadlineDays,
    );

    final canPublish =
        _mode == CollectionMode.paid || shortCredits == 0;

    return Scaffold(
      appBar: const RaayTopBar(title: 'Review and publish'),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenMargin),
        children: [
          RaayCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  draft.title.isEmpty ? 'Untitled survey' : draft.title,
                  style: AppTypography.heading,
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  '${draft.questions.length} questions · about ${draft.estimatedMinutes} min',
                  style: AppTypography.label,
                ),
                Text(
                  '${draft.audience.displayLabel} · ${draft.targetResponses} responses',
                  style: AppTypography.label,
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    RaayButton(
                      label: 'Preview survey',
                      variant: RaayButtonVariant.textLink,
                      expand: false,
                      onPressed: () => _showSurveyPreview(draft),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    RaayButton(
                      label: 'Edit',
                      variant: RaayButtonVariant.textLink,
                      expand: false,
                      onPressed: () => context.pop(),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          RaayCard(
            child: RaayStepper(
              label: 'Target responses',
              value: draft.targetResponses,
              min: minTargetResponses,
              max: maxTargetResponses,
              step: 10,
              onChanged: (v) => ref
                  .read(surveyDraftProvider.notifier)
                  .updateMeta(targetResponses: v),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'How do you want to collect responses?',
            style: AppTypography.heading,
          ),
          const SizedBox(height: AppSpacing.sm),
          RaayRadioCard<CollectionMode>(
            value: CollectionMode.exchange,
            groupValue: _mode,
            title: 'Exchange (earn credits)',
            subtitle:
                'Cost: $exchangeCost credits · You have: ${wallet.credits} credits',
            trailing: const RaayTag(kind: RaayTagKind.exchange),
            onSelected: (v) => setState(() => _mode = v),
            footer: shortCredits > 0
                ? Container(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: AppColors.flagTint,
                      borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'You need $shortCredits more credits',
                          style: AppTypography.tag.copyWith(
                            color: AppColors.flagText,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        InkWell(
                          onTap: () => context.go(AppRoutes.surveys),
                          child: Text(
                            'How to earn credits → Answer community surveys',
                            style: AppTypography.tag.copyWith(
                              color: AppColors.primary,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                : null,
          ),
          const SizedBox(height: AppSpacing.sm),
          RaayRadioCard<CollectionMode>(
            value: CollectionMode.paid,
            groupValue: _mode,
            title: 'Paid · PKR ${quote.totalPkr}',
            subtitle: 'Based on: length · audience · deadline · quality level',
            trailing: const RaayTag(kind: RaayTagKind.paid),
            onSelected: (v) => setState(() => _mode = v),
            footer: Align(
              alignment: Alignment.centerLeft,
              child: InkWell(
                onTap: () => _showPriceBreakdown(quote),
                child: Text(
                  'See price breakdown',
                  style: AppTypography.tag.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Close when', style: AppTypography.heading),
          const SizedBox(height: AppSpacing.sm),
          RaayCard(
            child: Column(
              children: [
                Row(
                  children: [
                    RaayChip(
                      label: 'Target reached',
                      selected: _closeRule == CloseRule.target,
                      onTap: () =>
                          setState(() => _closeRule = CloseRule.target),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    RaayChip(
                      label: 'On a date',
                      selected: _closeRule == CloseRule.date,
                      onTap: () => setState(() => _closeRule = CloseRule.date),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                DropdownButtonFormField<int>(
                  initialValue: _deadlineDays,
                  decoration: const InputDecoration(labelText: 'Deadline'),
                  items: const [
                    DropdownMenuItem(value: 3, child: Text('3 days')),
                    DropdownMenuItem(value: 7, child: Text('7 days')),
                    DropdownMenuItem(value: 14, child: Text('14 days')),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _deadlineDays = v);
                  },
                ),
                const SizedBox(height: AppSpacing.xs),
                RaayToggle(
                  label: 'Anonymous responses',
                  value: _anonymous,
                  onChanged: (v) => setState(() => _anonymous = v),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: AppColors.infoTint,
              borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
            ),
            child: Text(
              'Research ethics notice: Do not collect sensitive personal data unless you have approval.',
              style: AppTypography.tag.copyWith(color: AppColors.infoText),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          RaayButton(
            label: 'Publish survey',
            isLoading: _publishing,
            onPressed: canPublish ? () => _publish(draft) : null,
          ),
        ],
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow(this.label, this.value, {this.bold = false});

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = bold
        ? AppTypography.body.copyWith(fontWeight: FontWeight.w700)
        : AppTypography.body;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(value, style: style),
        ],
      ),
    );
  }
}
