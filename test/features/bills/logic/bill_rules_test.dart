import 'package:darna_app/core/constants/service_type.dart';
import 'package:darna_app/core/database/seed_data.dart';
import 'package:darna_app/features/bills/data/models/bill.dart';
import 'package:darna_app/features/bills/data/models/payment.dart';
import 'package:darna_app/features/bills/logic/bill_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final today = DateTime(2026, 6, 16);
  late List<Bill> bills;
  late List<Payment> payments;

  Bill bill(String id) => bills.firstWhere((b) => b.id == id);

  setUp(() {
    bills = SeedData.bills();
    payments = SeedData.payments();
  });

  test('sortBillsByDueDate puts the earliest first', () {
    expect(sortBillsByDueDate(bills).map((b) => b.id),
        ['b4', 'b3', 'b1', 'b2', 'b5']);
  });

  group('billStatus', () {
    test('seeded statuses', () {
      expect(billStatus(bill('b1'), payments, today), BillStatus.upcoming);
      expect(billStatus(bill('b3'), payments, today), BillStatus.overdue);
      expect(billStatus(bill('b4'), payments, today), BillStatus.paid);
    });

    test('a payment for an earlier due date does not count', () {
      // b1 has March–May payments, but none for its current due date.
      expect(billStatus(bill('b1'), payments, today), isNot(BillStatus.paid));
    });

    test('a bill due today is upcoming, not overdue', () {
      final dueToday = bill('b2').copyWith(dueDate: today);
      expect(billStatus(dueToday, payments, today), BillStatus.upcoming);
    });
  });

  test('monthSummary', () {
    final s = monthSummary(bills, payments, today);
    expect(s.totalDue, 56000);
    expect(s.totalPaid, 35000);
    expect(s.remaining, 21000);
    expect(s.paidCount, 1);
    expect(s.billCount, 5);
    expect(s.unpaidCount, 4);
    expect(s.overdueCount, 1);
  });

  group('nextUpcomingBill', () {
    test('is Electricity in the seed', () {
      expect(nextUpcomingBill(bills, payments, today)!.id, 'b1');
    });

    test('moves on once that bill is paid', () {
      final paid = [
        ...payments,
        Payment(
          id: 'x',
          billId: 'b1',
          amount: 4800,
          paidOn: today,
          forDueDate: bill('b1').dueDate,
          paidById: 'm1',
        ),
      ];
      expect(nextUpcomingBill(bills, paid, today)!.id, 'b2');
    });

    test('is null when nothing is upcoming', () {
      expect(nextUpcomingBill([bill('b3'), bill('b4')], payments, today),
          isNull);
    });
  });

  test('paymentsForBill is newest first', () {
    expect(paymentsForBill(payments, 'b4').map((p) => p.paidOn),
        [DateTime(2026, 6, 1), DateTime(2026, 5, 1)]);
    expect(paymentsForBill(payments, 'b1').map((p) => p.amount),
        [3700, 3600, 3500]);
    expect(paymentsForBill(payments, 'nope'), isEmpty);
  });

  test('paymentsInMonth is earliest first and filters by month', () {
    expect(paymentsInMonth(payments, 2026, 6).map((p) => p.id), ['p1']);
    expect(
      paymentsInMonth(payments, 2026, 5).fold<int>(0, (a, p) => a + p.amount),
      54750,
    );
    expect(paymentsInMonth(payments, 2026, 1), isEmpty);
  });

  test('installmentBill is the bill with a payment plan', () {
    expect(installmentBill(bills)!.id, 'b5');
    expect(installmentBill([bill('b1')]), isNull);
  });

  group('recentAverage', () {
    test('uses up to 3 past payments, not the current one', () {
      expect(recentAverage(bill('b1'), payments), 3600);
      expect(recentAverage(bill('b4'), payments), 35000);
    });

    test('is null without history', () {
      final fresh = Bill(
        id: 'new',
        service: DarnaServiceType.gas,
        title: 'New gas',
        amount: 900,
        dueDate: DateTime(2026, 6, 30),
        responsibleId: 'm1',
      );
      expect(recentAverage(fresh, payments), isNull);
    });
  });
}
