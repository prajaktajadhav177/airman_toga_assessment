import 'package:airman_toga_assessment/features/auth/data/models/notification_item.dart';
import 'package:airman_toga_assessment/features/auth/providers/notifications_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_utils.dart';

import '../../../../shared/widgets/loading_widget.dart';
import '../../../../shared/widgets/error_widget.dart';
import '../../../../shared/widgets/empty_state_widget.dart';
import '../../../../shared/widgets/toga_app_bar.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(notificationsProvider);
    final filtered = ref.watch(filteredNotificationsProvider);
    final filter = ref.watch(notificationFilterProvider);
    final unread = ref.watch(unreadCountProvider);

    return Scaffold(
      appBar: TogaAppBar(
        title: 'Notifications',
        showBack: true,
        showNotificationBell: false,
        actions: [
          if (unread > 0)
            TextButton(
              onPressed: () {
                if (state.data != null) {
                  for (final n in state.data!.where((n) => !n.isRead)) {
                    ref
                        .read(notificationsProvider.notifier)
                        .markAsRead(n.id);
                  }
                }
              },
              child: Text(
                'Mark all read',
                style: AppTextStyles.caption
                    .copyWith(color: AppColors.accent),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          _FilterBar(currentFilter: filter),
          Expanded(
            child: state.isLoading
                ? const LoadingWidget(
                    message: 'Loading notifications...')
                : state.hasError
                    ? AppErrorWidget(
                        message: state.error!,
                        onRetry: () => ref
                            .read(notificationsProvider.notifier)
                            .fetch(),
                      )
                    : filtered.isEmpty
                        ? const EmptyStateWidget(
                            icon: Icons.notifications_off_outlined,
                            title: 'No notifications',
                            subtitle:
                                'You\'re all caught up! Check back later.',
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.all(20),
                            itemCount: filtered.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) =>
                                _NotificationCard(
                                    notification: filtered[index]),
                          ),
          ),
        ],
      ),
    );
  }
}

// ── Filter Bar ────────────────────────────────────────────────────────────────
class _FilterBar extends ConsumerWidget {
  final String currentFilter;
  const _FilterBar({required this.currentFilter});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: Row(
        children: ['All', 'Unread'].map((f) {
          final isSelected = currentFilter == f;
          return GestureDetector(
            onTap: () =>
                ref.read(notificationFilterProvider.notifier).state =
                    f,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(
                  horizontal: 18, vertical: 8),
              decoration: BoxDecoration(
                color:
                    isSelected ? AppColors.accent : AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected
                      ? AppColors.accent
                      : AppColors.divider,
                ),
              ),
              child: Text(
                f,
                style: AppTextStyles.caption.copyWith(
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.textSecondary,
                  fontWeight: isSelected
                      ? FontWeight.w700
                      : FontWeight.w400,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ── Notification Card ─────────────────────────────────────────────────────────
class _NotificationCard extends ConsumerWidget {
  final NotificationItem notification;
  const _NotificationCard({required this.notification});

  Color get _typeColor {
    switch (notification.type) {
      case NotificationType.flightReminder:
        return AppColors.accentGold;
      case NotificationType.studyReminder:
        return AppColors.info;
      case NotificationType.ftoUpdate:
        return AppColors.accent;
      case NotificationType.instructorFeedback:
        return AppColors.success;
      case NotificationType.syncUpdate:
        return AppColors.textSecondary;
    }
  }

  IconData get _typeIcon {
    switch (notification.type) {
      case NotificationType.flightReminder:
        return Icons.flight_rounded;
      case NotificationType.studyReminder:
        return Icons.menu_book_rounded;
      case NotificationType.ftoUpdate:
        return Icons.business_rounded;
      case NotificationType.instructorFeedback:
        return Icons.school_rounded;
      case NotificationType.syncUpdate:
        return Icons.cloud_done_rounded;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () {
        if (!notification.isRead) {
          ref
              .read(notificationsProvider.notifier)
              .markAsRead(notification.id);
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: notification.isRead
              ? Theme.of(context).cardTheme.color
              : _typeColor.withOpacity(0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: notification.isRead
                ? AppColors.divider
                : _typeColor.withOpacity(0.3),
            width: notification.isRead ? 1 : 1.5,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: _typeColor.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(_typeIcon, color: _typeColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          style: AppTextStyles.subtitle.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: notification.isRead
                                ? FontWeight.w500
                                : FontWeight.w700,
                          ),
                        ),
                      ),
                      if (!notification.isRead)
                        Container(
                          width: 8,
                          height: 8,
                          margin: const EdgeInsets.only(left: 8),
                          decoration: BoxDecoration(
                            color: _typeColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    notification.message,
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: _typeColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          notification.type.label,
                          style: AppTextStyles.badge
                              .copyWith(color: _typeColor),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        AppDateUtils.timeAgo(notification.time),
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}