import 'package:darna_app/features/profile/data/models/app_settings.dart';
import 'package:darna_app/features/profile/data/settings_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The user's preferences: notification switches and (from Phase 5) the
/// app language. Every change is saved straight away.
class SettingsCubit extends Cubit<AppSettings> {
  SettingsCubit(this._repository) : super(const AppSettings());

  final SettingsRepository _repository;

  Future<void> load() async => emit(await _repository.load());

  Future<void> setToggle(SettingsToggle toggle, bool value) =>
      _save(state.withToggle(toggle, value));

  /// `en`, `fr`, `ar`, or null for the phone's language.
  Future<void> setLocale(String? languageCode) =>
      _save(state.withLanguage(languageCode));

  Future<void> _save(AppSettings settings) async {
    emit(settings);
    await _repository.save(settings);
  }
}
