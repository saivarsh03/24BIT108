import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';

/// Data model for a compact dashboard metric tile.
class DashboardStat {
  const DashboardStat({
    required this.label,
    required this.value,
    required this.trend,
    required this.icon,
    this.usePlum = false,
  });

  final String label;
  final String value;
  final String trend;
  final IconData icon;
  final bool usePlum;
}

/// Responsive statistics grid (2 columns on phone, 4 on tablet/desktop).
class HomeStatsGrid extends StatelessWidget {
  const HomeStatsGrid({
    super.key,
    required this.stats,
  });

  final List<DashboardStat> stats;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<GreenoraPalette>()!;

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth >= 600 ? 4 : 2;
        const spacing = AppSpacing.md;
        final itemWidth =
            (constraints.maxWidth - spacing * (crossAxisCount - 1)) /
                crossAxisCount;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final stat in stats)
              SizedBox(
                width: itemWidth,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: stat.usePlum
                                    ? palette.plumContainer
                                    : palette.peachContainer,
                                borderRadius:
                                    BorderRadius.circular(AppSpacing.radiusSm),
                              ),
                              child: Icon(
                                stat.icon,
                                size: AppSpacing.iconSm,
                                color: stat.usePlum
                                    ? theme.colorScheme.tertiary
                                    : palette.terracottaAccent,
                              ),
                            ),
                            Text(
                              stat.trend,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: palette.success,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          stat.value,
                          style: theme.textTheme.headlineMedium,
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          stat.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
