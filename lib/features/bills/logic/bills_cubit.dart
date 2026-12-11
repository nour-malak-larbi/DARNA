import 'package:darna_app/core/config/clock.dart';
import 'package:darna_app/core/constants/load_status.dart';
import 'package:darna_app/core/constants/service_type.dart';
import 'package:darna_app/features/bills/data/bills_repository.dart';
import 'package:darna_app/features/bills/data/models/bill.dart';
import 'package:darna_app/features/bills/data/models/payment.dart';
import 'package:darna_app/features/bills/logic/bills_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Loads bills and payments and handles every change to them.
///
/// After each change it reads the repository again, so the state always
/// matches what is stored.
class BillsCubit extends Cubit<BillsState> {
  BillsCubit(this._repository, this._clock)
    : super(BillsState(today: _clock.today));

  final BillsRepository _repository;
  final Clock _clock;

  /// Bumped by [reload]: a read that started before it is dropped.
  int _generation = 0;

  /// Reads everything again for another household (e.g. after signing in
  /// to another account); the old bills are dropped first, so they never
  /// show.
  Future<void> reload() async {
    _generation++;
    emit(BillsState(today: _clock.today, status: LoadStatus.loading));
    await load();
  }

  Future<void> load() async {
    if (!state.status.isLoaded) {
      emit(state.copyWith(status: LoadStatus.loading));
    }
    try {
      await _refresh();
    } catch (e) {
      emit(state.copyWith(status: LoadStatus.failure, error: '$e'));
    }
  }

  Future<Bill> addBill({
    required DarnaServiceType service,
    required String title,
    required int amount,
    required DateTime dueDate,
    required String responsibleId,
    String provider = '',
    String reference = '',
    String notes = '',
    String recurrence = 'Monthly',
  }) async {
    final bill = await _repository.insertBill(
      Bill(
        id: '',
        service: service,
        title: title.trim(),
        amount: amount,
        dueDate: DateTime(dueDate.year, dueDate.month, dueDate.day),
        responsibleId: responsibleId,
        provider: provider.trim(),
        reference: reference.trim(),
        notes: notes.trim(),
        recurrence: recurrence.trim().isEmpty ? 'Monthly' : recurrence.trim(),
      ),
    );
    await _refresh();
    return bill;
  }

  Future<void> updateBill(Bill bill) async {
    await _repository.updateBill(bill);
    await _refresh();
  }

  /// Deletes the bill and its payment history.
  Future<void> deleteBill(String billId) async {
    await _repository.deleteBill(billId);
    await _refresh();
  }

  /// Makes [memberId] responsible for the bill.
  Future<void> reassign(String billId, String memberId) async {
    final bills = await _repository.fetchBills();
    final bill = bills.firstWhere((b) => b.id == billId);
    await updateBill(bill.copyWith(responsibleId: memberId));
  }

  /// Records a payment for the bill's current due date. On an installment
  /// plan it also counts one more paid installment.
  Future<Payment> recordPayment({
    required String billId,
    required int amount,
    required DateTime paidOn,
    required String paidById,
    String note = '',
  }) async {
    final bills = await _repository.fetchBills();
    final bill = bills.firstWhere((b) => b.id == billId);
    final payment = await _repository.insertPayment(
      Payment(
        id: '',
        billId: billId,
        amount: amount,
        paidOn: DateTime(paidOn.year, paidOn.month, paidOn.day),
        forDueDate: bill.dueDate,
        paidById: paidById,
        note: note.trim(),
      ),
      updatedBill: bill.totalInstallments == null
          ? null
          : bill.copyWith(paidInstallments: bill.paidInstallments + 1),
    );
    await _refresh();
    return payment;
  }

  Future<void> _refresh() async {
    final generation = _generation;
    final bills = await _repository.fetchBills();
    final payments = await _repository.fetchPayments();
    if (generation != _generation || isClosed) return;
    emit(
      BillsState(
        status: LoadStatus.loaded,
        bills: bills,
        payments: payments,
        today: _clock.today,
      ),
    );
  }
}
