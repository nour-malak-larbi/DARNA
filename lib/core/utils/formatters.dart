import 'package:darna_app/features/bills/data/models/bill.dart';
import 'package:darna_app/core/widgets/widgets.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

// The formatters follow the app language, which `DarnaAppView` stores in
// `Intl.defaultLocale`. English is written by hand (no locale data needed);
// French and Arabic use `intl` (loaded in `main`). Arabic uses the Algerian
// month names (juin -> جوان) and keeps Western digits, as on Algerian bills.

const _shortMonths = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

const _longMonths = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

/// `en`, `fr` or `ar`.
String get _language => Intl.shortLocale(Intl.getCurrentLocale());

/// The `intl` locale for dates, or null for English.
String? get _dateLocale => switch (_language) {
      'fr' => 'fr',
      'ar' => 'ar_DZ',
      _ => null,
    };

/// Loads the French and Arabic date names. Call once at start-up (and in
/// tests that format dates in French or Arabic).
Future<void> loadDateFormats() async {
  await initializeDateFormatting();
  DateFormat.useNativeDigitsByDefaultFor('ar_DZ', false);
}

String _date(String pattern, DateTime d) =>
    DateFormat(pattern, _dateLocale).format(d);

/// `4800` -> `4,800` (English, Arabic) or `4 800` (French).
String formatNumber(int amount) {
  final separator = _language == 'fr' ? ' ' : ',';
  final digits = amount.abs().toString();
  final buffer = StringBuffer(amount < 0 ? '-' : '');
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(separator);
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

/// `DZD`, or `دج` in Arabic.
String get currencyLabel => _language == 'ar' ? 'دج' : 'DZD';

/// `4800` -> `4,800 DZD` / `4 800 DZD` / `4,800 دج`.
String formatDzd(int amount) => '${formatNumber(amount)} $currencyLabel';

/// `Jun 18`, `Jun 01` / `18 juin` / `18 جوان`.
String formatShortDate(DateTime d) => _dateLocale == null
    ? '${_shortMonths[d.month - 1]} ${d.day.toString().padLeft(2, '0')}'
    : _date('d MMM', d);

/// `June 18` (no year), as used in headlines.
String formatMonthDay(DateTime d) => _dateLocale == null
    ? '${_longMonths[d.month - 1]} ${d.day}'
    : _date('d MMMM', d);

/// `Jun` / `juin` / `جوان`.
String formatShortMonth(DateTime d) =>
    _dateLocale == null ? _shortMonths[d.month - 1] : _date('MMM', d);

/// `June` / `juin` / `جوان`.
String formatMonth(DateTime d) =>
    _dateLocale == null ? _longMonths[d.month - 1] : _date('MMMM', d);

/// `June 2026`.
String formatMonthYear(DateTime d) => _dateLocale == null
    ? '${_longMonths[d.month - 1]} ${d.year}'
    : _date('MMMM y', d);

/// `June 18, 2026`.
String formatLongDate(DateTime d) => _dateLocale == null
    ? '${formatMonthDay(d)}, ${d.year}'
    : _date('d MMMM y', d);

/// Parses a user-typed DZD amount (`'1,600'`, `'1 600'`, `'110.00'`) to
/// whole dinars. Returns null unless the input is a number greater than zero.
int? parseAmount(String input) {
  final value =
      double.tryParse(input.trim().replaceAll(RegExp(r'[,\s ]'), ''));
  if (value == null || !value.isFinite || value <= 0) return null;
  final rounded = value.round();
  return rounded > 0 ? rounded : null;
}

/// Home 3D artwork used on the add-bill and choose-service screens.
String serviceArtwork3d(DarnaServiceType s) => switch (s) {
      DarnaServiceType.electricity => 'assets/images/home/electricity_3d.png',
      DarnaServiceType.water => 'assets/images/home/water_3d.png',
      DarnaServiceType.gas => 'assets/images/home/gas_3d.png',
      DarnaServiceType.rent => 'assets/images/home/rent_3d.png',
      DarnaServiceType.housingInstallments => 'assets/images/home/housing_3d.png',
    };

/// Small line icon for a service.
String serviceIconAsset(DarnaServiceType s) => switch (s) {
      DarnaServiceType.electricity => 'assets/icons/zap.svg',
      DarnaServiceType.water => 'assets/icons/droplet.svg',
      DarnaServiceType.gas => 'assets/icons/flame.svg',
      DarnaServiceType.rent => 'assets/icons/key_round.svg',
      DarnaServiceType.housingInstallments => 'assets/icons/house.svg',
    };

/// Utilities vary month to month; rent and installments are fixed.
bool isVariableService(DarnaServiceType s) => switch (s) {
      DarnaServiceType.electricity ||
      DarnaServiceType.water ||
      DarnaServiceType.gas =>
        true,
      DarnaServiceType.rent || DarnaServiceType.housingInstallments => false,
    };

String serviceLabel(DarnaServiceType s) => switch (s) {
      DarnaServiceType.electricity => 'Electricity',
      DarnaServiceType.water => 'Water',
      DarnaServiceType.gas => 'Gas',
      DarnaServiceType.rent => 'Rent',
      DarnaServiceType.housingInstallments => 'Housing installments',
    };

DarnaServiceType? serviceFromLabel(String label) {
  final wanted = label.trim().toLowerCase();
  for (final s in DarnaServiceType.values) {
    if (serviceLabel(s).toLowerCase() == wanted) return s;
  }
  return null;
}

String serviceArtwork(DarnaServiceType s) => switch (s) {
      DarnaServiceType.electricity => 'assets/images/all_bills/electricity.png',
      DarnaServiceType.water => 'assets/images/all_bills/water.png',
      DarnaServiceType.gas => 'assets/images/all_bills/gas.png',
      DarnaServiceType.rent => 'assets/images/all_bills/rent.png',
      DarnaServiceType.housingInstallments => 'assets/images/all_bills/housing.png',
    };

DarnaStatusType statusBadge(BillStatus s) => switch (s) {
      BillStatus.upcoming => DarnaStatusType.upcoming,
      BillStatus.paid => DarnaStatusType.paidRecorded,
      BillStatus.overdue => DarnaStatusType.overdue,
    };
