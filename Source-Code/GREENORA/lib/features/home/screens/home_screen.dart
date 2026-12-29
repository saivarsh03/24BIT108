import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/constants/garden_photos.dart';
import '../../../core/theme/theme.dart';
import '../../../providers/notifications_provider.dart';
import '../../../providers/theme_provider.dart';
import '../widgets/announcements_section.dart';
import '../widgets/featured_gardens_section.dart';
import '../widgets/gardening_hero_card.dart';
import '../widgets/home_quick_actions.dart';
import '../widgets/home_section_header.dart';
import '../widgets/home_stats_grid.dart';
import '../widgets/upcoming_events_section.dart';

/// Responsive Home Dashboard with hero banner, search, stats, quick actions,
/// featured gardens, upcoming events, and announcements.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _rsvpIds = {'evt_1'};
  final Set<String> _dismissedAnnouncementIds = {};

  static const List<DashboardStat> _stats = [
    DashboardStat(
      label: 'Active Plants',
      value: '18',
      trend: '+3 mo',
      icon: Icons.eco_outlined,
    ),
    DashboardStat(
      label: 'Care Streak',
      value: '12d',
      trend: 'Best!',
      icon: Icons.water_drop_outlined,
      usePlum: true,
    ),
    DashboardStat(
      label: 'Gardens Saved',
      value: '9',
      trend: '+2 wk',
      icon: Icons.yard_outlined,
    ),
    DashboardStat(
      label: 'Events Joined',
      value: '4',
      trend: '1 next',
      icon: Icons.event_available_outlined,
      usePlum: true,
    ),
  ];

  static const List<FeaturedGarden> _gardens = [
    FeaturedGarden(
      id: 'g_1',
      title: 'Clay & Sage Courtyard',
      location: 'Westside Conservatory · 1.4 km',
      tag: 'Organic',
      rating: 4.9,
      photo: GardenPhotos.organicGarden,
    ),
    FeaturedGarden(
      id: 'g_2',
      title: 'Plum Blossom Rooftop',
      location: 'Arts District · 2.8 km',
      tag: 'Flowers',
      rating: 4.8,
      photo: GardenPhotos.flowers,
    ),
    FeaturedGarden(
      id: 'g_3',
      title: 'Sunlit Terracotta Atrium',
      location: 'Riverfront Market · 3.6 km',
      tag: 'Community',
      rating: 4.7,
      photo: GardenPhotos.community,
    ),
  ];

  static const List<GardenEvent> _events = [
    GardenEvent(
      id: 'evt_1',
      title: 'Terracotta Repotting Circle',
      month: 'May',
      day: '18',
      timeAndPlace: '10:00 AM · Westside Conservatory',
      spotsLeft: 6,
    ),
    GardenEvent(
      id: 'evt_2',
      title: 'Morning Herb & Cutting Swap',
      month: 'May',
      day: '24',
      timeAndPlace: '9:30 AM · Riverfront Patio',
      spotsLeft: 11,
    ),
    GardenEvent(
      id: 'evt_3',
      title: 'Soil Blending for Tropicals',
      month: 'Jun',
      day: '02',
      timeAndPlace: '4:00 PM · GREENORA Studio',
      spotsLeft: 4,
    ),
  ];

  static const List<HomeAnnouncement> _announcements = [
    HomeAnnouncement(
      id: 'ann_1',
      badge: 'Seasonal Note',
      title: 'Warm-weather watering shift',
      message:
          'Longer daylight hours mean terracotta pots dry faster—check top soil every 4–5 days.',
      icon: Icons.wb_sunny_outlined,
      isPlum: true,
    ),
    HomeAnnouncement(
      id: 'ann_2',
      badge: 'New Drop',
      title: 'Hand-thrown peach planters',
      message:
          'A limited batch of breathable clay planters is now open for weekend studio pickup.',
      icon: Icons.campaign_outlined,
      isPlum: false,
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleRsvp(String eventId) {
    setState(() {
      if (_rsvpIds.contains(eventId)) {
        _rsvpIds.remove(eventId);
      } else {
        _rsvpIds.add(eventId);
      }
    });
  }

  void _dismissAnnouncement(String id) {
    setState(() => _dismissedAnnouncementIds.add(id));
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<GreenoraPalette>()!;
    final isDark = theme.brightness == Brightness.dark;
    final query = _searchController.text.trim().toLowerCase();

    final visibleGardens = query.isEmpty
        ? _gardens
        : _gardens
            .where(
              (g) =>
                  g.title.toLowerCase().contains(query) ||
                  g.location.toLowerCase().contains(query) ||
                  g.tag.toLowerCase().contains(query),
            )
            .toList();

    final visibleEvents = query.isEmpty
        ? _events
        : _events
            .where(
              (e) =>
                  e.title.toLowerCase().contains(query) ||
                  e.timeAndPlace.toLowerCase().contains(query),
            )
            .toList();

    final visibleAnnouncements = _announcements
        .where((a) => !_dismissedAnnouncementIds.contains(a.id))
        .where(
          (a) =>
              query.isEmpty ||
              a.title.toLowerCase().contains(query) ||
              a.message.toLowerCase().contains(query),
        )
        .toList();

    final quickActions = [
      QuickActionItem(
        label: 'Explore',
        icon: Icons.explore_outlined,
        isHighlighted: true,
        onTap: () => context.go(AppRoutes.explore),
      ),
      QuickActionItem(
        label: 'Map',
        icon: Icons.map_outlined,
        onTap: () => context.push(AppRoutes.gardensMap),
      ),
      QuickActionItem(
        label: 'Learn',
        icon: Icons.menu_book_outlined,
        onTap: () => context.go(AppRoutes.learn),
      ),
      QuickActionItem(
        label: 'Community',
        icon: Icons.groups_outlined,
        onTap: () => context.go(AppRoutes.community),
      ),
    ];

    final hasNoResults = query.isNotEmpty &&
        visibleGardens.isEmpty &&
        visibleEvents.isEmpty &&
        visibleAnnouncements.isEmpty;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1080),
            child: ListView(
              key: const PageStorageKey<String>('home_scroll'),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.xxl,
              ),
              children: [
                // Welcome message & header actions
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Good morning, Gardener',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: palette.terracottaAccent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            'Welcome to GREENORA',
                            style: theme.textTheme.headlineLarge,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Search all',
                      onPressed: () => context.push(AppRoutes.search),
                      icon: const Icon(Icons.search_rounded),
                    ),
                    IconButton(
                      tooltip: isDark
                          ? 'Switch to light theme'
                          : 'Switch to dark theme',
                      onPressed: () => ref
                          .read(themeModeProvider.notifier)
                          .toggle(theme.brightness),
                      icon: Icon(
                        isDark
                            ? Icons.light_mode_outlined
                            : Icons.dark_mode_outlined,
                      ),
                    ),
                    Builder(
                      builder: (context) {
                        final unread =
                            ref.watch(unreadNotificationCountProvider);
                        return IconButton(
                          tooltip: 'Notifications',
                          onPressed: () =>
                              context.push(AppRoutes.notifications),
                          icon: Badge(
                            isLabelVisible: unread > 0,
                            label: Text('$unread'),
                            backgroundColor: theme.colorScheme.primary,
                            child:
                                const Icon(Icons.notifications_none_rounded),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),

                // Search bar
                TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search gardens, events, or studio updates',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: query.isNotEmpty
                        ? IconButton(
                            tooltip: 'Clear search',
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                            icon: const Icon(Icons.close_rounded),
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                if (query.isEmpty) ...[
                  // Gardening hero image banner
                  GardeningHeroCard(
                    onExploreTap: () => context.go(AppRoutes.explore),
                  ),
                  const SizedBox(height: AppSpacing.xxl),

                  // Quick actions
                  const HomeSectionHeader(title: 'Quick Actions'),
                  const SizedBox(height: AppSpacing.md),
                  HomeQuickActions(actions: quickActions),
                  const SizedBox(height: AppSpacing.xxl),

                  // Statistics
                  HomeSectionHeader(
                    title: 'Garden Snapshot',
                    actionLabel: 'My Progress',
                    onActionTap: () => context.push(AppRoutes.myProgress),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const HomeStatsGrid(stats: _stats),
                  const SizedBox(height: AppSpacing.xxl),
                ],

                if (hasNoResults)
                  Card(
                    child: Padding(
                      padding: AppSpacing.cardPadding,
                      child: Column(
                        children: [
                          Icon(
                            Icons.search_off_rounded,
                            size: AppSpacing.iconXl,
                            color: palette.terracottaAccent,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            'No dashboard matches for "$query"',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          TextButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                            child: const Text('Reset Search'),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Featured gardens
                if (visibleGardens.isNotEmpty) ...[
                  HomeSectionHeader(
                    title: 'Featured Gardens',
                    actionLabel: 'See all',
                    onActionTap: () => context.go(AppRoutes.explore),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  FeaturedGardensSection(
                    gardens: visibleGardens,
                    onGardenTap: (garden) =>
                        _showSnack('Opening ${garden.title}'),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                ],

                // Upcoming events
                if (visibleEvents.isNotEmpty) ...[
                  HomeSectionHeader(
                    title: 'Upcoming Events',
                    actionLabel: 'View all',
                    onActionTap: () => context.push(AppRoutes.events),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  UpcomingEventsSection(
                    events: visibleEvents,
                    rsvpIds: _rsvpIds,
                    onToggleRsvp: _toggleRsvp,
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                ],

                // Announcements
                if (visibleAnnouncements.isNotEmpty) ...[
                  const HomeSectionHeader(title: 'Announcements'),
                  const SizedBox(height: AppSpacing.md),
                  AnnouncementsSection(
                    announcements: visibleAnnouncements,
                    onDismiss: _dismissAnnouncement,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
