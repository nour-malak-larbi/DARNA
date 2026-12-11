import 'package:sqflite/sqlite_api.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

/// SQLite in the browser, saved in IndexedDB, so data survives closing the
/// tab (but not clearing the site's data or a private window).
Future<DatabaseFactory> appDatabaseFactory() async => databaseFactoryFfiWeb;
