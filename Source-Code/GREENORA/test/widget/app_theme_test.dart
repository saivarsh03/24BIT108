import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:greenora/app/app.dart';
import 'package:greenora/core/theme/theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('AppColors & AppTheme', () {
    test('defines exact requested brand hex values', () {
      expect(AppColors.terracotta, const Color(0xFFC8795B));
      expect(AppColors.dustyPeach, const Color(0xFFE8C9B5));
      expect(AppColors.warmCream, const Color(0xFFF7F0E6));
      expect(AppColors.mutedPlum, const Color(0xFF766477));
      expect(AppColors.darkCocoa, const Color(0xFF493B36));
      expect(AppColors.white, const Color(0xFFFFFFFF));
    });

    test('configures Material 3 light theme properly', () {
      final light = AppTheme.light;
      expect(light.useMaterial3, isTrue);
      expect(light.brightness, Brightness.light);
      expect(light.scaffoldBackgroundColor, AppColors.warmCream);
      expect(light.colorScheme.primary, AppColors.terracotta);
      expect(light.colorScheme.secondary, AppColors.dustyPeach);
      expect(light.colorScheme.tertiary, AppColors.mutedPlum);
      expect(light.colorScheme.onSurface, AppColors.darkCocoa);
      expect(light.cardTheme.color, AppColors.white);
      expect(light.extension<GreenoraPalette>(), isNotNull);
    });

    test('configures Material 3 dark theme properly', () {
      final dark = AppTheme.dark;
      expect(dark.useMaterial3, isTrue);
      expect(dark.brightness, Brightness.dark);
      expect(dark.scaffoldBackgroundColor, AppColors.darkBackground);
      expect(dark.colorScheme.primary, AppColors.terracotta);
      expect(dark.colorScheme.secondary, AppColors.dustyPeach);
      expect(dark.colorScheme.onSurface, AppColors.warmCream);
      expect(dark.extension<GreenoraPalette>(), isNotNull);
    });

    testWidgets('toggles live between light and dark themes', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(child: GreenoraApp()),
      );
      await tester.pumpAndSettle();

      // Default system brightness in test runner is light.
      expect(find.text('Preview Dark Theme'), findsOneWidget);

      await tester.tap(find.text('Preview Dark Theme'));
      await tester.pumpAndSettle();

      expect(find.text('Preview Light Theme'), findsOneWidget);
      final materialApp =
          tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(materialApp.themeMode, ThemeMode.dark);
    });
  });
}
