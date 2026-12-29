/// Core application-wide constants for GREENORA.
abstract final class AppConstants {
  static const String appName = 'GREENORA';
  static const String appTagline = 'Warm botanical living, thoughtfully curated.';
  static const String appVersion = '1.0.0';

  // Layout spacing tokens
  static const double spaceXs = 4;
  static const double spaceSm = 8;
  static const double spaceMd = 16;
  static const double spaceLg = 24;
  static const double spaceXl = 32;

  // Border radius tokens
  static const double radiusSm = 10;
  static const double radiusMd = 16;
  static const double radiusLg = 24;
  static const double radiusPill = 999;

  // Animation durations
  static const Duration fastDuration = Duration(milliseconds: 200);
  static const Duration defaultDuration = Duration(milliseconds: 320);
}
