import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/local_database.dart';

/// Provides the initialized offline-first Hive CE local database.
final localDatabaseProvider = Provider<GreenoraLocalDatabase>((ref) {
  return GreenoraLocalDatabase.instance;
});
