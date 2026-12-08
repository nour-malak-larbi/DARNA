import 'package:darna_app/features/profile/data/models/app_settings.dart';

/// Where the user's app preferences are stored.
abstract class SettingsRepository {
  Future<AppSettings> load();

  Future<void> save(AppSettings settings);
}
