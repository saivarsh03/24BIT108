/// Centralized asset paths for images, icons, fonts, and local seed data.
abstract final class AppAssets {
  static const String imagesDir = 'assets/images';
  static const String brandingDir = 'assets/images/branding';
  static const String onboardingDir = 'assets/images/onboarding';
  static const String plantsDir = 'assets/images/plants';
  static const String nurseriesDir = 'assets/images/nurseries';
  static const String iconsDir = 'assets/icons';
  static const String fontsDir = 'assets/fonts';
  static const String dataDir = 'assets/data';

  // Branding & hero images
  static const String homeHeroImage = '$brandingDir/home_hero.jpg';

  // Seed data files (populated during Milestone 2)
  static const String plantsData = '$dataDir/plants.json';
  static const String categoriesData = '$dataDir/categories.json';
  static const String nurseriesData = '$dataDir/nurseries.json';
  static const String careTipsData = '$dataDir/care_tips.json';
}
