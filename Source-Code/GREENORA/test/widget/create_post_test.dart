import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:greenora/app/app.dart';
import 'package:greenora/app/router/app_router.dart';
import 'package:greenora/app/router/app_routes.dart';
import 'package:greenora/providers/image_picker_provider.dart';
import 'package:greenora/services/image_picker_service.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_pump.dart';

// Valid 1x1 transparent PNG bytes for Image.memory decoding in widget tests.
final Uint8List _samplePngBytes = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
);

class _FakeImagePickerService implements ImagePickerService {
  const _FakeImagePickerService();

  @override
  Future<SelectedImageData?> pickFromGallery() async {
    return SelectedImageData(
      name: 'balcony_herbs.png',
      bytes: _samplePngBytes,
    );
  }

  @override
  Future<SelectedImageData?> pickFromCamera() async {
    return SelectedImageData(
      name: 'camera_pot.png',
      bytes: _samplePngBytes,
    );
  }
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Future<void> openCreatePost(WidgetTester tester) async {
    appRouter.go(AppRoutes.community);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          imagePickerServiceProvider.overrideWithValue(
            const _FakeImagePickerService(),
          ),
        ],
        child: const GreenoraApp(),
      ),
    );
    await pumpFrames(tester);
    await tester.tap(find.text('New Post'));
    await pumpFrames(tester, duration: const Duration(milliseconds: 500));
  }

  tearDown(() {
    appRouter.go(AppRoutes.home);
  });

  testWidgets('validates required title and description fields',
      (tester) async {
    await openCreatePost(tester);

    await tester.tap(find.text('Publish Post'));
    await pumpFrames(tester);

    expect(find.text('Please enter a post title.'), findsOneWidget);
    expect(
      find.text('Please write a description for your post.'),
      findsOneWidget,
    );

    // Too short values
    await tester.enterText(
      find.widgetWithText(
        TextFormField,
        'e.g., Fresh basil harvest from the balcony',
      ),
      'Hi',
    );
    await tester.enterText(
      find.widgetWithText(
        TextFormField,
        'Share what you planted, learned, or harvested today...',
      ),
      'Short',
    );
    await tester.tap(find.text('Publish Post'));
    await pumpFrames(tester);

    expect(find.text('Title must be at least 3 characters.'), findsOneWidget);
    expect(
      find.text('Description must be at least 10 characters.'),
      findsOneWidget,
    );
  });

  testWidgets('picks device photo, previews it, removes it, and publishes post',
      (tester) async {
    await openCreatePost(tester);

    await tester.scrollUntilVisible(
      find.text('Choose from Gallery'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.drag(find.byType(ListView).first, const Offset(0, -180));
    await pumpFrames(tester);
    await tester.tap(find.text('Choose from Gallery'));
    await pumpFrames(tester);

    expect(find.text('balcony_herbs.png'), findsOneWidget);
    expect(find.byTooltip('Remove photo'), findsOneWidget);

    // Remove and re-pick via Camera
    await tester.ensureVisible(find.byTooltip('Remove photo'));
    await pumpFrames(tester);
    await tester.tap(find.byTooltip('Remove photo'));
    await pumpFrames(tester);
    expect(find.text('balcony_herbs.png'), findsNothing);

    await tester.ensureVisible(find.text('Take Photo'));
    await pumpFrames(tester);
    await tester.tap(find.text('Take Photo'));
    await pumpFrames(tester);
    expect(find.text('camera_pot.png'), findsOneWidget);

    // Scroll back up to fill title & description
    await tester.scrollUntilVisible(
      find.text('Post Title'),
      -250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(
      find.widgetWithText(
        TextFormField,
        'e.g., Fresh basil harvest from the balcony',
      ),
      'Morning Terracotta Herbs',
    );
    await tester.enterText(
      find.widgetWithText(
        TextFormField,
        'Share what you planted, learned, or harvested today...',
      ),
      'Freshly planted rosemary and thyme glowing in early sun.',
    );

    await tester.tap(find.text('Publish Post'));
    await pumpFrames(tester, duration: const Duration(milliseconds: 500));

    expect(find.text('Morning Terracotta Herbs'), findsOneWidget);
    expect(
      find.text('Freshly planted rosemary and thyme glowing in early sun.'),
      findsOneWidget,
    );
  });

  testWidgets('prompts before discarding unsaved draft on Cancel',
      (tester) async {
    await openCreatePost(tester);

    await tester.enterText(
      find.widgetWithText(
        TextFormField,
        'e.g., Fresh basil harvest from the balcony',
      ),
      'Draft Post',
    );
    await tester.tap(find.text('Cancel').first);
    await pumpFrames(tester);

    expect(find.text('Discard post?'), findsOneWidget);
    await tester.tap(find.text('Discard'));
    await pumpFrames(tester, duration: const Duration(milliseconds: 500));

    expect(find.text('Community'), findsWidgets);
    expect(find.text('Draft Post'), findsNothing);
  });
}
