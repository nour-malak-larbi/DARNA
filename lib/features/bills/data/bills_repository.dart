import 'package:darna_app/features/bills/data/models/bill.dart';
import 'package:darna_app/features/bills/data/models/payment.dart';

/// Where bills and payments are stored.
///
/// The app only talks to this interface, so the storage (memory today,
/// the local database later) can change without touching the screens.
abstract class BillsRepository {
  Future<List<Bill>> fetchBills();

  Future<List<Payment>> fetchPayments();

  /// Saves a new bill. The [draft]'s id is ignored; the saved bill (with its
  /// new id) is returned.
  Future<Bill> insertBill(Bill draft);

  /// Replaces the bill that has the same id.
  Future<void> updateBill(Bill bill);

  /// Saves a new payment. The [draft]'s id is ignored; the saved payment is
  /// returned. When [updatedBill] is given (e.g. one more installment paid),
  /// it is saved together with the payment: both are saved, or neither.
  Future<Payment> insertPayment(Payment draft, {Bill? updatedBill});

  /// Deletes the bill and its payment history.
  Future<void> deleteBill(String billId);
}
