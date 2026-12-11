import 'package:darna_app/core/constants/load_status.dart';
import 'package:darna_app/features/bills/data/models/bill.dart';
import 'package:darna_app/features/bills/data/models/month_summary.dart';
import 'package:darna_app/features/bills/data/models/payment.dart';
import 'package:darna_app/features/bills/logic/bill_rules.dart' as rules;
import 'package:equatable/equatable.dart';

/// Everything the screens need about bills and payments.
///
/// The helper getters only read the lists, through the rules in
/// `bill_rules.dart`, so every screen calculates totals the same way.
class BillsState extends Equatable {
  BillsState({
    required this.today,
    this.status = LoadStatus.initial,
    List<Bill> bills = const [],
    this.payments = const [],
    this.error,
  }) : bills = rules.sortBillsByDueDate(bills);

  final LoadStatus status;

  /// Sorted by due date, earliest first.
  final List<Bill> bills;
  final List<Payment> payments;
  final DateTime today;
  final String? error;

  BillsState copyWith({
    LoadStatus? status,
    List<Bill>? bills,
    List<Payment>? payments,
    DateTime? today,
    String? error,
  }) =>
      BillsState(
        status: status ?? this.status,
        bills: bills ?? this.bills,
        payments: payments ?? this.payments,
        today: today ?? this.today,
        error: error,
      );

  Bill billById(String id) => bills.firstWhere((b) => b.id == id);

  /// The bill, or null once it was deleted (screens still on the way out
  /// use this instead of [billById]).
  Bill? findBill(String id) {
    for (final b in bills) {
      if (b.id == id) return b;
    }
    return null;
  }

  BillStatus statusOf(Bill bill) => rules.billStatus(bill, payments, today);

  /// Bills this member is responsible for, by due date.
  List<Bill> billsFor(String memberId) =>
      bills.where((b) => b.responsibleId == memberId).toList();

  /// Newest first.
  List<Payment> paymentsFor(String billId) =>
      rules.paymentsForBill(payments, billId);

  /// Payments made in the given month, earliest first.
  List<Payment> paymentsIn(int year, int month) =>
      rules.paymentsInMonth(payments, year, month);

  /// Earliest unpaid bill due today or later.
  Bill? get nextUpcomingBill => rules.nextUpcomingBill(bills, payments, today);

  /// The first bill with an installment plan (housing), if any.
  Bill? get installmentBill => rules.installmentBill(bills);

  /// Average of the last (up to) 3 earlier payments of this bill, or null.
  int? recentAverage(String billId) =>
      rules.recentAverage(billById(billId), payments);

  MonthSummary get monthSummary => rules.monthSummary(bills, payments, today);

  @override
  List<Object?> get props => [status, bills, payments, today, error];
}
