import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';

/// Custom-painted radial ring showing overall GREENORA progress percentage.
class OverallProgressRing extends StatelessWidget {
  const OverallProgressRing({
    super.key,
    required this.progress,
    required this.levelLabel,
  });

  final double progress;
  final String levelLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<GreenoraPalette>()!;
    final clamped = progress.clamp(0.0, 1.0);
    final percent = (clamped * 100).round();

    return SizedBox(
      width: 118,
      height: 118,
      child: CustomPaint(
        painter: _RingPainter(
          progress: clamped,
          trackColor: palette.peachContainer,
          activeColor:
              clamped >= 1.0 ? palette.success : theme.colorScheme.primary,
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$percent%',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                levelLabel,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: palette.terracottaAccent,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.trackColor,
    required this.activeColor,
  });

  final double progress;
  final Color trackColor;
  final Color activeColor;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 11.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final activePaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        activePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.activeColor != activeColor;
  }
}

/// Rounded weekly activity bar chart built with pure Flutter layout widgets.
class WeeklyActivityBarChart extends StatelessWidget {
  const WeeklyActivityBarChart({
    super.key,
    required this.dailyMinutes,
  });

  /// Ordered Mon..Sun list of activity minutes.
  final List<int> dailyMinutes;

  static const List<String> _days = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<GreenoraPalette>()!;
    final maxVal = dailyMinutes.fold<int>(1, math.max);
    final totalMinutes = dailyMinutes.fold<int>(0, (a, b) => a + b);

    return Card(
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Weekly Activity',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xxs,
                  ),
                  decoration: BoxDecoration(
                    color: palette.plumContainer,
                    borderRadius: AppSpacing.chipRadius,
                  ),
                  child: Text(
                    '$totalMinutes min',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.tertiary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              height: 128,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < _days.length; i++) ...[
                    Expanded(
                      child: Builder(
                        builder: (context) {
                          final value = i < dailyMinutes.length
                              ? dailyMinutes[i]
                              : 0;
                          final isPeak = value == maxVal && value > 0;
                          final heightFactor = (value / maxVal).clamp(0.08, 1.0);
                          return Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(
                                '${value}m',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontSize: 10,
                                  color: isPeak
                                      ? theme.colorScheme.tertiary
                                      : theme.colorScheme.onSurfaceVariant,
                                  fontWeight: isPeak
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Container(
                                height: 82 * heightFactor,
                                width: 22,
                                decoration: BoxDecoration(
                                  color: isPeak
                                      ? theme.colorScheme.tertiary
                                      : value == 0
                                          ? palette.peachContainer
                                          : theme.colorScheme.primary,
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.radiusPill,
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                _days[i],
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontWeight: isPeak
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Horizontal category completion breakdown bars.
class ProgressBreakdownCard extends StatelessWidget {
  const ProgressBreakdownCard({
    super.key,
    required this.items,
  });

  final List<({String label, int done, int total, Color color})> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<GreenoraPalette>()!;

    return Card(
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Goal Breakdown', style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.md),
            for (var i = 0; i < items.length; i++) ...[
              Builder(
                builder: (context) {
                  final item = items[i];
                  final ratio = item.total == 0
                      ? 0.0
                      : (item.done / item.total).clamp(0.0, 1.0);
                  final pct = (ratio * 100).round();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            '${item.done}/${item.total} · $pct%',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurface,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      ClipRRect(
                        borderRadius: AppSpacing.chipRadius,
                        child: LinearProgressIndicator(
                          value: ratio,
                          minHeight: 8,
                          backgroundColor: palette.creamSurface,
                          color: item.color,
                        ),
                      ),
                    ],
                  );
                },
              ),
              if (i != items.length - 1) const SizedBox(height: AppSpacing.md),
            ],
          ],
        ),
      ),
    );
  }
}
