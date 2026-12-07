import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:raay/app/app_config.dart';
import 'package:raay/app/providers.dart';
import 'package:raay/app/router.dart';
import 'package:raay/core/constants/limits.dart';
import 'package:raay/core/security/input_validators.dart';
import 'package:raay/core/theme/colors.dart';
import 'package:raay/core/theme/spacing.dart';
import 'package:raay/core/theme/typography.dart';
import 'package:raay/core/widgets/widgets.dart';
import 'package:raay/data/models/models.dart';
import 'package:raay/data/repositories/repositories.dart';
import 'package:share_plus/share_plus.dart';

final _shareDataProvider = FutureProvider.family<
    ({SurveyModel? survey, ShareLinkModel share}), String>(
  (ref, surveyId) async {
    ref.watch(dataVersionProvider);
    final survey = await ref.read(surveyRepositoryProvider).getSurvey(surveyId);
    final share =
        await ref.read(shareRepositoryProvider).getOrCreateShareLink(surveyId);
    return (survey: survey, share: share);
  },
);

/// Screen 21: Share survey (access modes, copy/share link, QR code, invite passcode, regenerate).
class ShareSurveyScreen extends ConsumerStatefulWidget {
  const ShareSurveyScreen({
    required this.surveyId,
    this.firstPublish = false,
    super.key,
  });

  final String surveyId;
  final bool firstPublish;

  @override
  ConsumerState<ShareSurveyScreen> createState() => _ShareSurveyScreenState();
}

class _ShareSurveyScreenState extends ConsumerState<ShareSurveyScreen> {
  final TextEditingController _passcodeController = TextEditingController();
  String? _passcodeError;

  @override
  void dispose() {
    _passcodeController.dispose();
    super.dispose();
  }

  String _shareUrl(String token) {
    final base = AppConfig.shareBaseUrl.endsWith('/')
        ? AppConfig.shareBaseUrl
        : '${AppConfig.shareBaseUrl}/';
    return '${base}s/$token';
  }

  Future<void> _setAccess(SurveyAccess access) async {
    try {
      await ref.read(shareRepositoryProvider).updateShareSettings(
        surveyId: widget.surveyId,
        access: access,
      );
      ref.read(dataVersionProvider.notifier).state++;
    } on RepositoryException catch (e) {
      if (mounted) RaayToast.show(context, message: e.message);
    }
  }

  Future<void> _savePasscode() async {
    final code = _passcodeController.text;
    if (!InputValidators.isValidPasscode(code)) {
      setState(() => _passcodeError = 'Passcode must be 6 to 12 characters.');
      return;
    }
    setState(() => _passcodeError = null);
    try {
      await ref.read(shareRepositoryProvider).updateShareSettings(
        surveyId: widget.surveyId,
        access: SurveyAccess.invite,
        rawPasscode: code,
      );
      if (!mounted) return;
      ref.read(dataVersionProvider.notifier).state++;
      RaayToast.show(context, message: 'Invite passcode saved (stored hashed).');
    } on RepositoryException catch (e) {
      if (mounted) setState(() => _passcodeError = e.message);
    }
  }

  Future<void> _regenerate() async {
    final ok = await showRaayConfirmDialog(
      context: context,
      title: 'Regenerate link?',
      body: 'The previous share link and QR code will immediately stop working.',
      confirmLabel: 'Regenerate',
      destructive: true,
    );
    if (!ok || !mounted) return;
    await ref.read(shareRepositoryProvider).regenerateLink(widget.surveyId);
    if (!mounted) return;
    ref.read(dataVersionProvider.notifier).state++;
    RaayToast.show(context, message: 'New link generated.');
  }

  @override
  Widget build(BuildContext context) {
    final asyncData = ref.watch(_shareDataProvider(widget.surveyId));

    return Scaffold(
      appBar: RaayTopBar(
        title: 'Share your survey',
        onBack: widget.firstPublish
            ? () => context.go(AppRoutes.home)
            : () => context.pop(),
      ),
      body: asyncData.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(AppSpacing.screenMargin),
          child: RaaySkeletonCard(),
        ),
        error: (_, _) => Padding(
          padding: const EdgeInsets.all(AppSpacing.screenMargin),
          child: RaayErrorState(
            onRetry: () => ref.read(dataVersionProvider.notifier).state++,
          ),
        ),
        data: (data) {
          final survey = data.survey;
          final share = data.share;
          final url = _shareUrl(share.token);
          final strength = InputValidators.passcodeStrength(
            _passcodeController.text,
          );
          final strengthLabel = switch (strength) {
            2 => 'Strong passcode',
            1 => 'Fair passcode (add a symbol to strengthen)',
            _ => 'Use 6-12 characters with letters and numbers',
          };

          return ListView(
            padding: const EdgeInsets.all(AppSpacing.screenMargin),
            children: [
              if (survey != null) ...[
                Text(survey.title, style: AppTypography.title),
                const SizedBox(height: AppSpacing.md),
              ],
              Text('Who can answer', style: AppTypography.heading),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  RaayChip(
                    label: 'RAAY community',
                    selected: share.access == SurveyAccess.community,
                    onTap: () => _setAccess(SurveyAccess.community),
                  ),
                  RaayChip(
                    label: 'Anyone with the link',
                    selected: share.access == SurveyAccess.link,
                    onTap: () => _setAccess(SurveyAccess.link),
                  ),
                  RaayChip(
                    label: 'Invite-only',
                    selected: share.access == SurveyAccess.invite,
                    onTap: () => _setAccess(SurveyAccess.invite),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              RaayCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Survey link', style: AppTypography.heading),
                    const SizedBox(height: AppSpacing.xs),
                    SelectableText(url, style: AppTypography.label),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Expanded(
                          child: RaayButton(
                            label: 'Copy',
                            variant: RaayButtonVariant.secondary,
                            onPressed: () async {
                              await Clipboard.setData(ClipboardData(text: url));
                              if (context.mounted) {
                                RaayToast.show(context, message: 'Link copied');
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: RaayButton(
                            label: 'Share',
                            onPressed: () async {
                              try {
                                await Share.share(
                                  'Answer "${survey?.title ?? 'my survey'}" on RAAY: $url',
                                );
                              } catch (_) {}
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.cardGap),
              RaayCard(
                child: Column(
                  children: [
                    Text('QR code', style: AppTypography.heading),
                    const SizedBox(height: AppSpacing.sm),
                    QrImageView(
                      data: url,
                      size: 180,
                      backgroundColor: AppColors.surface,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    RaayButton(
                      label: 'Share QR link',
                      variant: RaayButtonVariant.secondary,
                      onPressed: () async {
                        try {
                          await Share.share(url);
                        } catch (_) {}
                      },
                    ),
                  ],
                ),
              ),
              if (share.access == SurveyAccess.invite) ...[
                const SizedBox(height: AppSpacing.cardGap),
                RaayCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      RaayTextField(
                        controller: _passcodeController,
                        label: 'Invite passcode',
                        hint: '6 to 12 characters',
                        helperText: strengthLabel,
                        errorText: _passcodeError,
                        obscureText: true,
                        maxLength: AppLimits.passcodeMax,
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      RaayButton(
                        label: 'Save passcode',
                        onPressed: _savePasscode,
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              Align(
                alignment: Alignment.centerLeft,
                child: RaayButton(
                  label: 'Regenerate link',
                  variant: RaayButtonVariant.textLink,
                  expand: false,
                  onPressed: _regenerate,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Responses from shared links are quality-checked in the same way.',
                style: AppTypography.label,
              ),
              const SizedBox(height: AppSpacing.lg),
              RaayButton(
                label: 'Done',
                onPressed: () => context.go(AppRoutes.home),
              ),
            ],
          );
        },
      ),
    );
  }
}
