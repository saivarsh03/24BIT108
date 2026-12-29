import 'package:material_ui/material_ui.dart';

/// Brand and semantic color tokens for GREENORA.
///
/// Core palette:
/// - Terracotta: `#C8795B`
/// - Dusty Peach: `#E8C9B5`
/// - Warm Cream: `#F7F0E6`
/// - Muted Plum: `#766477`
/// - Dark Cocoa: `#493B36`
/// - White: `#FFFFFF`
abstract final class AppColors {
  // Core brand palette (exact requested values)
  static const Color terracotta = Color(0xFFC8795B);
  static const Color dustyPeach = Color(0xFFE8C9B5);
  static const Color warmCream = Color(0xFFF7F0E6);
  static const Color mutedPlum = Color(0xFF766477);
  static const Color darkCocoa = Color(0xFF493B36);
  static const Color white = Color(0xFFFFFFFF);

  // Light tonal refinements
  static const Color terracottaDark = Color(0xFFA75B3F);
  static const Color terracottaLight = Color(0xFFF3DDD3);
  static const Color dustyPeachLight = Color(0xFFF4E4D8);
  static const Color warmCreamDeep = Color(0xFFEDE2D3);
  static const Color mutedPlumLight = Color(0xFFEAE4EA);
  static const Color darkCocoaSoft = Color(0xFF6F5F59);
  static const Color borderLight = Color(0xFFE3D6C8);

  // Dark tonal refinements (warm espresso base harmonized with Dark Cocoa)
  static const Color darkBackground = Color(0xFF231B18);
  static const Color darkSurface = Color(0xFF2E2521);
  static const Color darkSurfaceElevated = Color(0xFF392E29);
  static const Color darkSurfaceHighest = Color(0xFF443731);
  static const Color darkPlum = Color(0xFFA18EA3);
  static const Color darkPlumContainer = Color(0xFF463A47);
  static const Color darkTerracottaContainer = Color(0xFF563428);
  static const Color darkTextSecondary = Color(0xFFD2C3B8);
  static const Color borderDark = Color(0xFF53453E);

  // Semantic feedback colors
  static const Color successLight = Color(0xFF567558);
  static const Color successDark = Color(0xFF8FB591);
  static const Color warningLight = Color(0xFFC48640);
  static const Color warningDark = Color(0xFFE5AE6C);
  static const Color errorLight = Color(0xFFB3473B);
  static const Color errorDark = Color(0xFFE88A7E);
}
