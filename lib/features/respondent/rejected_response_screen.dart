import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:raay/app/providers.dart';
import 'package:raay/core/constants/limits.dart';
import 'package:raay/core/security/input_validators.dart';
import 'package:raay/core/theme/colors.dart';
import 'package:raay/core/theme/spacing.dart';
import 'package:raay/core/theme/typography.dart';
import 'package:raay/core/widgets/widgets.dart';
import 'package:raay/data/models/models.dart';
import 'package:raay/data/repositories/repositories.dart';

final _rejectedResponseProvider = FutureProvider.family<SurveyResponse?, String>(
  (ref, id) {
    ref.watch(dataVersionProvider);
    return ref.read(responseRepositoryProvider).getResponse(id);
  },
);

/// Screen 13: Rejected response notice with Appeal dialog (up to 280 chars).
class RejectedResponseScreen extends ConsumerStatefulWidget {
  const RejectedResponseScreen({required this.responseId, super.key});

  final String responseId;

  @override
  ConsumerState<RejectedResponseScreen> createState() =>
      _RejectedResponseScreenState();
}

class _RejectedResponseScreenState
    extends ConsumerState<RejectedResponseScreen> {
  Future<void> _openAppealDialog(SurveyResponse response) async {
    final controller = TextEditingController();
    String? error;
    final submitted = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (dialogCtx, setDialogState) => AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          ),
          title: Text('Appeal rejection', style: AppTypography.heading),
          content: RaayTextField(
            controller: controller,
            label: 'Why do you think this was a mistake?',
            hint: 'Explain briefly...',
            maxLength: AppLimits.appealMax,
            maxLines: 3,
            errorText: error,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (!InputValidators.isValidAppealReason(controller.text)) {
                  setDialogState(
                    () => error = 'Write 5 to 280 characters.',
                  );
                  return;
                }
                try {
                  await ref.read(responseRepositoryProvider).appealResponse(
                    responseId: response.id,
                    reason: controller.text,
                  );
                  if (dialogCtx.mounted) Navigator.of(dialogCtx).pop(true);
                } on RepositoryException catch (e) {
                  setDialogState(() => error = e.message);
                }
              },
              child: const Text('Send appeal'),
            ),
          ],
        ),
      ),
    );
    controller.dispose();

    if (submitted == true && mounted) {
      ref.read(dataVersionProvider.notifier).state++;
      RaayToast.show(context, message: 'Appeal sent');
    }
  }

  @override
  Widget build(BuildContext context) {
    final asyncResp = ref.watch(_rejectedResponseProvider(widget.responseId));
    final user = ref.watch(authRepositoryProvider).currentUser;

    return Scaffold(
      appBar: const RaayTopBar(title: 'Response status'),
      body: asyncResp.when(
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
        data: (resp) {
          if (resp == null) {
            return const Padding(
              padding: EdgeInsets.all(AppSpacing.screenMargin),
              child: RaayEmptyState(
                title: 'Response not found',
                body: 'This record is no longer available.',
              ),
            );
          }

          final reason = resp.decision?.note.isNotEmpty == true
              ? resp.decision!.note
              : (resp.flags.isNotEmpty
                  ? resp.flags.first.detail
                  : 'Quality check did not pass');
          final alreadyAppealed = resp.status == ResponseStatus.appealed;
          final rep = user?.reputation ?? 4.5;

          return Padding(
            padding: const EdgeInsets.all(AppSpacing.screenMargin),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 84,
                    height: 84,
                    decoration: const BoxDecoration(
                      color: AppColors.errorTint,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.priority_high,
                      size: 44,
                      color: AppColors.errorText,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  alreadyAppealed ? 'Appeal sent' : 'Response rejected',
                  textAlign: TextAlign.center,
                  style: AppTypography.title,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Reason: $reason',
                  textAlign: TextAlign.center,
                  style: AppTypography.body,
                ),
                const SizedBox(height: AppSpacing.lg),
                RaayCard(
                  child: Column(
                    children: [
                      Text(
                        'No credit was added.',
                        style: AppTypography.body.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        'Reputation: ${(rep + 0.1).clamp(1.0, 5.0).toStringAsFixed(1)} → ${rep.toStringAsFixed(1)}',
                        style: AppTypography.label,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  alreadyAppealed
                      ? 'The researcher will review your appeal.'
                      : 'Think this is a mistake?',
                  textAlign: TextAlign.center,
                  style: AppTypography.label,
                ),
                const SizedBox(height: AppSpacing.sm),
                if (!alreadyAppealed)
                  RaayButton(
                    label: 'Appeal',
                    onPressed: () => _openAppealDialog(resp),
                  ),
                const SizedBox(height: AppSpacing.sm),
                RaayButton(
                  label: 'OK',
                  variant: RaayButtonVariant.secondary,
                  onPressed: () => context.pop(),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
