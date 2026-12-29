import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/theme/theme.dart';
import '../../../models/app_notification.dart';
import '../../../providers/notifications_provider.dart';

/// In-app notification center for announcements, events, and reminders
/// with persistent read/unread status.
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  String _selectedFilter = 'All';

  static const List<String> _filters = [
    'All',
    'Unread',
    'Announcement',
    'Event',
    'Reminder',
  ];

  void _openNotification(AppNotification item) {
    ref.read(notificationsProvider.notifier).markRead(item.id);
    if (item.targetRoute == AppRoutes.community ||
        item.targetRoute == AppRoutes.learn ||
        item.targetRoute == AppRoutes.explore ||
        item.targetRoute == AppRoutes.home) {
      context.go(item.targetRoute);
    } else {
      context.push(item.targetRoute);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<GreenoraPalette>()!;
    final items = ref.watch(notificationsProvider);
    final unreadCount = ref.watch(unreadNotificationCountProvider);

    final filtered = items.where((item) {
      return switch (_selectedFilter) {
        'All' => true,
        'Unread' => !item.isRead,
        final label => item.category.label == label,
      };
    }).toList();

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Text(
          unreadCount > 0 ? 'Notifications ($unreadCount)' : 'Notifications',
          style: theme.textTheme.headlineSmall,
        ),
        actions: [
          if (unreadCount > 0)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.sm),
              child: TextButton(
                onPressed: () =>
                    ref.read(notificationsProvider.notifier).markAllRead(),
                child: const Text('Mark all read'),
              ),
            ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Column(
            children: [
              SizedBox(
                height: 52,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.xs,
                  ),
                  itemCount: _filters.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final filter = _filters[index];
                    return FilterChip(
                      label: Text(filter),
                      selected: _selectedFilter == filter,
                      onSelected: (_) =>
                          setState(() => _selectedFilter = filter),
                    );
                  },
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Padding(
                          padding: AppSpacing.screenPadding,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.notifications_none_rounded,
                                size: AppSpacing.huge,
                                color: palette.terracottaAccent,
                              ),
                              const SizedBox(height: AppSpacing.md),
                              Text(
                                _selectedFilter == 'Unread'
                                    ? 'You are all caught up!'
                                    : 'No notifications here',
                                style: theme.textTheme.titleLarge,
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                'Updates for events, reminders, and announcements appear here.',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.md),
                        itemBuilder: (context, index) {
                          final item = filtered[index];
                          final isPlum =
                              item.category == NotificationCategory.announcement;

                          return Card(
                            color: item.isRead
                                ? theme.cardTheme.color
                                : isPlum
                                    ? palette.plumContainer
                                    : palette.peachContainer,
                            shape: RoundedRectangleBorder(
                              borderRadius: AppSpacing.cardRadius,
                              side: BorderSide(
                                color: item.isRead
                                    ? palette.border
                                    : isPlum
                                        ? theme.colorScheme.tertiary
                                        : AppColors.terracotta,
                                width: item.isRead ? 1 : 1.2,
                              ),
                            ),
                            child: InkWell(
                              onTap: () => _openNotification(item),
                              child: Padding(
                                padding: const EdgeInsets.all(AppSpacing.lg),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: theme
                                            .colorScheme.surfaceContainerLowest
                                            .withValues(alpha: 0.85),
                                        borderRadius: BorderRadius.circular(
                                          AppSpacing.radiusSm,
                                        ),
                                      ),
                                      child: Icon(
                                        item.category.icon,
                                        size: 20,
                                        color: isPlum
                                            ? theme.colorScheme.tertiary
                                            : palette.terracottaAccent,
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.md),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Text(
                                                item.category.label
                                                    .toUpperCase(),
                                                style: theme
                                                    .textTheme.labelSmall
                                                    ?.copyWith(
                                                  color: isPlum
                                                      ? theme
                                                          .colorScheme.tertiary
                                                      : palette
                                                          .terracottaAccent,
                                                  fontWeight: FontWeight.w700,
                                                  letterSpacing: 0.5,
                                                ),
                                              ),
                                              const SizedBox(
                                                width: AppSpacing.sm,
                                              ),
                                              Text(
                                                item.timeLabel,
                                                style:
                                                    theme.textTheme.labelSmall,
                                              ),
                                              if (!item.isRead) ...[
                                                const SizedBox(
                                                  width: AppSpacing.xs,
                                                ),
                                                Container(
                                                  width: 8,
                                                  height: 8,
                                                  decoration:
                                                      const BoxDecoration(
                                                    color: AppColors.terracotta,
                                                    shape: BoxShape.circle,
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                          const SizedBox(height: AppSpacing.xxs),
                                          Text(
                                            item.title,
                                            style: theme.textTheme.titleMedium
                                                ?.copyWith(
                                              fontWeight: item.isRead
                                                  ? FontWeight.w500
                                                  : FontWeight.w700,
                                            ),
                                          ),
                                          const SizedBox(height: AppSpacing.xs),
                                          Text(
                                            item.body,
                                            style: theme.textTheme.bodyMedium,
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: item.isRead
                                          ? 'Mark as unread'
                                          : 'Mark as read',
                                      visualDensity: VisualDensity.compact,
                                      onPressed: () => ref
                                          .read(notificationsProvider.notifier)
                                          .toggleRead(item.id),
                                      icon: Icon(
                                        item.isRead
                                            ? Icons.mark_email_unread_outlined
                                            : Icons.done_rounded,
                                        size: 20,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
