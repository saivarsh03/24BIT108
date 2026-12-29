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
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_pump.dart';

final Uint8List _avatarPngBytes = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
);

class _FakeAvatarPickerService implements ImagePickerService {
  const _FakeAvatarPickerService();

  @override
  Future<SelectedImageData?> pickFromGallery() async {
    return SelectedImageData(
      name: 'avatar.png',
      bytes: _avatarPngBytes,
    );
  }

  @override
  Future<SelectedImageData?> pickFromCamera() async => null;
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> openProfile(WidgetTester tester) async {
    appRouter.go(AppRoutes.profile);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          imagePickerServiceProvider.overrideWithValue(
            const _FakeAvatarPickerService(),
          ),
        ],
        child: const GreenoraApp(),
      ),
    );
    await pumpFrames(tester);
  }

  tearDown(() {
    appRouter.go(AppRoutes.home);
  });

  testWidgets('renders profile sections and history cleanly', (tester) async {
    await openProfile(tester);

    expect(find.text('GREENORA Member'), findsOneWidget);
    expect(find.text('Joined & Saved Gardens'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Learning History'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Learning History'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Activity History'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Activity History'), findsOneWidget);
  });

  testWidgets('edits profile details, selects photo, and persists locally',
      (tester) async {
    await openProfile(tester);

    await tester.tap(find.text('Edit Profile'));
    await pumpFrames(tester);

    // Select photo from gallery
    await tester.tap(find.text('Gallery'));
    await pumpFrames(tester);
    expect(find.text('Remove'), findsOneWidget);

    // Update name, location, email, bio
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full Name'),
      'Maya Lin',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Neighborhood / Location'),
      'Arts District',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email Address'),
      'maya@greenora.app',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Short Bio'),
      'Lavender grower and weekend composter.',
    );

    final saveButton = find.text('Save Profile');
    await tester.ensureVisible(saveButton);
    await pumpFrames(tester);
    await tester.tap(saveButton);
    await pumpFrames(tester);

    expect(find.text('Maya Lin'), findsOneWidget);
    expect(find.text('Arts District'), findsOneWidget);
    expect(find.text('maya@greenora.app'), findsOneWidget);

    // Simulate full app restart
    await tester.pumpWidget(const SizedBox.shrink());
    await openProfile(tester);

    expect(find.text('Maya Lin'), findsOneWidget);
    expect(find.text('Arts District'), findsOneWidget);
    expect(find.text('Lavender grower and weekend composter.'), findsOneWidget);
  });
}
