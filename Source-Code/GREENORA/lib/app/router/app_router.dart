import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/theme.dart';
import '../../providers/theme_provider.dart';
import 'app_routes.dart';

/// Root router configuration. Feature routes will be wired in Milestone 3.
final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.setup,
  routes: [
    GoRoute(
      path: AppRoutes.setup,
      name: 'setup',
      builder: (context, state) => const _ThemePreviewPage(),
    ),
  ],
);

/// Temporary bootstrap screen demonstrating GREENORA Material 3 light & dark themes.
class _ThemePreviewPage extends ConsumerWidget {
  const _ThemePreviewPage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final palette = theme.extension<GreenoraPalette>()!;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        actions: [
          IconButton(
            tooltip: isDark ? 'Switch to light theme' : 'Switch to dark theme',
            onPressed: () =>
                ref.read(themeModeProvider.notifier).toggle(theme.brightness),
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppSpacing.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpacing.md),
              Center(
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: palette.peachContainer,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  ),
                  child: Icon(
                    Icons.eco_outlined,
                    size: AppSpacing.iconXl,
                    color: palette.terracottaAccent,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                AppConstants.appName,
                textAlign: TextAlign.center,
                style: theme.textTheme.displaySmall,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                AppConstants.appTagline,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.xxl),
              Card(
                child: Padding(
                  padding: AppSpacing.cardPadding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Brand Palette', style: theme.textTheme.titleMedium),
                      const SizedBox(height: AppSpacing.md),
                      const _PalettePreviewRow(),
                      const SizedBox(height: AppSpacing.lg),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: [
                          const Chip(label: Text('Terracotta')),
                          Chip(
                            backgroundColor: palette.plumContainer,
                            label: const Text('Muted Plum'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              ElevatedButton.icon(
                onPressed: () =>
                    ref.read(themeModeProvider.notifier).toggle(theme.brightness),
                icon: Icon(
                  isDark ? Icons.wb_sunny_outlined : Icons.nights_stay_outlined,
                ),
                label: Text(
                  isDark ? 'Preview Light Theme' : 'Preview Dark Theme',
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.local_florist_outlined),
                label: const Text('Material 3 Ready'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PalettePreviewRow extends StatelessWidget {
  const _PalettePreviewRow();

  static const List<({String label, Color color})> _swatches = [
    (label: 'Terracotta', color: AppColors.terracotta),
    (label: 'Peach', color: AppColors.dustyPeach),
    (label: 'Cream', color: AppColors.warmCream),
    (label: 'Plum', color: AppColors.mutedPlum),
    (label: 'Cocoa', color: AppColors.darkCocoa),
    (label: 'White', color: AppColors.white),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<GreenoraPalette>()!;

    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.md,
      children: [
        for (final swatch in _swatches)
          SizedBox(
            width: 56,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: swatch.color,
                    shape: BoxShape.circle,
                    border: Border.all(color: palette.border),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  swatch.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall,
                ),
              ],
            ),
          ),
      ],
    );
  }
}
