import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/core/constants/garden_photos.dart';
import 'package:greenora/core/theme/theme.dart';
import 'package:greenora/core/widgets/media/greenora_image.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('GardenPhotos catalog', () {
    test('covers all 7 requested gardening categories with valid URLs and files',
        () {
      expect(GardenPhotos.all.length, 7);

      final categories = GardenPhotos.all.map((p) => p.category).toSet();
      expect(
        categories,
        containsAll({
          'Vegetables',
          'Flowers',
          'Organic Gardens',
          'Composting',
          'Planting',
          'Watering',
          'Community',
        }),
      );

      for (final photo in GardenPhotos.all) {
        final uri = Uri.tryParse(photo.networkUrl);
        expect(uri, isNotNull);
        expect(uri!.scheme, 'https');
        expect(
          File(photo.assetPath).existsSync(),
          isTrue,
          reason: 'Missing local fallback asset: ${photo.assetPath}',
        );
      }
    });
  });

  group('GreenoraImage', () {
    testWidgets('renders botanical fallback icon when asset is missing',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: GreenoraImage(
              assetPath: 'assets/images/does_not_exist.jpg',
              fallbackIcon: Icons.local_florist_outlined,
              width: 120,
              height: 120,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.local_florist_outlined), findsOneWidget);
    });

    testWidgets('renders loading placeholder for cached network image',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: GreenoraImage(
              networkUrl: GardenPhotos.vegetables.networkUrl,
              fallbackAsset: GardenPhotos.vegetables.assetPath,
              width: 160,
              height: 120,
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });
  });
}
