import 'package:flutter_test/flutter_test.dart';

/// Pumps frames without hanging on active indeterminate image placeholders
/// (e.g., `CircularProgressIndicator` while `CachedNetworkImage` is offline in tests).
Future<void> pumpFrames(
  WidgetTester tester, {
  Duration duration = const Duration(milliseconds: 350),
}) async {
  await tester.pump();
  await tester.pump(duration);
}
