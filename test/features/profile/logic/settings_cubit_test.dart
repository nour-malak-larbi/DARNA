import 'package:darna_app/features/profile/data/in_memory_settings_repository.dart';
import 'package:darna_app/features/profile/data/models/app_settings.dart';
import 'package:darna_app/features/profile/logic/settings_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('defaults: phone language, weekly summary off', () async {
    final cubit = SettingsCubit(InMemorySettingsRepository());
    await cubit.load();
    expect(cubit.state.languageCode, isNull);
    expect(cubit.state.isOn(SettingsToggle.billReminders), isTrue);
    expect(cubit.state.isOn(SettingsToggle.weeklySummary), isFalse);
  });

  test('changes are saved to the repository', () async {
    final repo = InMemorySettingsRepository();
    final cubit = SettingsCubit(repo);
    await cubit.setToggle(SettingsToggle.weeklySummary, true);
    await cubit.setLocale('fr');

    final saved = await repo.load();
    expect(saved.isOn(SettingsToggle.weeklySummary), isTrue);
    expect(saved.languageCode, 'fr');
    expect(cubit.state, saved);
  });
}
