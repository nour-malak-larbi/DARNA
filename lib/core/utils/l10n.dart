import 'package:darna_app/core/constants/service_type.dart';
import 'package:darna_app/features/family/data/models/member.dart';
import 'package:darna_app/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';

export 'package:darna_app/l10n/app_localizations.dart';

/// The languages the app offers, English first: it is the fallback when the
/// phone's language is not one of them.
const supportedAppLocales = [Locale('en'), Locale('fr'), Locale('ar')];

/// Each language's name, written in that language (for the picker).
const appLanguageNames = {'en': 'English', 'fr': 'Français', 'ar': 'العربية'};

extension L10nContext on BuildContext {
  /// The translated strings for the current language.
  AppLocalizations get l10n => AppLocalizations.of(this);
}

extension L10nLabels on AppLocalizations {
  /// The service's name in the current language.
  String service(DarnaServiceType s) => switch (s) {
        DarnaServiceType.electricity => serviceElectricity,
        DarnaServiceType.water => serviceWater,
        DarnaServiceType.gas => serviceGas,
        DarnaServiceType.rent => serviceRent,
        DarnaServiceType.housingInstallments => serviceHousingInstallments,
      };

  /// A saved recurrence (`Monthly`, ...) in the current language. Anything
  /// the user typed themselves is shown as typed.
  String recurrence(String value) => switch (value.trim().toLowerCase()) {
        'monthly' => recurrenceMonthly,
        'quarterly' => recurrenceQuarterly,
        'yearly' => recurrenceYearly,
        _ => value,
      };

  /// A task category (`Task`, `Event`, `Purchase`, `Bill`) in the current
  /// language. Categories are saved in English.
  String category(String value) => switch (value) {
        'Task' => categoryTask,
        'Event' => categoryEvent,
        'Purchase' => categoryPurchase,
        'Bill' => categoryBill,
        _ => value,
      };

  /// A member's role in the current language.
  String role(MemberRole role) => switch (role) {
        MemberRole.owner => roleOwner,
        MemberRole.admin => roleAdmin,
        MemberRole.member => roleMember,
      };

  /// The opposite of [recurrence]: a typed `Mensuelle` / `شهريًا` is saved
  /// as `Monthly`, so the next due date still works in every language.
  String recurrenceToSave(String typed) {
    final value = typed.trim();
    if (value == recurrenceMonthly) return 'Monthly';
    if (value == recurrenceQuarterly) return 'Quarterly';
    if (value == recurrenceYearly) return 'Yearly';
    return value;
  }
}
