import 'package:darna_app/core/database/db_codec.dart';
import 'package:equatable/equatable.dart';

class Payment extends Equatable {
  const Payment({
    required this.id,
    required this.billId,
    required this.amount,
    required this.paidOn,
    required this.forDueDate,
    required this.paidById,
    this.note = '',
  });

  final String id;
  final String billId;
  final int amount;
  final DateTime paidOn;

  /// The bill due date this payment settles; the bill counts as paid while
  /// its current `Bill.dueDate` equals this value.
  final DateTime forDueDate;
  final String paidById;
  final String note;

  Payment copyWith({String? id, DateTime? paidOn, DateTime? forDueDate}) =>
      Payment(
        id: id ?? this.id,
        billId: billId,
        amount: amount,
        paidOn: paidOn ?? this.paidOn,
        forDueDate: forDueDate ?? this.forDueDate,
        paidById: paidById,
        note: note,
      );

  /// A row of the `payments` table.
  Map<String, Object?> toMap() => {
        'id': id,
        'bill_id': billId,
        'amount': amount,
        'paid_on': dbDate(paidOn),
        'for_due_date': dbDate(forDueDate),
        'paid_by_id': paidById,
        'note': note,
      };

  factory Payment.fromMap(Map<String, Object?> row) => Payment(
        id: row['id'] as String,
        billId: row['bill_id'] as String,
        amount: row['amount'] as int,
        paidOn: parseDbDate(row['paid_on']),
        forDueDate: parseDbDate(row['for_due_date']),
        paidById: row['paid_by_id'] as String,
        note: row['note'] as String? ?? '',
      );

  @override
  List<Object?> get props =>
      [id, billId, amount, paidOn, forDueDate, paidById, note];
}
