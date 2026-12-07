import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:raay/app/providers.dart';
import 'package:raay/core/theme/colors.dart';
import 'package:raay/core/theme/spacing.dart';
import 'package:raay/core/theme/typography.dart';
import 'package:raay/core/widgets/widgets.dart';
import 'package:raay/data/models/models.dart';

final _notificationsProvider = FutureProvider<List<AppNotification>>((ref) async {
  ref.watch(dataVersionProvider);
  final uid = ref.watch(authRepositoryProvider).currentUser?.uid;
  if (uid == null) return const [];
  return ref.read(notificationRepositoryProvider).listNotifications(uid);
});

/// In-app Notification Center for researcher & respondent updates.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncItems = ref.watch(_notificationsProvider);
    final uid = ref.watch(authRepositoryProvider).currentUser?.uid;

    return Scaffold(
      appBar: RaayTopBar(
        title: 'Notifications',
        actions: [
          if (uid != null)
            TextButton(
              onPressed: () async {
                await ref.read(notificationRepositoryProvider).markAllRead(uid);
                ref.read(dataVersionProvider.notifier).state++;
              },
              child: const Text('Mark all read'),
            ),
        ],
      ),
      body: asyncItems.when(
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
        data: (items) {
          if (items.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.screenMargin),
                child: RaayEmptyState(
                  title: 'No notifications yet',
                  body:
                      'Updates on new survey responses, flags, and credits appear here.',
                  icon: Icons.notifications_none_outlined,
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.screenMargin),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, i) {
              final n = items[i];
              return RaayCard(
                onTap: n.route != null ? () => context.push(n.route!) : null,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      margin: const EdgeInsets.only(top: 6),
                      decoration: BoxDecoration(
                        color: n.read ? AppColors.border : AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            n.title,
                            style: AppTypography.body.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(n.body, style: AppTypography.label),
                        ],
                      ),
                    ),
                    if (n.route != null)
                      const Icon(Icons.chevron_right, color: AppColors.muted),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
