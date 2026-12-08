import 'package:darna_app/features/bills/data/bills_repository.dart';
import 'package:darna_app/features/bills/data/models/bill.dart';
import 'package:darna_app/features/bills/data/models/payment.dart';

/// Keeps bills and payments in lists. Nothing survives an app restart.
class InMemoryBillsRepository implements BillsRepository {
  InMemoryBillsRepository({
    List<Bill> bills = const [],
    List<Payment> payments = const [],
  })  : _bills = List.of(bills),
        _payments = List.of(payments);

  final List<Bill> _bills;
  final List<Payment> _payments;
  int _nextId = 0;

  @override
  Future<List<Bill>> fetchBills() async => List.unmodifiable(_bills);

  @override
  Future<List<Payment>> fetchPayments() async => List.unmodifiable(_payments);

  @override
  Future<Bill> insertBill(Bill draft) async {
    final bill = Bill(
      id: _newId('bill', _bills.map((b) => b.id)),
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
      id: _newId('payment', _payments.map((p) => p.id)),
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

  String _newId(String prefix, Iterable<String> taken) {
    final used = taken.toSet();
    String id;
    do {
      id = '$prefix-${++_nextId}';
    } while (used.contains(id));
    return id;
  }
}
