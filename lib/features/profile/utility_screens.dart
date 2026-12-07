import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:raay/app/providers.dart';
import 'package:raay/core/security/input_validators.dart';
import 'package:raay/core/theme/colors.dart';
import 'package:raay/core/theme/spacing.dart';
import 'package:raay/core/theme/typography.dart';
import 'package:raay/core/widgets/app_tutorial_overlay.dart';
import 'package:raay/core/widgets/widgets.dart';
import 'package:raay/data/models/models.dart';

/// U1: Privacy - what we check.
class WhatWeCheckScreen extends StatelessWidget {
  const WhatWeCheckScreen({super.key});

  static const _items = [
    'One account per verified phone number to prevent fake accounts.',
    'One response per account per survey.',
    'Hashed device check (HMAC-SHA256) — your raw device identity is never stored.',
    'Answer timing and attention-check questions to spot rushed submissions.',
    'Same-answer pattern detection across consecutive scale questions.',
    'AI review of open-text answers for relevance (advisory flag only).',
    'A person (the researcher) decides on every flag — no automatic rejection.',
    'You can always appeal a rejected response.',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const RaayTopBar(title: 'What we check'),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenMargin),
        children: [
          RaayCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Keeping RAAY responses genuine', style: AppTypography.heading),
                const SizedBox(height: AppSpacing.sm),
                ..._items.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 2),
                          child: Icon(
                            Icons.check_circle_outline,
                            size: 18,
                            color: AppColors.successText,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(child: Text(item, style: AppTypography.body)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// U2: Payout method (Easypaisa, JazzCash, Bank account — masked, demo only).
class PayoutMethodScreen extends ConsumerStatefulWidget {
  const PayoutMethodScreen({super.key});

  @override
  ConsumerState<PayoutMethodScreen> createState() => _PayoutMethodScreenState();
}

class _PayoutMethodScreenState extends ConsumerState<PayoutMethodScreen> {
  String _method = 'easypaisa';
  final TextEditingController _accountController = TextEditingController();
  String? _error;

  @override
  void initState() {
    super.initState();
    final saved = ref.read(authRepositoryProvider).currentUser?.payoutMethod;
    if (saved != null) _method = saved.method;
  }

  @override
  void dispose() {
    _accountController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final raw = _accountController.text.trim();
    if (!InputValidators.isValidPayoutAccount(method: _method, value: raw)) {
      setState(
        () => _error = _method == 'bank'
            ? 'Enter a valid Pakistani IBAN (e.g. PK36SCBL0000001123456702).'
            : 'Enter a valid Pakistani mobile number (3XX XXXXXXX).',
      );
      return;
    }
    setState(() => _error = null);
    await ref.read(authRepositoryProvider).updateProfile(
      payoutMethod: PayoutMethodConfig(
        method: _method,
        maskedAccount: InputValidators.maskAccount(raw),
      ),
    );
    if (!mounted) return;
    RaayToast.show(context, message: 'Payout method saved (masked).');
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final saved = ref.watch(authRepositoryProvider).currentUser?.payoutMethod;

    return Scaffold(
      appBar: const RaayTopBar(title: 'Payout method'),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenMargin),
        children: [
          if (saved != null) ...[
            RaayCard(
              child: Text(
                'Saved: ${saved.method.toUpperCase()} (${saved.maskedAccount})',
                style: AppTypography.body,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          RaayRadioCard<String>(
            value: 'easypaisa',
            groupValue: _method,
            title: 'Easypaisa',
            onSelected: (v) => setState(() => _method = v),
          ),
          const SizedBox(height: AppSpacing.xs),
          RaayRadioCard<String>(
            value: 'jazzcash',
            groupValue: _method,
            title: 'JazzCash',
            onSelected: (v) => setState(() => _method = v),
          ),
          const SizedBox(height: AppSpacing.xs),
          RaayRadioCard<String>(
            value: 'bank',
            groupValue: _method,
            title: 'Bank account (IBAN)',
            onSelected: (v) => setState(() => _method = v),
          ),
          const SizedBox(height: AppSpacing.md),
          RaayTextField(
            controller: _accountController,
            label: _method == 'bank' ? 'Pakistani IBAN' : 'Mobile number',
            hint: _method == 'bank' ? 'PK36SCBL...' : '3001234567',
            errorText: _error,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Demo only: no real money moves.',
            style: AppTypography.label,
          ),
          const SizedBox(height: AppSpacing.lg),
          RaayButton(label: 'Save payout method', onPressed: _save),
        ],
      ),
    );
  }
}

/// U3: Edit profile (display name & language).
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final TextEditingController _nameController = TextEditingController();
  String _lang = 'en';

  @override
  void initState() {
    super.initState();
    final user = ref.read(authRepositoryProvider).currentUser;
    _nameController.text = user?.displayName ?? '';
    _lang = user?.language ?? 'en';
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const RaayTopBar(title: 'Edit profile'),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenMargin),
        children: [
          RaayTextField(
            controller: _nameController,
            label: 'Display name',
            maxLength: 60,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              RaayChip(
                label: 'English',
                selected: _lang == 'en',
                onTap: () => setState(() => _lang = 'en'),
              ),
              const SizedBox(width: AppSpacing.xs),
              RaayChip(
                label: 'اردو',
                selected: _lang == 'ur',
                onTap: () => setState(() => _lang = 'ur'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          RaayButton(
            label: 'Save changes',
            onPressed: () async {
              final name = _nameController.text.trim();
              if (name.length < 2) {
                RaayToast.show(context, message: 'Enter at least 2 characters.');
                return;
              }
              await ref.read(authRepositoryProvider).updateProfile(
                displayName: name,
                language: _lang,
              );
              ref.read(localeProvider.notifier).state = Locale(_lang);
              if (!context.mounted) return;
              RaayToast.show(context, message: 'Profile updated.');
              context.pop();
            },
          ),
        ],
      ),
    );
  }
}

/// U5: Help & support FAQ accordion.
class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  static const _faqs = [
    (
      q: 'How do Exchange credits work?',
      a: 'Answer community surveys to earn credits (pending until quality checks pass), then spend 1 credit per requested response on your own survey.',
    ),
    (
      q: 'Are Paid surveys and withdrawals real money?',
      a: 'No. RAAY is a portfolio project — Paid quotes, demo wallets, welcome bonuses, and payouts are simulated only.',
    ),
    (
      q: 'What happens if my response is flagged?',
      a: 'Flagged responses are never automatically rejected. The researcher reviews the flag and decides; if rejected, you can submit an appeal.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const RaayTopBar(title: 'Help & support'),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenMargin),
        children: [
          RaayButton(
            label: 'Replay quick tour',
            leadingIcon: Icons.explore_outlined,
            variant: RaayButtonVariant.secondary,
            onPressed: () => showAppTutorialDialog(context),
          ),
          const SizedBox(height: AppSpacing.md),
          ..._faqs.map(
            (f) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: RaayCard(
                padding: EdgeInsets.zero,
                child: ExpansionTile(
                  title: Text(
                    f.q,
                    style: AppTypography.body.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [Text(f.a, style: AppTypography.label)],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// U6: Terms of use, privacy summary, and demo disclaimer.
class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const RaayTopBar(title: 'Terms of use'),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenMargin),
        children: [
          RaayCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('RAAY Terms & Privacy Summary', style: AppTypography.heading),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  '1. Portfolio & Demo Disclaimer: Payments, welcome bonuses, and wallet payouts in RAAY are simulated for demonstration purposes only. No real financial transactions occur.',
                  style: AppTypography.body,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  '2. Data Minimisation: We store only the data required to run surveys and quality checks. Phone numbers are masked in the UI and never shown to researchers. Device identifiers are hashed with HMAC-SHA256.',
                  style: AppTypography.body,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  '3. Research Ethics: Researchers must not collect sensitive personal data without appropriate ethical approval.',
                  style: AppTypography.body,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  '4. Account Control: You may delete your account at any time from Settings. Deletion removes personal profile data and anonymises past responses.',
                  style: AppTypography.body,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
