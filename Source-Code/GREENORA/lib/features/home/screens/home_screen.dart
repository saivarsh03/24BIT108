import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/theme.dart';
import '../../../providers/theme_provider.dart';

/// Primary Home tab screen welcoming users to GREENORA.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedMood = 0;

  static const List<String> _moods = [
    'Morning Mist',
    'Sunlit Corner',
    'Low Light',
    'Terracotta Pots',
  ];

  static const List<({String title, String subtitle, IconData icon})>
      _featuredPicks = [
    (
      title: 'Calathea Medallion',
      subtitle: 'Indirect light · Water every 5 days',
      icon: Icons.spa_outlined,
    ),
    (
      title: 'Terracotta Fluted Planter',
      subtitle: 'Breathable clay · Hand-finished rim',
      icon: Icons.yard_outlined,
    ),
    (
      title: 'Olive Tree Mini',
      subtitle: 'Bright window · Mediterranean calm',
      icon: Icons.park_outlined,
    ),
    (
      title: 'String of Pearls',
      subtitle: 'Trailing accent · Dry soil loving',
      icon: Icons.eco_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<GreenoraPalette>()!;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Text(
          AppConstants.appName,
          style: theme.textTheme.headlineMedium,
        ),
        actions: [
          IconButton(
            tooltip: isDark ? 'Switch to light theme' : 'Switch to dark theme',
            onPressed: () =>
                ref.read(themeModeProvider.notifier).toggle(theme.brightness),
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
          ),
          IconButton(
            tooltip: 'Notifications',
            onPressed: () {},
            icon: const Icon(Icons.notifications_none_rounded),
          ),
        ],
      ),
      body: ListView(
        key: const PageStorageKey<String>('home_scroll'),
        padding: AppSpacing.screenPadding,
        children: [
          _WelcomeBanner(
            palette: palette,
            textTheme: theme.textTheme,
            colorScheme: theme.colorScheme,
          ),
          const SizedBox(height: AppSpacing.xxl),
          Text('Browse by Mood', style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var i = 0; i < _moods.length; i++) ...[
                  ChoiceChip(
                    label: Text(_moods[i]),
                    selected: _selectedMood == i,
                    onSelected: (_) => setState(() => _selectedMood = i),
                  ),
                  if (i != _moods.length - 1)
                    const SizedBox(width: AppSpacing.sm),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          Text('Daily Botanical Picks', style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          for (final pick in _featuredPicks) ...[
            Card(
              child: ListTile(
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: palette.peachContainer,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                  child: Icon(pick.icon, color: palette.terracottaAccent),
                ),
                title: Text(pick.title),
                subtitle: Text(pick.subtitle),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () {},
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        ],
      ),
    );
  }
}

class _WelcomeBanner extends StatelessWidget {
  const _WelcomeBanner({
    required this.palette,
    required this.textTheme,
    required this.colorScheme,
  });

  final GreenoraPalette palette;
  final TextTheme textTheme;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: palette.peachContainer,
        borderRadius: AppSpacing.cardRadius,
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: palette.plumContainer,
              borderRadius: AppSpacing.chipRadius,
            ),
            child: Text(
              'Seasonal Ritual',
              style: textTheme.labelSmall?.copyWith(
                color: colorScheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Warm botanical living, thoughtfully curated.',
            style: textTheme.headlineMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Track watering days, discover hardy indoor greens, and connect with local growers.',
            style: textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
