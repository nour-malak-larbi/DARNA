import 'package:darna_app/core/database/app_database.dart';
import 'package:darna_app/core/database/seed_data.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// A fresh SQLite database in memory on the PC, created and seeded exactly
/// like the app's `darna.db`, with 16 June 2026 as the install day.
///
/// Close it in `tearDown`: closing an in-memory database deletes it.
/// With [demo] false it is created like the real-accounts file instead
/// (empty, unnamed household).
Future<Database> openTestDatabase({DateTime? installDay, bool demo = true}) {
  sqfliteFfiInit();
  return AppDatabase.open(
    installDay: installDay ?? SeedData.today,
    demo: demo,
    factory: databaseFactoryFfi,
    path: inMemoryDatabasePath,
  );
}
