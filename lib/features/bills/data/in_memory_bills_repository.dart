import 'package:darna_app/core/database/current_household.dart';
import 'package:darna_app/features/bills/data/bills_repository.dart';
import 'package:darna_app/features/bills/data/models/bill.dart';
import 'package:darna_app/features/bills/data/models/payment.dart';

/// Keeps bills and payments in lists, one pair per household space (see
/// [CurrentHousehold]); the given ones belong to the starting household.
/// Nothing survives an app restart.
class InMemoryBillsRepository implements BillsRepository {
  InMemoryBillsRepository({
    List<Bill> bills = const [],
    List<Payment> payments = const [],
    CurrentHousehold? household,
  }) : _household = household ?? CurrentHousehold() {
    _billsBy[_household.id] = List.of(bills);
    _paymentsBy[_household.id] = List.of(payments);
  }

  final CurrentHousehold _household;
  final Map<String, List<Bill>> _billsBy = {};
  final Map<String, List<Payment>> _paymentsBy = {};
  int _nextId = 0;

  List<Bill> get _bills => _billsBy.putIfAbsent(_household.id, () => []);

  List<Payment> get _payments =>
      _paymentsBy.putIfAbsent(_household.id, () => []);

  /// Whether a bill or payment of the current household names [memberId].
  bool mentionsMember(String memberId) =>
      _bills.any((b) => b.responsibleId == memberId) ||
      _payments.any((p) => p.paidById == memberId);

  @override
  Future<List<Bill>> fetchBills() async => List.unmodifiable(_bills);

  @override
  Future<List<Payment>> fetchPayments() async => List.unmodifiable(_payments);

  @override
  Future<Bill> insertBill(Bill draft) async {
    final bill = Bill(
      id: _newId('bill', _billsBy.values.expand((l) => l).map((b) => b.id)),
      service: draft.service,
      title: draft.title,
      amount: draft.amount,
      dueDate: draft.dueDate,
      responsibleId: draft.responsibleId,
      provider: draft.provider,
      reference: draft.reference,
      notes: draft.notes,
      recurrence: draft.recurrence,
      totalInstallments: draft.totalInstallments,
      paidInstallments: draft.paidInstallments,
    );
    _bills.add(bill);
    return bill;
  }

  @override
  Future<void> updateBill(Bill bill) async {
    final index = _bills.indexWhere((b) => b.id == bill.id);
    if (index == -1) throw StateError('No bill with id ${bill.id}');
    _bills[index] = bill;
  }

  @override
  Future<Payment> insertPayment(Payment draft, {Bill? updatedBill}) async {
    if (updatedBill != null) await updateBill(updatedBill);
    final payment = Payment(
      id: _newId(
        'payment',
        _paymentsBy.values.expand((l) => l).map((p) => p.id),
      ),
      billId: draft.billId,
      amount: draft.amount,
      paidOn: draft.paidOn,
      forDueDate: draft.forDueDate,
      paidById: draft.paidById,
      note: draft.note,
    );
    _payments.add(payment);
    return payment;
  }

  @override
  Future<void> deleteBill(String billId) async {
    final before = _bills.length;
    _bills.removeWhere((b) => b.id == billId);
    if (_bills.length == before) throw StateError('No bill with id $billId');
    _payments.removeWhere((p) => p.billId == billId);
  }

  String _newId(String prefix, Iterable<String> taken) {
    final used = taken.toSet();
    String id;
    do {
      id = '$prefix-${++_nextId}';
    } while (used.contains(id));
    return id;
  }
}
