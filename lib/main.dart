import 'package:darna_app/app.dart';
import 'package:darna_app/core/config/app_dependencies.dart';
import 'package:darna_app/core/config/clock.dart';
import 'package:darna_app/core/database/app_database.dart';
import 'package:darna_app/core/utils/formatters.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadDateFormats();
  runApp(DarnaApp(dependencies: await _dependencies()));
}

/// The local database on Android and iOS. sqflite does not run on the web or
/// desktop, so those fall back to the in-memory demo household.
Future<AppDependencies> _dependencies() async {
  final mobile = !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);
  if (!mobile) return AppDependencies.inMemory();

  const clock = SystemClock();
  final db = await AppDatabase.open(installDay: clock.today);
  return AppDependencies.sqlite(db, clock: clock);
}
