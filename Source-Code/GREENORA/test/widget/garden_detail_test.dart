import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:greenora/app/app.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_pump.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('renders all Garden Details sections and toggles join/leave',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(child: GreenoraApp()));
    await pumpFrames(tester);

    final navBar = find.byType(NavigationBar);
    await tester.tap(find.descendant(of: navBar, matching: find.text('Explore')));
    await pumpFrames(tester);

    await tester.tap(find.text('Clay & Sage Courtyard'));
    await pumpFrames(tester, duration: const Duration(milliseconds: 500));

    final detailScroll = find.byType(Scrollable).first;

    // Cover, address & summary (address shown in header and map card)
    expect(find.text('214 Cedarwood Lane, Westside District'), findsNWidgets(2));
    expect(find.text('142'), findsOneWidget);

    // Join -> Leave toggle updates member count & badge
    await tester.tap(find.text('Join Garden'));
    await pumpFrames(tester);
    expect(find.text('Leave Garden'), findsOneWidget);
    expect(find.text('143'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Photo Gallery'),
      250,
      scrollable: detailScroll,
    );
    expect(find.text('Photo Gallery'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Facilities'),
      250,
      scrollable: detailScroll,
    );
    expect(find.text('Tool Shed'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Activities'),
      250,
      scrollable: detailScroll,
    );
    expect(find.text('Weekend Bed Tending'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('You joined'),
      250,
      scrollable: detailScroll,
    );
    expect(find.text('You joined'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Directions'),
      250,
      scrollable: detailScroll,
    );
    expect(find.byType(FlutterMap), findsOneWidget);
    expect(find.text('Directions'), findsOneWidget);

    // Leave garden resets count back to 142
    await tester.tap(find.text('Leave Garden'));
    await pumpFrames(tester);
    expect(find.text('Join Garden'), findsOneWidget);
    expect(find.text('You joined'), findsNothing);
  });
}
