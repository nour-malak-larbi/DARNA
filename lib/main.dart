import 'package:darna_app/app.dart';
import 'package:darna_app/core/config/app_dependencies.dart';
import 'package:darna_app/core/config/clock.dart';
import 'package:darna_app/core/config/env.dart';
import 'package:darna_app/core/database/app_database.dart';
import 'package:darna_app/core/utils/formatters.dart';
import 'package:darna_app/features/auth/data/supabase_auth_gateway.dart';
import 'package:darna_app/features/family/data/supabase_household_remote.dart';
import 'package:darna_app/features/planner/data/holidays_cache.dart';
import 'package:darna_app/features/planner/data/nager_holidays_repository.dart';
import 'package:darna_app/features/planner/data/sqflite_holidays_cache.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadDateFormats();
  runApp(DarnaApp(dependencies: await _dependencies(await _backend())));
}

/// Supabase when the app was started with its keys (see `Env`); otherwise
/// null, and the app uses the offline demo sign-in.
Future<Backend?> _backend() async {
  if (!Env.hasSupabase) return null;
  // Restores the saved session from the phone; works offline too.
  final supabase = await Supabase.initialize(
    url: Env.supabaseUrl,
    publishableKey: Env.supabaseAnonKey,
  );
  final client = supabase.client;
  return Backend(
    auth: SupabaseAuthGateway(client),
    household: SupabaseHouseholdRemote(client),
  );
}

/// The local database on Android and iOS. sqflite does not run on the web or
/// desktop, so those fall back to the in-memory demo household.
Future<AppDependencies> _dependencies(Backend? backend) async {
  final mobile = !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);
  if (!mobile) {
    return AppDependencies.inMemory(
      backend: backend,
      holidays: NagerHolidaysRepository(http.Client(), InMemoryHolidaysCache()),
    );
  }

  const clock = SystemClock();
  // Real accounts start empty, in their own file; the demo keeps its data.
  final db =
      await AppDatabase.open(installDay: clock.today, demo: backend == null);
  return AppDependencies.sqlite(
    db,
    clock: clock,
    backend: backend,
    // Saved in SQLite, so the holidays still show offline.
    holidays: NagerHolidaysRepository(http.Client(), SqfliteHolidaysCache(db)),
  );
}
