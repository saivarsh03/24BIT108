import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import 'app_routes.dart';

/// Root router configuration. Feature routes will be wired here after approval.
final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.setup,
  routes: [
    GoRoute(
      path: AppRoutes.setup,
      name: 'setup',
      builder: (context, state) => const _SetupPlaceholderPage(),
    ),
  ],
);

/// Minimal bootstrap placeholder verifying theme, typography, and routing.
class _SetupPlaceholderPage extends StatelessWidget {
  const _SetupPlaceholderPage();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.spaceLg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppColors.dustyPeachLight,
                    borderRadius: BorderRadius.circular(AppConstants.radiusLg),
                  ),
                  child: const Icon(
                    Icons.eco_outlined,
                    size: 36,
                    color: AppColors.terracotta,
                  ),
                ),
                const SizedBox(height: AppConstants.spaceLg),
                Text(
                  AppConstants.appName,
                  style: textTheme.displaySmall,
                ),
                const SizedBox(height: AppConstants.spaceSm),
                Text(
                  AppConstants.appTagline,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyLarge,
                ),
                const SizedBox(height: AppConstants.spaceLg),
                const _PalettePreviewRow(),
                const SizedBox(height: AppConstants.spaceLg),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.spaceMd,
                    vertical: AppConstants.spaceSm,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.mutedPlumLight,
                    borderRadius: BorderRadius.circular(AppConstants.radiusPill),
                  ),
                  child: Text(
                    'Project setup ready — awaiting feature implementation approval',
                    textAlign: TextAlign.center,
                    style: textTheme.labelMedium?.copyWith(
                      color: AppColors.mutedPlum,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PalettePreviewRow extends StatelessWidget {
  const _PalettePreviewRow();

  static const List<Color> _swatches = [
    AppColors.terracotta,
    AppColors.dustyPeach,
    AppColors.warmCreamDeep,
    AppColors.mutedPlum,
    AppColors.darkCocoa,
    AppColors.white,
  ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppConstants.spaceSm,
      runSpacing: AppConstants.spaceSm,
      alignment: WrapAlignment.center,
      children: [
        for (final color in _swatches)
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border),
            ),
          ),
      ],
    );
  }
}
