import 'package:bloc_test/bloc_test.dart';
import 'package:darna_app/core/config/clock.dart';
import 'package:darna_app/core/constants/load_status.dart';
import 'package:darna_app/core/constants/service_type.dart';
import 'package:darna_app/core/database/seed_data.dart';
import 'package:darna_app/features/bills/data/in_memory_bills_repository.dart';
import 'package:darna_app/features/bills/data/models/bill.dart';
import 'package:darna_app/features/bills/logic/bills_cubit.dart';
import 'package:darna_app/features/bills/logic/bills_state.dart';
import 'package:flutter_test/flutter_test.dart';

BillsCubit _cubit() => BillsCubit(
      InMemoryBillsRepository(
        bills: SeedData.bills(),
        payments: SeedData.payments(),
      ),
      FixedClock(SeedData.today),
    );

void main() {
  late BillsCubit cubit;

  setUp(() async {
    cubit = _cubit();
    await cubit.load();
  });

  tearDown(() => cubit.close());

  blocTest<BillsCubit, BillsState>(
    'load emits loading, then the seeded bills',
    build: _cubit,
    act: (c) => c.load(),
    expect: () => [
      isA<BillsState>().having((s) => s.status, 'status', LoadStatus.loading),
      isA<BillsState>()
          .having((s) => s.status, 'status', LoadStatus.loaded)
          .having((s) => s.bills.length, 'bills', 5),
    ],
  );

  test('bills are sorted by due date', () {
    expect(cubit.state.bills.map((b) => b.id), ['b4', 'b3', 'b1', 'b2', 'b5']);
  });

  test('seeded statuses and month summary', () {
    final s = cubit.state;
    expect(s.statusOf(s.billById('b1')), BillStatus.upcoming);
    expect(s.statusOf(s.billById('b3')), BillStatus.overdue);
    expect(s.statusOf(s.billById('b4')), BillStatus.paid);
    expect(s.monthSummary.totalDue, 56000);
    expect(s.monthSummary.remaining, 21000);
    expect(s.nextUpcomingBill!.id, 'b1');
    expect(s.installmentBill!.id, 'b5');
  });

  test('payments for a bill, newest first, and recent average', () {
    final s = cubit.state;
    expect(s.paymentsFor('b1').map((p) => p.amount), [3700, 3600, 3500]);
    expect(s.recentAverage('b1'), 3600);
    expect(s.paymentsIn(2026, 6).map((p) => p.id), ['p1']);
  });

  test('billsFor lists one member\'s bills', () {
    expect(cubit.state.billsFor('m2').map((b) => b.id), ['b3', 'b1']);
  });

  test('recordPayment marks the bill paid', () async {
    final payment = await cubit.recordPayment(
      billId: 'b1',
      amount: 4800,
      paidOn: DateTime(2026, 6, 16, 10),
      paidById: 'm1',
      note: ' Paid at the post office ',
    );

    final s = cubit.state;
    expect(s.statusOf(s.billById('b1')), BillStatus.paid);
    expect(s.paymentsFor('b1').first.id, payment.id);
    expect(payment.forDueDate, DateTime(2026, 6, 18));
    expect(payment.paidOn, DateTime(2026, 6, 16));
    expect(payment.note, 'Paid at the post office');
    expect(s.nextUpcomingBill!.id, 'b2');
    expect(s.monthSummary.remaining, 16200);
  });

  test('recordPayment on an installment plan counts the installment',
      () async {
    await cubit.recordPayment(
      billId: 'b5',
      amount: 12500,
      paidOn: DateTime(2026, 6, 16),
      paidById: 'm1',
    );
    expect(cubit.state.billById('b5').paidInstallments, 37);
  });

  test('updateBill and reassign replace the bill', () async {
    await cubit.updateBill(
      cubit.state.billById('b2').copyWith(amount: 1700, reference: 'W-77'),
    );
    await cubit.reassign('b2', 'm3');

    final water = cubit.state.billById('b2');
    expect(water.amount, 1700);
    expect(water.reference, 'W-77');
    expect(water.responsibleId, 'm3');
    expect(cubit.state.bills.length, 5);
  });

  test('addBill stores a trimmed upcoming bill in due-date order', () async {
    final bill = await cubit.addBill(
      service: DarnaServiceType.water,
      title: ' Water - flat 2 ',
      amount: 1800,
      dueDate: DateTime(2026, 6, 17, 9, 30),
      responsibleId: 'm2',
      recurrence: '  ',
    );

    final s = cubit.state;
    expect(s.bills.length, 6);
    expect(s.bills[2].id, bill.id);
    expect(bill.title, 'Water - flat 2');
    expect(bill.dueDate, DateTime(2026, 6, 17));
    expect(bill.recurrence, 'Monthly');
    expect(s.statusOf(bill), BillStatus.upcoming);
    expect(s.recentAverage(bill.id), isNull);
    expect(s.monthSummary.totalDue, 57800);
  });

  test('addBill gives every bill a unique id', () async {
    Future<Bill> add() => cubit.addBill(
          service: DarnaServiceType.gas,
          title: 'Gas',
          amount: 100,
          dueDate: DateTime(2026, 6, 30),
          responsibleId: 'm1',
        );
    final a = await add();
    final b = await add();
    expect({a.id, b.id, ...cubit.state.bills.map((b) => b.id)}.length, 7);
  });

  test('deleteBill removes the bill and its payment history', () async {
    expect(cubit.state.paymentsFor('b1'), isNotEmpty);

    await cubit.deleteBill('b1');

    final s = cubit.state;
    expect(s.bills.map((b) => b.id), isNot(contains('b1')));
    expect(s.bills.length, 4);
    expect(s.findBill('b1'), isNull);
    expect(s.payments.where((p) => p.billId == 'b1'), isEmpty);
    // Other bills keep their payments.
    expect(s.payments, isNotEmpty);
    expect(cubit.deleteBill('b1'), throwsStateError);
  });
}
