import 'package:darna_app/core/constants/service_type.dart';
import 'package:darna_app/core/utils/app_exception.dart';
import 'package:darna_app/features/family/data/models/member.dart';
import 'package:darna_app/features/planner/data/models/public_holiday.dart';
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

  /// A public holiday's name in the current language. The service sends
  /// English names; a holiday we have no translation for is shown as sent.
  String holiday(PublicHoliday h) => switch (h.name) {
        "New Year's Day" => holidayNewYear,
        'Amazigh New Year' => holidayYennayer,
        'Labour Day' || 'Labor Day' => holidayLabourDay,
        'Independence Day' => holidayIndependence,
        'Revolution Day' => holidayRevolution,
        _ => h.name,
      };

  /// An [AppError] as a message for the user.
  String error(AppError code) => switch (code) {
        AppError.noConnection => errorNoConnection,
        AppError.wrongPassword => errorWrongPassword,
        AppError.emailTaken => errorEmailTaken,
        AppError.weakPassword => errorWeakPassword,
        AppError.emailNotConfirmed => errorEmailNotConfirmed,
        AppError.useEmail => errorUseEmail,
        AppError.invalidCode => errorInvalidCode,
        AppError.notAllowed => errorNotAllowed,
        AppError.tooManyRequests => errorTooManyRequests,
        AppError.needsAccount => errorNeedsAccount,
        AppError.unknown => errorUnknown,
      };

  /// [error] for any caught error (`AppException` or not).
  String errorOf(Object e) => error(AppException.from(e).code);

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
