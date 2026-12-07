import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:raay/app/providers.dart';
import 'package:raay/app/router.dart';
import 'package:raay/core/constants/economy.dart';
import 'package:raay/core/theme/colors.dart';
import 'package:raay/core/theme/spacing.dart';
import 'package:raay/core/theme/typography.dart';
import 'package:raay/core/widgets/demo_gate_sheet.dart';
import 'package:raay/core/widgets/widgets.dart';
import 'package:raay/data/models/models.dart';
import 'package:raay/data/repositories/repositories.dart';

final _profileDataProvider = FutureProvider<
    ({Wallet wallet, List<LedgerEntry> ledger, SurveyResponse? rejected})>(
  (ref) async {
    ref.watch(dataVersionProvider);
    final user = ref.watch(authRepositoryProvider).currentUser;
    if (user == null) {
      return (
        wallet: const Wallet(uid: '', credits: 0, creditsPending: 0, walletPkr: 0),
        ledger: const <LedgerEntry>[],
        rejected: null,
      );
    }
    final wallet = await ref.read(walletRepositoryProvider).getWallet(user.uid);
    final ledger = await ref.read(walletRepositoryProvider).getLedger(user.uid);
    final responses =
        await ref.read(responseRepositoryProvider).listMyResponses(user.uid);
    final rejected = responses.cast<SurveyResponse?>().firstWhere(
      (r) => r?.status == ResponseStatus.rejected,
      orElse: () => null,
    );
    return (wallet: wallet, ledger: ledger, rejected: rejected);
  },
);

/// Screen 15: Profile screen with reputation, wallet, U4 Withdraw sheet, stats, and ledger.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _openWithdrawSheet(
    BuildContext context,
    WidgetRef ref,
    AppUser user,
  ) async {
    if (user.isDemo) {
      await showDemoSignUpSheet(context, actionName: 'request a demo payout');
      return;
    }
    final amountController = TextEditingController(text: '$minWithdrawPkr');
    var method = user.payoutMethod?.method ?? 'easypaisa';
    String? error;

    await showRaayBottomSheet<void>(
      context: context,
      title: 'Withdraw (Demo)',
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Demo only: no real money moves. Minimum PKR $minWithdrawPkr.',
              style: AppTypography.label,
            ),
            const SizedBox(height: AppSpacing.md),
            RaayTextField(
              controller: amountController,
              label: 'Amount (PKR)',
              keyboardType: TextInputType.number,
              errorText: error,
            ),
            const SizedBox(height: AppSpacing.sm),
            DropdownButtonFormField<String>(
              initialValue: method,
              decoration: const InputDecoration(labelText: 'Payout method'),
              items: const [
                DropdownMenuItem(value: 'easypaisa', child: Text('Easypaisa')),
                DropdownMenuItem(value: 'jazzcash', child: Text('JazzCash')),
                DropdownMenuItem(value: 'bank', child: Text('Bank account')),
              ],
              onChanged: (v) {
                if (v != null) setState(() => method = v);
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            RaayButton(
              label: 'Request demo payout',
              onPressed: () async {
                final amount = int.tryParse(amountController.text.trim()) ?? 0;
                try {
                  await ref.read(walletRepositoryProvider).requestDemoPayout(
                    uid: user.uid,
                    amountPkr: amount,
                    method: method,
                  );
                  if (!ctx.mounted) return;
                  Navigator.of(ctx).pop();
                  ref.read(dataVersionProvider.notifier).state++;
                  RaayToast.show(context, message: 'Demo payout requested');
                } on RepositoryException catch (e) {
                  setState(() => error = e.message);
                }
              },
            ),
          ],
        ),
      ),
    );
    amountController.dispose();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).valueOrNull ??
        ref.watch(authRepositoryProvider).currentUser;
    final asyncData = ref.watch(_profileDataProvider);

    return Scaffold(
      appBar: RaayTopBar(
        title: 'Profile',
        showBack: false,
        actions: [
          TextButton(
            onPressed: () => context.push(AppRoutes.settings),
            child: const Text('Settings'),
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
          if (user == null) {
            return Padding(
              padding: const EdgeInsets.all(AppSpacing.screenMargin),
              child: RaayEmptyState(
                title: 'Not signed in',
                body: 'Sign in with your phone number to view your profile.',
                primaryLabel: 'Sign in',
                onPrimary: () => context.go(AppRoutes.onboarding),
              ),
            );
          }

          final levelName = switch (user.level) {
            ReputationLevel.trusted => 'Trusted',
            ReputationLevel.regular => 'Regular',
            ReputationLevel.newcomer => 'Newcomer',
          };

          return ListView(
            padding: const EdgeInsets.all(AppSpacing.screenMargin),
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.primary,
                    child: Text(
                      user.initials,
                      style: AppTypography.heading.copyWith(
                        color: AppColors.onPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user.displayName, style: AppTypography.title),
                        Row(
                          children: [
                            const Icon(
                              Icons.verified,
                              size: 16,
                              color: AppColors.successText,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Phone verified (${user.maskedPhone})',
                              style: AppTypography.label,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              RaayCard(
                onTap: data.rejected != null
                    ? () => context.push(
                          '/responses/${data.rejected!.id}/rejected',
                        )
                    : null,
                child: Row(
                  children: [
                    const Icon(Icons.workspace_premium_outlined, color: AppColors.primary),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Reputation ${user.reputation.toStringAsFixed(1)} / 5 · Level: $levelName',
                            style: AppTypography.body.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            data.rejected != null
                                ? 'Tap to view rejected response details'
                                : 'All recent responses in good standing',
                            style: AppTypography.label,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.cardGap),
              RaayCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Credits: ${data.wallet.credits} · Wallet: PKR ${data.wallet.walletPkr}',
                      style: AppTypography.heading,
                    ),
                    if (data.wallet.creditsPending > 0) ...[
                      const SizedBox(height: 2),
                      Text(
                        '+ ${data.wallet.creditsPending} credits pending review',
                        style: AppTypography.label,
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: RaayButton(
                            label: 'Withdraw',
                            onPressed: () =>
                                _openWithdrawSheet(context, ref, user),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: RaayButton(
                            label: 'Edit profile',
                            variant: RaayButtonVariant.secondary,
                            onPressed: () => context.push(AppRoutes.editProfile),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.cardGap),
              Row(
                children: [
                  Expanded(child: _MiniStat('Answered', '${user.answeredCount}')),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(child: _MiniStat('Created', '${user.createdCount}')),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: _MiniStat('Accepted', '${user.acceptedRatePercent}%'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.cardGap),
              RaayCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Trust badges & streak', style: AppTypography.heading),
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        RaayTag(
                          kind: RaayTagKind.accepted,
                          labelOverride: 'Honest streak: ${user.honestStreak}',
                        ),
                        const RaayTag(
                          kind: RaayTagKind.exchange,
                          labelOverride: 'Verified Phone',
                        ),
                        if (user.acceptedCount >= 10)
                          const RaayTag(
                            kind: RaayTagKind.accepted,
                            labelOverride: '10+ Genuine Responses',
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sectionGap),
              Text('Recent activity', style: AppTypography.heading),
              const SizedBox(height: AppSpacing.sm),
              if (data.ledger.isEmpty)
                const RaayEmptyState(
                  title: 'No activity yet',
                  body: 'Your credit and demo wallet transactions appear here.',
                )
              else
                ...data.ledger.take(15).map(
                  (entry) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: RaayCard(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  entry.note,
                                  style: AppTypography.body.copyWith(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Text(
                                  entry.type.name.toUpperCase(),
                                  style: AppTypography.tag.copyWith(
                                    color: AppColors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            entry.isPkr
                                ? '${entry.amount >= 0 ? '+' : ''}PKR ${entry.amount}'
                                : '${entry.amount >= 0 ? '+' : ''}${entry.amount} cr',
                            style: AppTypography.body.copyWith(
                              fontWeight: FontWeight.w700,
                              color: entry.amount >= 0
                                  ? AppColors.successText
                                  : AppColors.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return RaayCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        children: [
          Text(value, style: AppTypography.heading),
          const SizedBox(height: 2),
          Text(label, style: AppTypography.tag.copyWith(color: AppColors.muted)),
        ],
      ),
    );
  }
}
