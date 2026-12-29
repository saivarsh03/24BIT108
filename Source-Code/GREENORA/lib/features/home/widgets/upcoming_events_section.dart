import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';

/// Data model for an upcoming workshop or botanical meetup.
class GardenEvent {
  const GardenEvent({
    required this.id,
    required this.title,
    required this.month,
    required this.day,
    required this.timeAndPlace,
    required this.spotsLeft,
  });

  final String id;
  final String title;
  final String month;
  final String day;
  final String timeAndPlace;
  final int spotsLeft;
}

/// Upcoming events list with date badges and interactive RSVP toggle.
class UpcomingEventsSection extends StatelessWidget {
  const UpcomingEventsSection({
    super.key,
    required this.events,
    required this.rsvpIds,
    required this.onToggleRsvp,
  });

  final List<GardenEvent> events;
  final Set<String> rsvpIds;
  final ValueChanged<String> onToggleRsvp;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<GreenoraPalette>()!;

    return Column(
      children: [
        for (var i = 0; i < events.length; i++) ...[
          Builder(
            builder: (context) {
              final event = events[i];
              final isJoined = rsvpIds.contains(event.id);
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    children: [
                      Container(
                        width: 56,
                        height: 60,
                        decoration: BoxDecoration(
                          color: isJoined
                              ? palette.plumContainer
                              : palette.peachContainer,
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusMd),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              event.month.toUpperCase(),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: isJoined
                                    ? theme.colorScheme.tertiary
                                    : palette.terracottaAccent,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              event.day,
                              style: theme.textTheme.titleLarge,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              event.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: AppSpacing.xxs),
                            Text(
                              event.timeAndPlace,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall,
                            ),
                            const SizedBox(height: AppSpacing.xxs),
                            Text(
                              isJoined
                                  ? 'Seat reserved'
                                  : '${event.spotsLeft} spots left',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: isJoined
                                    ? palette.success
                                    : palette.terracottaAccent,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      isJoined
                          ? OutlinedButton(
                              onPressed: () => onToggleRsvp(event.id),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(0, 38),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.md,
                                ),
                              ),
                              child: const Text('Joined'),
                            )
                          : ElevatedButton(
                              onPressed: () => onToggleRsvp(event.id),
                              style: ElevatedButton.styleFrom(
                                minimumSize: const Size(0, 38),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.md,
                                ),
                              ),
                              child: const Text('RSVP'),
                            ),
                    ],
                  ),
                ),
              );
            },
          ),
          if (i != events.length - 1) const SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }
}
