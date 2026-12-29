import 'package:material_ui/material_ui.dart';

/// Consistent spacing, border radius, and icon sizing tokens for GREENORA.
abstract final class AppSpacing {
  // Spacing scale (4pt grid)
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
  static const double huge = 48;

  // Common EdgeInsets presets
  static const EdgeInsets screenPadding = EdgeInsets.symmetric(
    horizontal: lg,
    vertical: md,
  );
  static const EdgeInsets cardPadding = EdgeInsets.all(lg);
  static const EdgeInsets sectionPadding = EdgeInsets.symmetric(vertical: xxl);
  static const EdgeInsets buttonPadding = EdgeInsets.symmetric(
    horizontal: xxl,
    vertical: 14,
  );

  // Border radius scale
  static const double radiusXs = 6;
  static const double radiusSm = 10;
  static const double radiusMd = 16;
  static const double radiusLg = 22;
  static const double radiusXl = 28;
  static const double radiusPill = 999;

  // Reusable BorderRadius objects
  static final BorderRadius cardRadius = BorderRadius.circular(radiusLg);
  static final BorderRadius inputRadius = BorderRadius.circular(radiusMd);
  static final BorderRadius chipRadius = BorderRadius.circular(radiusPill);
  static const BorderRadius sheetRadius = BorderRadius.vertical(
    top: Radius.circular(radiusXl),
  );

  // Icon sizes
  static const double iconSm = 18;
  static const double iconMd = 22;
  static const double iconLg = 26;
  static const double iconXl = 36;

  // Interactive control heights
  static const double buttonHeight = 52;
  static const double touchTarget = 48;
}
