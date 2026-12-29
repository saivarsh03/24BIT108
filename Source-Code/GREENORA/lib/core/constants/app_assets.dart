/// Centralized asset paths for images, icons, fonts, and local seed data.
abstract final class AppAssets {
  static const String imagesDir = 'assets/images';
  static const String brandingDir = 'assets/images/branding';
  static const String gardeningDir = 'assets/images/gardening';
  static const String onboardingDir = 'assets/images/onboarding';
  static const String plantsDir = 'assets/images/plants';
  static const String nurseriesDir = 'assets/images/nurseries';
  static const String iconsDir = 'assets/icons';
  static const String fontsDir = 'assets/fonts';
  static const String dataDir = 'assets/data';

  // Branding & hero images
  static const String homeHeroImage = '$brandingDir/home_hero.jpg';

  // Gardening category photography
  static const String vegetablesPhoto = '$gardeningDir/vegetables.jpg';
  static const String flowersPhoto = '$gardeningDir/flowers.jpg';
  static const String organicGardenPhoto = '$gardeningDir/organic_garden.jpg';
  static const String compostingPhoto = '$gardeningDir/composting.jpg';
  static const String plantingPhoto = '$gardeningDir/planting.jpg';
  static const String wateringPhoto = '$gardeningDir/watering.jpg';
  static const String communityPhoto = '$gardeningDir/community.jpg';

  // Seed data files (populated during Milestone 2)
  static const String plantsData = '$dataDir/plants.json';
  static const String categoriesData = '$dataDir/categories.json';
  static const String nurseriesData = '$dataDir/nurseries.json';
  static const String careTipsData = '$dataDir/care_tips.json';
}
