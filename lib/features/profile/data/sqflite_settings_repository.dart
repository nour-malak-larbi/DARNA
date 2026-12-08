import 'package:darna_app/features/profile/data/models/app_settings.dart';
import 'package:darna_app/features/profile/data/settings_repository.dart';
import 'package:sqflite/sqflite.dart';

/// Preferences in the local database (`settings` key/value table).
///
/// Keys: `locale`, and `toggle.<name>` for each [SettingsToggle].
class SqfliteSettingsRepository implements SettingsRepository {
  SqfliteSettingsRepository(this._db);

  final Database _db;

  static const _localeKey = 'locale';
  static String _toggleKey(SettingsToggle t) => 'toggle.${t.name}';

  @override
  Future<AppSettings> load() async {
    final rows = await _db.query('settings');
    final values = {for (final r in rows) r['key'] as String: r['value']};
    const defaults = AppSettings();
    return AppSettings(
      languageCode: values[_localeKey] as String?,
      toggles: {
        for (final t in SettingsToggle.values)
          t: values.containsKey(_toggleKey(t))
              ? values[_toggleKey(t)] == '1'
              : defaults.isOn(t),
      },
    );
  }

  @override
  Future<void> save(AppSettings settings) async {
    final batch = _db.batch()
      ..insert(
        'settings',
        {'key': _localeKey, 'value': settings.languageCode},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    for (final t in SettingsToggle.values) {
      batch.insert(
        'settings',
        {'key': _toggleKey(t), 'value': settings.isOn(t) ? '1' : '0'},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }
}
