import 'package:darna_app/core/utils/formatters.dart';
import 'package:darna_app/features/bills/data/models/bill.dart';
import 'package:darna_app/core/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formatDzd groups thousands', () {
    expect(formatDzd(4800), '4,800 DZD');
    expect(formatDzd(35000), '35,000 DZD');
    expect(formatDzd(1234567), '1,234,567 DZD');
    expect(formatDzd(0), '0 DZD');
  });

  test('date formatting', () {
    expect(formatShortDate(DateTime(2026, 6, 18)), 'Jun 18');
    expect(formatShortDate(DateTime(2026, 6, 1)), 'Jun 01');
    expect(formatLongDate(DateTime(2026, 6, 18)), 'June 18, 2026');
    expect(formatMonthYear(DateTime(2026, 6, 18)), 'June 2026');
  });

  test('service labels round-trip', () {
    for (final s in DarnaServiceType.values) {
      expect(serviceFromLabel(serviceLabel(s)), s);
    }
    expect(serviceFromLabel('housing installments'),
        DarnaServiceType.housingInstallments);
    expect(serviceFromLabel('Internet'), isNull);
  });

  test('parseAmount accepts positive amounts', () {
    expect(parseAmount('110.00'), 110);
    expect(parseAmount('1,600'), 1600);
    expect(parseAmount(' 4800 '), 4800);
    expect(parseAmount('99.6'), 100);
  });

  test('parseAmount rejects empty, non-numeric, zero and negative', () {
    for (final bad in ['', '   ', 'abc', '0', '-5', '12abc']) {
      expect(parseAmount(bad), isNull, reason: 'input "$bad"');
    }
  });

  test('service artwork paths', () {
    expect(serviceArtwork(DarnaServiceType.electricity),
        'assets/images/all_bills/electricity.png');
    expect(serviceArtwork(DarnaServiceType.housingInstallments),
        'assets/images/all_bills/housing.png');
  });

  test('status badge mapping', () {
    expect(statusBadge(BillStatus.upcoming), DarnaStatusType.upcoming);
    expect(statusBadge(BillStatus.paid), DarnaStatusType.paidRecorded);
    expect(statusBadge(BillStatus.overdue), DarnaStatusType.overdue);
  });
}
