import 'package:material_ui/material_ui.dart';

import 'app_assets.dart';

/// Metadata for a curated royalty-free gardening photograph with local fallback.
class GardenPhoto {
  const GardenPhoto({
    required this.id,
    required this.category,
    required this.title,
    required this.caption,
    required this.assetPath,
    required this.networkUrl,
    required this.fallbackIcon,
    this.source = 'Wikimedia Commons (Royalty-Free / CC)',
  });

  final String id;
  final String category;
  final String title;
  final String caption;
  final String assetPath;
  final String networkUrl;
  final IconData fallbackIcon;
  final String source;
}

/// Verified royalty-free photography covering all 7 core gardening categories.
/// Each entry pairs a cached Wikimedia Commons URL with an identical local asset
/// so images load offline and recover cleanly if the network is unavailable.
abstract final class GardenPhotos {
  static const GardenPhoto vegetables = GardenPhoto(
    id: 'vegetables',
    category: 'Vegetables',
    title: 'Heirloom Harvest',
    caption: 'Colorful fresh-picked peppers in a rustic woven basket.',
    assetPath: AppAssets.vegetablesPhoto,
    networkUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/63/A_woven_basket_filled_with_an_assortment_of_colorful_vegetables.jpg/960px-A_woven_basket_filled_with_an_assortment_of_colorful_vegetables.jpg',
    fallbackIcon: Icons.eco_outlined,
  );

  static const GardenPhoto flowers = GardenPhoto(
    id: 'flowers',
    category: 'Flowers',
    title: 'Sunlit Lavender Slope',
    caption: 'Blooming purple lavender paired with golden meadow grasses.',
    assetPath: AppAssets.flowersPhoto,
    networkUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8a/Campo_de_lavanda.jpg/960px-Campo_de_lavanda.jpg',
    fallbackIcon: Icons.local_florist_outlined,
  );

  static const GardenPhoto organicGarden = GardenPhoto(
    id: 'organic_garden',
    category: 'Organic Gardens',
    title: 'Raised Kitchen Beds',
    caption: 'Wooden raised organic vegetable beds with garden fencing.',
    assetPath: AppAssets.organicGardenPhoto,
    networkUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/06/Jardin_potager_001.JPG/960px-Jardin_potager_001.JPG',
    fallbackIcon: Icons.park_outlined,
  );

  static const GardenPhoto composting = GardenPhoto(
    id: 'composting',
    category: 'Composting',
    title: 'Walled Garden Compost',
    caption: 'Layered organic leaves, stems, and greens turning into rich soil.',
    assetPath: AppAssets.compostingPhoto,
    networkUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/7c/Copped_Hall_kitchen_walled_garden%2C_compost_bin%2C_Essex%2C_England_1.jpg/960px-Copped_Hall_kitchen_walled_garden%2C_compost_bin%2C_Essex%2C_England_1.jpg',
    fallbackIcon: Icons.recycling_rounded,
  );

  static const GardenPhoto planting = GardenPhoto(
    id: 'planting',
    category: 'Planting',
    title: 'Seedling Potting Trays',
    caption: 'Healthy young green seedlings ready for transplanting.',
    assetPath: AppAssets.plantingPhoto,
    networkUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/59/2013-07-06-garten-09_%289475397543%29.jpg/960px-2013-07-06-garten-09_%289475397543%29.jpg',
    fallbackIcon: Icons.spa_outlined,
  );

  static const GardenPhoto watering = GardenPhoto(
    id: 'watering',
    category: 'Watering',
    title: 'Morning Watering Ritual',
    caption: 'Tending sunlit growing beds with a classic garden watering can.',
    assetPath: AppAssets.wateringPhoto,
    networkUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/da/Woman_with_watering_can%2C_Dent_de_Man.jpg/960px-Woman_with_watering_can%2C_Dent_de_Man.jpg',
    fallbackIcon: Icons.water_drop_outlined,
  );

  static const GardenPhoto community = GardenPhoto(
    id: 'community',
    category: 'Community',
    title: 'Neighborhood Garden Plot',
    caption: 'Shared planters and raised beds maintained by local growers.',
    assetPath: AppAssets.communityPhoto,
    networkUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/20/Community_Gardens_Asheville.jpg/960px-Community_Gardens_Asheville.jpg',
    fallbackIcon: Icons.groups_outlined,
  );

  static const List<GardenPhoto> all = [
    vegetables,
    flowers,
    organicGarden,
    composting,
    planting,
    watering,
    community,
  ];
}
