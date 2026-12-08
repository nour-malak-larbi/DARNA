import 'package:darna_app/features/bills/data/models/bill.dart';
import 'package:darna_app/features/bills/data/models/month_summary.dart';
import 'package:darna_app/features/bills/data/models/payment.dart';

/// Business rules for bills and payments, as pure functions.
///
/// They read lists and a "today" date and never change anything, so the same
/// rules work for in-memory data, the local database and tests.

/// Bills sorted by due date, earliest first.
List<Bill> sortBillsByDueDate(Iterable<Bill> bills) =>
    List.of(bills)..sort((a, b) => a.dueDate.compareTo(b.dueDate));

/// Paid if a payment exists for the bill's current due date; otherwise
/// overdue when that date is before [today]; otherwise upcoming.
BillStatus billStatus(Bill bill, Iterable<Payment> payments, DateTime today) {
  final paid = payments.any(
    (p) => p.billId == bill.id && p.forDueDate == bill.dueDate,
  );
  if (paid) return BillStatus.paid;
  if (bill.dueDate.isBefore(today)) return BillStatus.overdue;
  return BillStatus.upcoming;
}

/// Payments for one bill, newest first.
List<Payment> paymentsForBill(Iterable<Payment> payments, String billId) =>
    payments.where((p) => p.billId == billId).toList()
      ..sort((a, b) => b.paidOn.compareTo(a.paidOn));

/// Payments made in the given month, earliest first.
List<Payment> paymentsInMonth(
  Iterable<Payment> payments,
  int year,
  int month,
) =>
    payments
        .where((p) => p.paidOn.year == year && p.paidOn.month == month)
        .toList()
      ..sort((a, b) => a.paidOn.compareTo(b.paidOn));

/// The earliest bill that is neither paid nor overdue, if any.
Bill? nextUpcomingBill(
  Iterable<Bill> bills,
  Iterable<Payment> payments,
  DateTime today,
) {
  for (final bill in sortBillsByDueDate(bills)) {
    if (billStatus(bill, payments, today) == BillStatus.upcoming) return bill;
  }
  return null;
}

/// The first bill (by due date) with an installment plan, if any.
Bill? installmentBill(Iterable<Bill> bills) {
  for (final bill in sortBillsByDueDate(bills)) {
    if (bill.totalInstallments != null) return bill;
  }
  return null;
}

/// Average of the last (up to) 3 payments made for earlier occurrences of
/// [bill], or null when there is no history.
int? recentAverage(Bill bill, Iterable<Payment> payments) {
  final past = paymentsForBill(payments, bill.id)
      .where((p) => p.forDueDate != bill.dueDate)
      .take(3)
      .toList();
  if (past.isEmpty) return null;
  final total = past.fold<int>(0, (sum, p) => sum + p.amount);
  return (total / past.length).round();
}

/// Totals and counts for the month, based on each bill's status.
MonthSummary monthSummary(
  Iterable<Bill> bills,
  Iterable<Payment> payments,
  DateTime today,
) {
  var totalDue = 0;
  var totalPaid = 0;
  var paidCount = 0;
  var overdueCount = 0;
  var billCount = 0;
  for (final bill in bills) {
    billCount++;
    totalDue += bill.amount;
    switch (billStatus(bill, payments, today)) {
      case BillStatus.paid:
        totalPaid += bill.amount;
        paidCount++;
      case BillStatus.overdue:
        overdueCount++;
      case BillStatus.upcoming:
        break;
    }
  }
  return MonthSummary(
    totalDue: totalDue,
    totalPaid: totalPaid,
    paidCount: paidCount,
    billCount: billCount,
    overdueCount: overdueCount,
  );
}
