import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/media/greenora_image.dart';
import '../../../models/gardening_event.dart';
import '../../../providers/events_provider.dart';
import '../widgets/event_card.dart';
import '../widgets/event_confirmation_dialogs.dart';

/// Activities & Events screen separating Upcoming, Registered, and Completed
/// gardening events with confirmation dialogs and local persistence.
class EventsScreen extends ConsumerWidget {
  const EventsScreen({super.key});

  Future<void> _handleToggleRegistration(
    BuildContext context,
    WidgetRef ref,
    GardeningEvent event,
  ) async {
    final isRegistered = ref.read(rsvpEventIdsProvider).contains(event.id);
    if (isRegistered) {
      final confirmed = await confirmEventCancellation(context, event);
      if (!confirmed || !context.mounted) return;
      ref.read(rsvpEventIdsProvider.notifier).cancel(event.id);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Cancelled registration for ${event.title}.')),
        );
    } else {
      final confirmed = await confirmEventRegistration(context, event);
      if (!confirmed || !context.mounted) return;
      ref.read(rsvpEventIdsProvider.notifier).register(event.id);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Registered for ${event.title}!')),
        );
    }
  }

  void _showEventDetails(
    BuildContext context,
    WidgetRef ref,
    GardeningEvent event,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => _EventDetailSheet(
        event: event,
        onToggleRegistration: () =>
            _handleToggleRegistration(sheetContext, ref, event),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final events = ref.watch(gardeningEventsProvider);
    final registeredIds = ref.watch(rsvpEventIdsProvider);

    final upcoming = events.where((e) => !e.isCompleted).toList();
    final registered =
        upcoming.where((e) => registeredIds.contains(e.id)).toList();
    final completed = events.where((e) => e.isCompleted).toList();

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          centerTitle: false,
          title:
              Text('Activities & Events', style: theme.textTheme.headlineSmall),
          bottom: TabBar(
            tabs: [
              Tab(text: 'Upcoming (${upcoming.length})'),
              Tab(text: 'Registered (${registered.length})'),
              Tab(text: 'Completed (${completed.length})'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _EventListTab(
              events: upcoming,
              registeredIds: registeredIds,
              emptyIcon: Icons.event_available_outlined,
              emptyTitle: 'No upcoming events',
              emptyMessage: 'Check back soon for new workshops and swaps.',
              onToggleRsvp: (e) => _handleToggleRegistration(context, ref, e),
              onTapEvent: (e) => _showEventDetails(context, ref, e),
            ),
            _EventListTab(
              events: registered,
              registeredIds: registeredIds,
              emptyIcon: Icons.bookmark_border_rounded,
              emptyTitle: 'No registered events yet',
              emptyMessage:
                  'Tap Register on any upcoming activity to reserve your spot.',
              onToggleRsvp: (e) => _handleToggleRegistration(context, ref, e),
              onTapEvent: (e) => _showEventDetails(context, ref, e),
            ),
            _EventListTab(
              events: completed,
              registeredIds: registeredIds,
              emptyIcon: Icons.history_rounded,
              emptyTitle: 'No completed events',
              emptyMessage: 'Past gardening activities will appear here.',
              onToggleRsvp: (e) => _handleToggleRegistration(context, ref, e),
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
    required this.registeredIds,
    required this.emptyIcon,
    required this.emptyTitle,
    required this.emptyMessage,
    required this.onToggleRsvp,
    required this.onTapEvent,
  });

  final List<GardeningEvent> events;
  final Set<String> registeredIds;
  final IconData emptyIcon;
  final String emptyTitle;
  final String emptyMessage;
  final ValueChanged<GardeningEvent> onToggleRsvp;
  final ValueChanged<GardeningEvent> onTapEvent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<GreenoraPalette>()!;

    if (events.isEmpty) {
      return Center(
        child: Padding(
          padding: AppSpacing.screenPadding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                emptyIcon,
                size: AppSpacing.huge,
                color: palette.terracottaAccent,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(emptyTitle, style: theme.textTheme.titleLarge),
              const SizedBox(height: AppSpacing.xs),
              Text(
                emptyMessage,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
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
                          isJoined: registeredIds.contains(event.id),
                          onToggleRsvp: () => onToggleRsvp(event),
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
                  isJoined: registeredIds.contains(event.id),
                  onToggleRsvp: () => onToggleRsvp(event),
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
  const _EventDetailSheet({
    required this.event,
    required this.onToggleRegistration,
  });

  final GardeningEvent event;
  final VoidCallback onToggleRegistration;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final palette = theme.extension<GreenoraPalette>()!;
    final isRegistered = ref.watch(rsvpEventIdsProvider).contains(event.id);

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
                  )
                else if (isRegistered)
                  Chip(
                    backgroundColor: palette.plumContainer,
                    label: const Text('Registered'),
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
              isRegistered
                  ? OutlinedButton.icon(
                      onPressed: onToggleRegistration,
                      icon: const Icon(Icons.event_busy_outlined),
                      label: const Text('Cancel Registration'),
                    )
                  : ElevatedButton.icon(
                      onPressed: onToggleRegistration,
                      icon: const Icon(Icons.event_available_rounded),
                      label: const Text('Register Spot'),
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
