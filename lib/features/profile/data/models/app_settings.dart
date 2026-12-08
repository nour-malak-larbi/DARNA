import 'package:equatable/equatable.dart';

/// The notification switches on the Settings screen.
enum SettingsToggle { billReminders, familyAssignments, tasksEvents, weeklySummary }

/// The user's app preferences.
class AppSettings extends Equatable {
  const AppSettings({
    this.languageCode,
    this.toggles = const {
      SettingsToggle.billReminders: true,
      SettingsToggle.familyAssignments: true,
      SettingsToggle.tasksEvents: true,
      SettingsToggle.weeklySummary: false,
    },
  });

  /// `en`, `fr` or `ar`; null means "use the phone's language".
  final String? languageCode;
  final Map<SettingsToggle, bool> toggles;

  bool isOn(SettingsToggle toggle) => toggles[toggle] ?? false;

  AppSettings withToggle(SettingsToggle toggle, bool value) => AppSettings(
        languageCode: languageCode,
        toggles: {...toggles, toggle: value},
      );

  AppSettings withLanguage(String? code) =>
      AppSettings(languageCode: code, toggles: toggles);

  @override
  List<Object?> get props => [languageCode, toggles];
}
