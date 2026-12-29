import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';
import '../../../models/gardening_event.dart';

/// Prompts the user to confirm registration for [event].
Future<bool> confirmEventRegistration(
  BuildContext context,
  GardeningEvent event,
) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) {
      final theme = Theme.of(context);
      final palette = theme.extension<GreenoraPalette>()!;

      return AlertDialog(
        title: const Text('Confirm Registration'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(event.title, style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            Text(
              '${event.dateLabel} · ${event.timeRange}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: palette.terracottaAccent,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(event.location, style: theme.textTheme.bodySmall),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Would you like to reserve your spot for this activity?',
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Not Now'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Confirm'),
          ),
        ],
      );
    },
  );

  return result == true;
}

/// Prompts the user to confirm canceling their registration for [event].
Future<bool> confirmEventCancellation(
  BuildContext context,
  GardeningEvent event,
) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Cancel Registration?'),
      content: Text(
        'Your reserved spot for "${event.title}" will be released so another grower can join.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Keep Spot'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Cancel Spot'),
        ),
      ],
    ),
  );

  return result == true;
}
