import 'package:material_ui/material_ui.dart';

import '../core/constants/garden_photos.dart';

/// All 6 core learning categories in the GREENORA Learning Hub.
enum LearningCategory {
  beginner(
    label: 'Beginner Gardening',
    description: 'Essential tools, light basics, and confident first plantings.',
    icon: Icons.spa_outlined,
    photo: GardenPhotos.planting,
  ),
  organic(
    label: 'Organic Gardening',
    description: 'Chemical-free beds, companion crops, and pollinator care.',
    icon: Icons.eco_outlined,
    photo: GardenPhotos.organicGarden,
  ),
  composting(
    label: 'Composting',
    description: 'Turn leaves and kitchen greens into dark, living soil.',
    icon: Icons.recycling_rounded,
    photo: GardenPhotos.composting,
  ),
  plantCare(
    label: 'Plant Care',
    description: 'Potting, pruning, humidity, and seasonal troubleshooting.',
    icon: Icons.local_florist_outlined,
    photo: GardenPhotos.flowers,
  ),
  waterManagement(
    label: 'Water Management',
    description: 'Smart schedules, rainwater harvesting, and root-zone soaking.',
    icon: Icons.water_drop_outlined,
    photo: GardenPhotos.watering,
  ),
  sustainable(
    label: 'Sustainable Gardening',
    description: 'Zero-waste setups, native species, and shared community plots.',
    icon: Icons.public_outlined,
    photo: GardenPhotos.community,
  );

  const LearningCategory({
    required this.label,
    required this.description,
    required this.icon,
    required this.photo,
  });

  final String label;
  final String description;
  final IconData icon;
  final GardenPhoto photo;
}

/// Skill level badge for a learning guide.
enum LearningDifficulty {
  beginner('Beginner'),
  intermediate('Intermediate'),
  allLevels('All Levels');

  const LearningDifficulty(this.label);
  final String label;
}

/// Single structured section inside a [LearningTopic].
class LearningSection {
  const LearningSection({
    required this.heading,
    required this.content,
  });

  final String heading;
  final String content;
}

/// Immutable guide/lesson displayed inside the Learning Hub.
class LearningTopic {
  const LearningTopic({
    required this.id,
    required this.category,
    required this.title,
    required this.summary,
    required this.readMinutes,
    required this.difficulty,
    required this.photo,
    required this.sections,
    required this.checklistSteps,
    required this.proTip,
  });

  final String id;
  final LearningCategory category;
  final String title;
  final String summary;
  final int readMinutes;
  final LearningDifficulty difficulty;
  final GardenPhoto photo;
  final List<LearningSection> sections;
  final List<String> checklistSteps;
  final String proTip;
}
