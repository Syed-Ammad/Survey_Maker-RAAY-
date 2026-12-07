import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:raay/app/providers.dart';
import 'package:raay/app/router.dart';
import 'package:raay/core/theme/colors.dart';
import 'package:raay/core/theme/spacing.dart';
import 'package:raay/core/theme/typography.dart';
import 'package:raay/core/widgets/widgets.dart';

/// Screen 14: Settings with English/Urdu switch, notifications, privacy/payout/help/terms, logout & delete account.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).valueOrNull ??
        ref.watch(authRepositoryProvider).currentUser;
    final locale = ref.watch(localeProvider);
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: const RaayTopBar(title: 'Settings'),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenMargin),
        children: [
          RaayCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Language', style: AppTypography.heading),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    RaayChip(
                      label: 'English',
                      selected: locale.languageCode == 'en',
                      onTap: () async {
                        ref.read(localeProvider.notifier).state =
                            const Locale('en');
                        if (user != null) {
                          await ref
                              .read(authRepositoryProvider)
                              .updateProfile(language: 'en');
                        }
                      },
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    RaayChip(
                      label: 'اردو',
                      selected: locale.languageCode == 'ur',
                      onTap: () async {
                        ref.read(localeProvider.notifier).state =
                            const Locale('ur');
                        if (user != null) {
                          await ref
                              .read(authRepositoryProvider)
                              .updateProfile(language: 'ur');
                        }
                      },
                    ),
                  ],
                ),
                const Divider(),
                const SizedBox(height: AppSpacing.xs),
                Text('Theme', style: AppTypography.heading),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.xs,
                  children: [
                    RaayChip(
                      label: 'Light',
                      selected: themeMode == ThemeMode.light,
                      onTap: () => ref.read(themeModeProvider.notifier).state =
                          ThemeMode.light,
                    ),
                    RaayChip(
                      label: 'Dark',
                      selected: themeMode == ThemeMode.dark,
                      onTap: () => ref.read(themeModeProvider.notifier).state =
                          ThemeMode.dark,
                    ),
                    RaayChip(
                      label: 'System',
                      selected: themeMode == ThemeMode.system,
                      onTap: () => ref.read(themeModeProvider.notifier).state =
                          ThemeMode.system,
                    ),
                  ],
                ),
                const Divider(),
                RaayToggle(
                  label: 'Notifications',
                  value: user?.notificationsOn ?? true,
                  onChanged: (v) async {
                    if (user != null) {
                      await ref
                          .read(authRepositoryProvider)
                          .updateProfile(notificationsOn: v);
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.cardGap),
          RaayCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _SettingsRow(
                  icon: Icons.verified_user_outlined,
                  title: 'Privacy: what we check',
                  onTap: () => context.push(AppRoutes.settingsPrivacy),
                ),
                const Divider(),
                _SettingsRow(
                  icon: Icons.account_balance_wallet_outlined,
                  title: 'Payout method',
                  onTap: () => context.push(AppRoutes.settingsPayout),
                ),
                const Divider(),
                _SettingsRow(
                  icon: Icons.help_outline,
                  title: 'Help & support',
                  onTap: () => context.push(AppRoutes.settingsHelp),
                ),
                const Divider(),
                _SettingsRow(
                  icon: Icons.description_outlined,
                  title: 'Terms of use',
                  onTap: () => context.push(AppRoutes.settingsTerms),
                ),
                const Divider(),
                const ListTile(
                  leading: Icon(Icons.info_outline, color: AppColors.muted),
                  title: Text('App version'),
                  trailing: Text('1.0.0'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          RaayButton(
            label: 'Log out',
            variant: RaayButtonVariant.secondary,
            onPressed: () async {
              final ok = await showRaayConfirmDialog(
                context: context,
                title: 'Log out?',
                body: 'You can sign back in anytime with your verified phone number.',
                confirmLabel: 'Log out',
              );
              if (!ok || !context.mounted) return;
              await ref.read(authRepositoryProvider).logout();
              if (context.mounted) context.go(AppRoutes.onboarding);
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          RaayButton(
            label: 'Delete my account',
            variant: RaayButtonVariant.textLink,
            onPressed: () async {
              final ok = await showRaayConfirmDialog(
                context: context,
                title: 'Delete your account?',
                body:
                    'Your personal profile and wallet data will be removed and your past survey responses will be anonymised.',
                confirmLabel: 'Delete account',
                destructive: true,
              );
              if (!ok || !context.mounted) return;
              await ref.read(authRepositoryProvider).deleteMyAccount();
              if (context.mounted) {
                RaayToast.show(context, message: 'Account deleted.');
                context.go(AppRoutes.onboarding);
              }
            },
          ),
        ],
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      minTileHeight: AppSpacing.minTapTarget,
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title, style: AppTypography.body),
      trailing: const Icon(Icons.chevron_right, color: AppColors.muted),
      onTap: onTap,
    );
  }
}
