import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Custom theme extension exposing GREENORA semantic surface and status colors.
@immutable
class GreenoraPalette extends ThemeExtension<GreenoraPalette> {
  const GreenoraPalette({
    required this.terracottaAccent,
    required this.peachContainer,
    required this.plumContainer,
    required this.creamSurface,
    required this.border,
    required this.success,
    required this.warning,
  });

  final Color terracottaAccent;
  final Color peachContainer;
  final Color plumContainer;
  final Color creamSurface;
  final Color border;
  final Color success;
  final Color warning;

  static const GreenoraPalette light = GreenoraPalette(
    terracottaAccent: AppColors.terracottaDark,
    peachContainer: AppColors.dustyPeachLight,
    plumContainer: AppColors.mutedPlumLight,
    creamSurface: AppColors.warmCreamDeep,
    border: AppColors.borderLight,
    success: AppColors.successLight,
    warning: AppColors.warningLight,
  );

  static const GreenoraPalette dark = GreenoraPalette(
    terracottaAccent: AppColors.terracotta,
    peachContainer: AppColors.darkTerracottaContainer,
    plumContainer: AppColors.darkPlumContainer,
    creamSurface: AppColors.darkSurfaceElevated,
    border: AppColors.borderDark,
    success: AppColors.successDark,
    warning: AppColors.warningDark,
  );

  @override
  GreenoraPalette copyWith({
    Color? terracottaAccent,
    Color? peachContainer,
    Color? plumContainer,
    Color? creamSurface,
    Color? border,
    Color? success,
    Color? warning,
  }) {
    return GreenoraPalette(
      terracottaAccent: terracottaAccent ?? this.terracottaAccent,
      peachContainer: peachContainer ?? this.peachContainer,
      plumContainer: plumContainer ?? this.plumContainer,
      creamSurface: creamSurface ?? this.creamSurface,
      border: border ?? this.border,
      success: success ?? this.success,
      warning: warning ?? this.warning,
    );
  }

  @override
  GreenoraPalette lerp(ThemeExtension<GreenoraPalette>? other, double t) {
    if (other is! GreenoraPalette) return this;
    return GreenoraPalette(
      terracottaAccent: Color.lerp(terracottaAccent, other.terracottaAccent, t)!,
      peachContainer: Color.lerp(peachContainer, other.peachContainer, t)!,
      plumContainer: Color.lerp(plumContainer, other.plumContainer, t)!,
      creamSurface: Color.lerp(creamSurface, other.creamSurface, t)!,
      border: Color.lerp(border, other.border, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
    );
  }
}
