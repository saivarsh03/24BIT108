import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';

/// Data model for a seasonal update or community announcement.
class HomeAnnouncement {
  const HomeAnnouncement({
    required this.id,
    required this.badge,
    required this.title,
    required this.message,
    required this.icon,
    this.isPlum = true,
  });

  final String id;
  final String badge;
  final String title;
  final String message;
  final IconData icon;
  final bool isPlum;
}

/// Dismissible announcement cards highlighting studio & seasonal news.
class AnnouncementsSection extends StatelessWidget {
  const AnnouncementsSection({
    super.key,
    required this.announcements,
    required this.onDismiss,
  });

  final List<HomeAnnouncement> announcements;
  final ValueChanged<String> onDismiss;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<GreenoraPalette>()!;

    return Column(
      children: [
        for (var i = 0; i < announcements.length; i++) ...[
          Builder(
            builder: (context) {
              final item = announcements[i];
              return Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: item.isPlum
                      ? palette.plumContainer
                      : palette.peachContainer,
                  borderRadius: AppSpacing.cardRadius,
                  border: Border.all(color: palette.border),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerLowest
                            .withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                      ),
                      child: Icon(
                        item.icon,
                        size: AppSpacing.iconSm,
                        color: item.isPlum
                            ? theme.colorScheme.tertiary
                            : palette.terracottaAccent,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.badge.toUpperCase(),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: item.isPlum
                                  ? theme.colorScheme.tertiary
                                  : palette.terracottaAccent,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(item.title, style: theme.textTheme.titleMedium),
                          const SizedBox(height: AppSpacing.xs),
                          Text(item.message, style: theme.textTheme.bodyMedium),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Dismiss announcement',
                      visualDensity: VisualDensity.compact,
                      onPressed: () => onDismiss(item.id),
                      icon: const Icon(Icons.close_rounded, size: 18),
                    ),
                  ],
                ),
              );
            },
          ),
          if (i != announcements.length - 1)
            const SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }
}
