/// The SQLite engine for the platform the app runs on:
/// - Android / iOS: the `sqflite` plugin;
/// - Windows (and macOS / Linux): `sqflite_common_ffi`, with the file in the
///   app's support folder;
/// - web: `sqflite_common_ffi_web`, saved in the browser (IndexedDB). Needs
///   `web/sqflite_sw.js` and `web/sqlite3.wasm`, made once with
///   `dart run sqflite_common_ffi_web:setup`.
library;

export 'database_factory_native.dart'
    if (dart.library.js_interop) 'database_factory_web.dart';
