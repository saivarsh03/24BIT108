import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/garden_photos.dart';
import '../models/learning_topic.dart';

/// Curated guides covering all 6 Learning Hub categories.
final learningTopicsProvider = Provider<List<LearningTopic>>((ref) {
  return const [
    LearningTopic(
      id: 'topic_first_pot',
      category: LearningCategory.beginner,
      title: 'Starting Your First Herb & Veg Pot',
      summary:
          'Choose the right container, breathable soil mix, and sunny spot so your very first seedlings thrive.',
      readMinutes: 4,
      difficulty: LearningDifficulty.beginner,
      photo: GardenPhotos.planting,
      sections: [
        LearningSection(
          heading: 'Pick a Breathable Container',
          content:
              'Terracotta pots allow excess moisture to evaporate through clay walls, reducing the risk of soggy roots for new growers.',
        ),
        LearningSection(
          heading: 'Start with Forgiving Varieties',
          content:
              'Basil, mint, cherry tomatoes, and leaf lettuce sprout reliably and give fast, rewarding harvests on balconies or patios.',
        ),
      ],
      checklistSteps: [
        'Choose a pot with a drainage hole and saucer',
        'Fill with airy potting mix leaving 1 inch below the rim',
        'Press seedlings gently and soak soil until water drains',
        'Place in bright morning light for 4–6 hours daily',
      ],
      proTip:
          'Label every tray with the planting date so you can easily track germination and growth milestones.',
    ),
    LearningTopic(
      id: 'topic_light_mapping',
      category: LearningCategory.beginner,
      title: 'Mapping Light Around Your Home',
      summary:
          'Understand bright, indirect, and low-light corners before placing indoor greens or balcony herbs.',
      readMinutes: 5,
      difficulty: LearningDifficulty.beginner,
      photo: GardenPhotos.vegetables,
      sections: [
        LearningSection(
          heading: 'Observe Shadows Twice a Day',
          content:
              'Sharp shadows at noon signal bright direct light; soft, diffused shadows signal gentle indirect light suited for most foliage.',
        ),
        LearningSection(
          heading: 'Rotate Weekly for Even Growth',
          content:
              'Plants naturally lean toward windows. Giving each pot a quarter-turn during watering keeps stems balanced and upright.',
        ),
      ],
      checklistSteps: [
        'Check sun angles at 9 AM, noon, and 4 PM',
        'Match sun-loving herbs to south or west exposures',
        'Group humidity-loving foliage together on trays',
      ],
      proTip:
          'A sheer curtain turns harsh afternoon rays into ideal filtered light for sensitive leaves.',
    ),
    LearningTopic(
      id: 'topic_raised_organic',
      category: LearningCategory.organic,
      title: 'Building Raised Organic Beds',
      summary:
          'Layer cardboard, compost, and living mulch to create chemical-free vegetable beds full of earthworms.',
      readMinutes: 7,
      difficulty: LearningDifficulty.allLevels,
      photo: GardenPhotos.organicGarden,
      sections: [
        LearningSection(
          heading: 'No-Dig Bed Preparation',
          content:
              'Laying wet brown cardboard over grass smothers weeds naturally while preserving delicate fungal networks underneath.',
        ),
        LearningSection(
          heading: 'Companion Planting',
          content:
              'Pair marigolds and basil near tomatoes and peppers to welcome pollinators and deter common pests without sprays.',
        ),
      ],
      checklistSteps: [
        'Clear large stones and level the bed frame',
        'Line the base with unbleached wet cardboard',
        'Top with 4–6 inches of finished compost and soil',
        'Tuck in fragrant flowers along the bed border',
      ],
      proTip:
          'Keep a narrow 24-inch walkway between beds so you never compact the living soil by stepping on it.',
    ),
    LearningTopic(
      id: 'topic_pollinator_borders',
      category: LearningCategory.organic,
      title: 'Welcoming Bees & Pollinators',
      summary:
          'Design sunlit floral strips with lavender and perennials that sustain local bees and boost crop yields.',
      readMinutes: 5,
      difficulty: LearningDifficulty.allLevels,
      photo: GardenPhotos.flowers,
      sections: [
        LearningSection(
          heading: 'Plant in Generous Drifts',
          content:
              'Cluster at least three to five identical blooms together so pollinators spot nectar patches quickly from above.',
        ),
        LearningSection(
          heading: 'Avoid Broad-Spectrum Sprays',
          content:
              'Even gentle sprays harm beneficial insects when blooms are open. Hand-pick pests or rinse foliage early in the morning.',
        ),
      ],
      checklistSteps: [
        'Choose native blooms covering spring through autumn',
        'Set out a shallow pebble dish with fresh water',
        'Leave a small patch of mulch for resting habitat',
      ],
      proTip:
          'Purple and dusty peach blooms are among the easiest hues for bees to locate in golden light.',
    ),
    LearningTopic(
      id: 'topic_compost_basics',
      category: LearningCategory.composting,
      title: 'Home Composting Without Odors',
      summary:
          'Balance crisp brown leaves with moist green kitchen scraps for rich, earthy humus in weeks.',
      readMinutes: 6,
      difficulty: LearningDifficulty.beginner,
      photo: GardenPhotos.composting,
      sections: [
        LearningSection(
          heading: 'The 3:1 Brown-to-Green Ratio',
          content:
              'Layer three parts carbon-rich browns (dry leaves, shredded paper, twigs) for every one part nitrogen-rich greens (veggie peels, coffee grounds).',
        ),
        LearningSection(
          heading: 'Air & Moisture Balance',
          content:
              'A healthy pile feels like a wrung-out sponge. Turning it weekly with a fork brings in oxygen and prevents sour smells.',
        ),
      ],
      checklistSteps: [
        'Chop large scraps into bite-sized pieces',
        'Bury fresh kitchen greens beneath dry leaves',
        'Turn the outer edges toward the warm center weekly',
        'Harvest dark, crumbly compost when it smells earthy',
      ],
      proTip:
          'Keep a dry bag of autumn leaves beside your bin so you can top off every fresh bucket of kitchen scraps.',
    ),
    LearningTopic(
      id: 'topic_watering_rituals',
      category: LearningCategory.waterManagement,
      title: 'Watering Without Guesswork',
      summary:
          'Read soil moisture, seasonal drying cues, and root-zone soaking methods to conserve every drop.',
      readMinutes: 4,
      difficulty: LearningDifficulty.beginner,
      photo: GardenPhotos.watering,
      sections: [
        LearningSection(
          heading: 'Soak Deeply, Less Frequently',
          content:
              'Slow deep watering encourages sturdy downward roots, whereas light daily sprinkles leave roots shallow and heat-sensitive.',
        ),
        LearningSection(
          heading: 'Morning Is Best',
          content:
              'Watering before 9 AM reduces evaporation and lets droplets evaporate off leaves before evening cool sets in.',
        ),
      ],
      checklistSteps: [
        'Test top 2 inches of soil with a finger or skewer',
        'Aim the spout at the soil surface, not foliage',
        'Capture roof rainwater in a covered barrel',
        'Mulch exposed soil to lock in cool moisture',
      ],
      proTip:
          'Listen to terracotta pots: a dry clay pot gives a hollow ring when gently tapped, while a damp one sounds dull.',
    ),
    LearningTopic(
      id: 'topic_seasonal_plant_care',
      category: LearningCategory.plantCare,
      title: 'Pruning, Feeding & Leaf Health',
      summary:
          'Spot early nutrient cues, snip spent blooms cleanly, and refresh tired roots for lush multi-season growth.',
      readMinutes: 6,
      difficulty: LearningDifficulty.intermediate,
      photo: GardenPhotos.flowers,
      sections: [
        LearningSection(
          heading: 'Read the Leaves First',
          content:
              'Yellowing lower leaves often signal overwatering or aging, while crispy brown tips typically point to dry indoor air or salt buildup.',
        ),
        LearningSection(
          heading: 'Clean Cuts Encourage Branching',
          content:
              'Pinch herb tips just above a leaf node with sterilized snips to prompt two new shoots and fuller, bushier plants.',
        ),
      ],
      checklistSteps: [
        'Wipe pruning blades with rubbing alcohol before cutting',
        'Remove faded flowers to redirect energy to buds',
        'Top-dress potted plants with worm castings each spring',
      ],
      proTip:
          'Pause heavy fertilizer during winter rest months so roots stay relaxed and salt-free.',
    ),
    LearningTopic(
      id: 'topic_sustainable_community',
      category: LearningCategory.sustainable,
      title: 'Zero-Waste & Seed-Saving Habits',
      summary:
          'Save heirloom seeds, swap extra cuttings with neighbors, and reuse durable clay vessels season after season.',
      readMinutes: 5,
      difficulty: LearningDifficulty.allLevels,
      photo: GardenPhotos.community,
      sections: [
        LearningSection(
          heading: 'Close the Loop Locally',
          content:
              'Trade spare pots, seedlings, and homemade compost at neighborhood swap days to dramatically cut plastic packaging.',
        ),
        LearningSection(
          heading: 'Store Seeds Cool & Dry',
          content:
              'Paper envelopes tucked inside a glass jar in a dark cupboard keep heirloom tomato, pepper, and flower seeds viable for years.',
        ),
      ],
      checklistSteps: [
        'Collect dry seeds from your healthiest open-pollinated plants',
        'Air-dry thoroughly on a ceramic plate for 5–7 days',
        'Label variety, harvest month, and growing notes',
        'Bring extras to your next community garden swap',
      ],
      proTip:
          'Reuse broken terracotta shards at the bottom of deep planters to prevent soil wash-out while improving drainage.',
    ),
  ];
});

/// Tracks bookmarked learning topic IDs across Learn Hub & Topic Details.
class BookmarkedTopicsNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => {};

  void toggle(String topicId) {
    if (state.contains(topicId)) {
      state = {...state}..remove(topicId);
    } else {
      state = {...state, topicId};
    }
  }
}

final bookmarkedTopicIdsProvider =
    NotifierProvider<BookmarkedTopicsNotifier, Set<String>>(
  BookmarkedTopicsNotifier.new,
);

/// Tracks completed/read learning topic IDs for Care Library progress.
class CompletedTopicsNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => {};

  void toggle(String topicId) {
    if (state.contains(topicId)) {
      state = {...state}..remove(topicId);
    } else {
      state = {...state, topicId};
    }
  }
}

final completedTopicIdsProvider =
    NotifierProvider<CompletedTopicsNotifier, Set<String>>(
  CompletedTopicsNotifier.new,
);
