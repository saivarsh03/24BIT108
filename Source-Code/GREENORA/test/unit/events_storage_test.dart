import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/services/events_storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const service = SharedPrefsEventsStorageService();

  test('saves, loads, and removes registered event IDs locally', () async {
    SharedPreferences.setMockInitialValues({});

    expect(await service.loadRegisteredEventIds(), isEmpty);

    await service.saveRegisteredEventIds({'evt_1', 'evt_3'});
    expect(await service.loadRegisteredEventIds(), {'evt_1', 'evt_3'});

    await service.saveRegisteredEventIds({'evt_3'});
    expect(await service.loadRegisteredEventIds(), {'evt_3'});
  });
}
