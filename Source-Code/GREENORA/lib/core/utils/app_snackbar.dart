import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';

/// Semantic Snackbar types for consistent user feedback across GREENORA.
enum SnackTone {
  info,
  success,
  error,
}

/// Helper displaying consistent floating Material 3 SnackBars with icons.
abstract final class AppSnackBar {
  static void show(
    BuildContext context,
    String message, {
    SnackTone tone = SnackTone.info,
    Duration duration = const Duration(seconds: 3),
  }) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;

    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    final palette = theme.extension<GreenoraPalette>();

    final iconData = switch (tone) {
      SnackTone.success => Icons.check_circle_rounded,
      SnackTone.error => Icons.error_outline_rounded,
      SnackTone.info => Icons.info_outline_rounded,
    };

    final iconColor = switch (tone) {
      SnackTone.success =>
        isLight ? AppColors.dustyPeach : AppColors.successLight,
      SnackTone.error => AppColors.errorDark,
      SnackTone.info => isLight ? AppColors.dustyPeach : palette?.terracottaAccent ?? AppColors.terracotta,
    };

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: duration,
          content: Row(
            children: [
              Icon(iconData, size: 20, color: iconColor),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: Text(message)),
            ],
          ),
        ),
      );
  }
}
