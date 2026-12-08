import 'package:darna_app/features/profile/data/models/app_settings.dart';
import 'package:darna_app/features/profile/data/settings_repository.dart';

/// Keeps preferences in memory. Nothing survives an app restart.
class InMemorySettingsRepository implements SettingsRepository {
  InMemorySettingsRepository([this._settings = const AppSettings()]);

  AppSettings _settings;

  @override
  Future<AppSettings> load() async => _settings;

  @override
  Future<void> save(AppSettings settings) async => _settings = settings;
}
