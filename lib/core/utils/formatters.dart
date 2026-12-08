import 'package:darna_app/features/bills/data/models/bill.dart';
import 'package:darna_app/core/widgets/widgets.dart';

const _shortMonths = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

const _longMonths = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

/// `4800` -> `4,800 DZD`.
String formatDzd(int amount) {
  final digits = amount.abs().toString();
  final buffer = StringBuffer(amount < 0 ? '-' : '');
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  return '$buffer DZD';
}

/// `Jun 18`, `Jun 01`.
String formatShortDate(DateTime d) =>
    '${_shortMonths[d.month - 1]} ${d.day.toString().padLeft(2, '0')}';

/// `June 18` (no year), as used in headlines.
String formatMonthDay(DateTime d) => '${_longMonths[d.month - 1]} ${d.day}';

/// `June 2026`.
String formatMonthYear(DateTime d) => '${_longMonths[d.month - 1]} ${d.year}';

/// `June 18, 2026`.
String formatLongDate(DateTime d) => '${formatMonthDay(d)}, ${d.year}';

/// Parses a user-typed DZD amount (`'1,600'`, `'110.00'`) to whole dinars.
/// Returns null unless the input is a number greater than zero.
int? parseAmount(String input) {
  final value = double.tryParse(input.trim().replaceAll(',', ''));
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
