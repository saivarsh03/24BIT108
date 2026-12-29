import 'package:material_ui/material_ui.dart';

/// Brand color tokens for GREENORA:
/// Terracotta, Dusty Peach, Warm Cream, Muted Plum, Dark Cocoa, and White.
abstract final class AppColors {
  // Primary brand palette
  static const Color terracotta = Color(0xFFC86D51);
  static const Color terracottaDark = Color(0xFFA85339);
  static const Color dustyPeach = Color(0xFFE8B4A0);
  static const Color dustyPeachLight = Color(0xFFF4D9CE);
  static const Color warmCream = Color(0xFFFBF5EE);
  static const Color warmCreamDeep = Color(0xFFF3E9DD);
  static const Color mutedPlum = Color(0xFF7D5A6E);
  static const Color mutedPlumLight = Color(0xFFEFE6EB);
  static const Color darkCocoa = Color(0xFF3B261F);
  static const Color darkCocoaSoft = Color(0xFF6B534B);
  static const Color white = Color(0xFFFFFFFF);

  // Neutral borders & semantic colors
  static const Color border = Color(0xFFE5D8CC);
  static const Color error = Color(0xFFB5483A);
  static const Color success = Color(0xFF5D7A5E);
  static const Color warning = Color(0xFFC98A42);
}
