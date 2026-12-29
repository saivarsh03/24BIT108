import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'services/local_database.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GreenoraLocalDatabase.instance.init();
  runApp(
    const ProviderScope(
      child: GreenoraApp(),
    ),
  );
}
