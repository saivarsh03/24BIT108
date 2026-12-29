import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/media/greenora_image.dart';
import '../../../models/gardening_event.dart';
import '../../../providers/events_provider.dart';
import '../widgets/event_card.dart';

/// Activities & Events screen separating Upcoming and Completed events.
class EventsScreen extends ConsumerWidget {
  const EventsScreen({super.key});

  void _showEventDetails(
    BuildContext context,
    WidgetRef ref,
    GardeningEvent event,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _EventDetailSheet(event: event),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final events = ref.watch(gardeningEventsProvider);
    final rsvpIds = ref.watch(rsvpEventIdsProvider);

    final upcoming = events.where((e) => !e.isCompleted).toList();
    final completed = events.where((e) => e.isCompleted).toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          centerTitle: false,
          title: Text('Activities & Events', style: theme.textTheme.headlineSmall),
          bottom: TabBar(
            tabs: [
              Tab(text: 'Upcoming (${upcoming.length})'),
              Tab(text: 'Completed (${completed.length})'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _EventListTab(
              events: upcoming,
              rsvpIds: rsvpIds,
              emptyMessage: 'No upcoming events scheduled right now.',
              onToggleRsvp: (id) =>
                  ref.read(rsvpEventIdsProvider.notifier).toggle(id),
              onTapEvent: (e) => _showEventDetails(context, ref, e),
            ),
            _EventListTab(
              events: completed,
              rsvpIds: rsvpIds,
              emptyMessage: 'Completed gardening events will appear here.',
              onToggleRsvp: (id) =>
                  ref.read(rsvpEventIdsProvider.notifier).toggle(id),
              onTapEvent: (e) => _showEventDetails(context, ref, e),
            ),
          ],
        ),
      ),
    );
  }
}

class _EventListTab extends StatelessWidget {
  const _EventListTab({
    required this.events,
    required this.rsvpIds,
    required this.emptyMessage,
    required this.onToggleRsvp,
    required this.onTapEvent,
  });

  final List<GardeningEvent> events;
  final Set<String> rsvpIds;
  final String emptyMessage;
  final ValueChanged<String> onToggleRsvp;
  final ValueChanged<GardeningEvent> onTapEvent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (events.isEmpty) {
      return Center(
        child: Padding(
          padding: AppSpacing.screenPadding,
          child: Text(emptyMessage, style: theme.textTheme.bodyMedium),
        ),
      );
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 960),
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth >= 700) {
              const spacing = AppSpacing.lg;
              final cardWidth =
                  (constraints.maxWidth - AppSpacing.lg * 2 - spacing) / 2;
              return SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    for (final event in events)
                      SizedBox(
                        width: cardWidth,
                        child: EventCard(
                          event: event,
                          isJoined: rsvpIds.contains(event.id),
                          onToggleRsvp: () => onToggleRsvp(event.id),
                          onTap: () => onTapEvent(event),
                        ),
                      ),
                  ],
                ),
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: events.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: AppSpacing.lg),
              itemBuilder: (context, index) {
                final event = events[index];
                return EventCard(
                  event: event,
                  isJoined: rsvpIds.contains(event.id),
                  onToggleRsvp: () => onToggleRsvp(event.id),
                  onTap: () => onTapEvent(event),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _EventDetailSheet extends ConsumerWidget {
  const _EventDetailSheet({required this.event});

  final GardeningEvent event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final palette = theme.extension<GreenoraPalette>()!;
    final isJoined = ref.watch(rsvpEventIdsProvider).contains(event.id);

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: AppSpacing.cardRadius,
              child: GreenoraImage(
                networkUrl: event.photo.networkUrl,
                fallbackAsset: event.photo.assetPath,
                fallbackIcon: event.photo.fallbackIcon,
                height: 180,
                width: double.infinity,
                semanticLabel: event.title,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                Chip(label: Text(event.category)),
                if (event.isCompleted)
                  Chip(
                    backgroundColor: palette.plumContainer,
                    label: const Text('Completed'),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(event.title, style: theme.textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.sm),
            Text(
              '${event.dateLabel} · ${event.timeRange}',
              style: theme.textTheme.titleSmall?.copyWith(
                color: palette.terracottaAccent,
              ),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(event.location, style: theme.textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              'Hosted by ${event.hostName}',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(event.description, style: theme.textTheme.bodyLarge),
            const SizedBox(height: AppSpacing.xl),
            if (!event.isCompleted)
              isJoined
                  ? OutlinedButton.icon(
                      onPressed: () => ref
                          .read(rsvpEventIdsProvider.notifier)
                          .toggle(event.id),
                      icon: const Icon(Icons.check_circle_outline_rounded),
                      label: const Text('Cancel RSVP'),
                    )
                  : ElevatedButton.icon(
                      onPressed: () => ref
                          .read(rsvpEventIdsProvider.notifier)
                          .toggle(event.id),
                      icon: const Icon(Icons.event_available_rounded),
                      label: const Text('Reserve Spot'),
                    )
            else
              OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close'),
              ),
          ],
        ),
      ),
    );
  }
}
