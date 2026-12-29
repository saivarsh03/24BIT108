import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';

/// Data model for a dashboard quick action shortcut.
class QuickActionItem {
  const QuickActionItem({
    required this.label,
    required this.icon,
    required this.onTap,
    this.isHighlighted = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool isHighlighted;
}

/// Responsive row/grid of rounded quick action buttons.
class HomeQuickActions extends StatelessWidget {
  const HomeQuickActions({
    super.key,
    required this.actions,
  });

  final List<QuickActionItem> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<GreenoraPalette>()!;

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 600 ? actions.length : 4;
        const spacing = AppSpacing.sm;
        final tileWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: AppSpacing.md,
          children: [
            for (final action in actions)
              SizedBox(
                width: tileWidth,
                child: InkWell(
                  onTap: action.onTap,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.xs,
                      horizontal: AppSpacing.xxs,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            color: action.isHighlighted
                                ? theme.colorScheme.primary
                                : theme.cardTheme.color,
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusMd),
                            border: action.isHighlighted
                                ? null
                                : Border.all(color: palette.border),
                          ),
                          child: Icon(
                            action.icon,
                            color: action.isHighlighted
                                ? theme.colorScheme.onPrimary
                                : palette.terracottaAccent,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          action.label,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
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
