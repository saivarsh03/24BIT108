import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:greenora/app/app.dart';

import 'helpers/test_pump.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('GREENORA app renders home shell with 5 tabs', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: GreenoraApp(),
      ),
    );
    await pumpFrames(tester);

    expect(find.text('Welcome to GREENORA'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Explore'), findsWidgets);
    expect(find.text('Community'), findsWidgets);
    expect(find.text('Learn'), findsWidgets);
    expect(find.text('Profile'), findsOneWidget);
  });
}
