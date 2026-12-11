import 'package:darna_app/core/database/new_id.dart';
import 'package:darna_app/core/database/current_household.dart';
import 'package:darna_app/features/bills/data/bills_repository.dart';
import 'package:darna_app/features/bills/data/models/bill.dart';
import 'package:darna_app/features/bills/data/models/payment.dart';
import 'package:sqflite/sqflite.dart';

/// Bills and payments in the local database (`bills` and `payments` tables).
class SqfliteBillsRepository implements BillsRepository {
  SqfliteBillsRepository(
    this._db, {
    CurrentHousehold? household,
  }) : _household = household ?? CurrentHousehold();

  final Database _db;
  final CurrentHousehold _household;

  /// The household whose rows are read and written (see [CurrentHousehold]).
  String get householdId => _household.id;

  @override
  Future<List<Bill>> fetchBills() async {
    final rows = await _db.query(
      'bills',
      where: 'household_id = ?',
      whereArgs: [householdId],
      orderBy: 'due_date',
    );
    return rows.map(Bill.fromMap).toList();
  }

  @override
  Future<List<Payment>> fetchPayments() async {
    final rows = await _db.rawQuery(
      'SELECT p.* FROM payments p JOIN bills b ON b.id = p.bill_id '
      'WHERE b.household_id = ? ORDER BY p.paid_on',
      [householdId],
    );
    return rows.map(Payment.fromMap).toList();
  }

  @override
  Future<Bill> insertBill(Bill draft) async {
    final bill = draft.copyWith(id: newId('bill'));
    await _db.insert('bills', bill.toMap(householdId: householdId));
    return bill;
  }

  @override
  Future<void> updateBill(Bill bill) => _update(_db, bill);

  @override
  Future<Payment> insertPayment(Payment draft, {Bill? updatedBill}) {
    final payment = draft.copyWith(id: newId('payment'));
    return _db.transaction((txn) async {
      await txn.insert('payments', payment.toMap());
      if (updatedBill != null) await _update(txn, updatedBill);
      return payment;
    });
  }

  /// The payments go with it (`ON DELETE CASCADE` on `payments.bill_id`).
  @override
  Future<void> deleteBill(String billId) async {
    final count = await _db.delete(
      'bills',
      where: 'id = ? AND household_id = ?',
      whereArgs: [billId, householdId],
    );
    if (count == 0) throw StateError('No bill with id $billId');
  }

  Future<void> _update(DatabaseExecutor db, Bill bill) async {
    final count = await db.update(
      'bills',
      bill.toMap(householdId: householdId),
      where: 'id = ?',
      whereArgs: [bill.id],
    );
    if (count == 0) throw StateError('No bill with id ${bill.id}');
  }
}
