import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart' as plugin;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// The `sqflite` plugin on Android and iOS; on desktop, SQLite through FFI,
/// saved in the app's support folder (on Windows under `%APPDATA%`).
Future<DatabaseFactory> appDatabaseFactory() async {
  if (Platform.isAndroid || Platform.isIOS) return plugin.databaseFactory;
  sqfliteFfiInit();
  final folder = await getApplicationSupportDirectory();
  await databaseFactoryFfi.setDatabasesPath(folder.path);
  return databaseFactoryFfi;
}
