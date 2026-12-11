import 'package:darna_app/core/config/app_dependencies.dart';
import 'package:darna_app/core/config/clock.dart';
import 'package:darna_app/core/constants/service_type.dart';
import 'package:darna_app/core/database/seed_data.dart';
import 'package:darna_app/features/bills/data/models/bill.dart';
import 'package:darna_app/features/bills/logic/bills_cubit.dart';
import 'package:darna_app/features/family/data/models/member.dart';
import 'package:darna_app/features/family/logic/family_cubit.dart';
import 'package:darna_app/features/planner/logic/tasks_cubit.dart';
import 'package:darna_app/features/profile/data/models/app_settings.dart';
import 'package:darna_app/features/profile/logic/settings_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../helpers/test_database.dart';

/// The Cubits on top of the SQLite repositories: the same stack the app runs.
void main() {
  late Database db;
  late AppDependencies deps;

  setUp(() async {
    db = await openTestDatabase();
    deps = AppDependencies.sqlite(db, clock: FixedClock(SeedData.today));
  });
  tearDown(() => db.close());

  test('bills load with the same statuses and totals as in memory', () async {
    final cubit = BillsCubit(deps.bills, deps.clock);
    await cubit.load();
    final s = cubit.state;
    expect(s.bills.map((b) => b.id), ['b4', 'b3', 'b1', 'b2', 'b5']);
    expect(s.statusOf(s.billById('b3')), BillStatus.overdue);
    expect(s.monthSummary.remaining, 21000);
    expect(s.recentAverage('b1'), 3600);
  });

  test('a new bill and a payment are stored', () async {
    final cubit = BillsCubit(deps.bills, deps.clock);
    await cubit.load();
    final bill = await cubit.addBill(
      service: DarnaServiceType.gas,
      title: 'Gas - shop',
      amount: 2500,
      dueDate: DateTime(2026, 6, 25),
      responsibleId: 'm2',
    );
    await cubit.recordPayment(
      billId: bill.id,
      amount: 2500,
      paidOn: DateTime(2026, 6, 16),
      paidById: 'm1',
    );

    // A second Cubit reads only from the database.
    final fresh = BillsCubit(deps.bills, deps.clock);
    await fresh.load();
    expect(fresh.state.billById(bill.id).title, 'Gas - shop');
    expect(fresh.state.statusOf(fresh.state.billById(bill.id)), BillStatus.paid);
  });

  test('an installment payment saves the payment and the count together',
      () async {
    final cubit = BillsCubit(deps.bills, deps.clock);
    await cubit.load();
    await cubit.recordPayment(
      billId: 'b5',
      amount: 12500,
      paidOn: DateTime(2026, 6, 16),
      paidById: 'm1',
    );
    final row = (await db.query('bills', where: 'id = ?', whereArgs: ['b5'])).single;
    expect(row['paid_installments'], 37);
    expect(cubit.state.paymentsFor('b5').length, 2);
  });

  test('a failed installment update also cancels the payment', () async {
    final before = await deps.bills.fetchPayments();
    final ghost = Bill(
      id: 'missing',
      service: DarnaServiceType.rent,
      title: 'Ghost',
      amount: 1,
      dueDate: DateTime(2026, 6, 1),
      responsibleId: 'm1',
    );
    final payment = (await deps.bills.fetchPayments()).first;
    await expectLater(
      deps.bills.insertPayment(payment, updatedBill: ghost),
      throwsStateError,
    );
    expect((await deps.bills.fetchPayments()).length, before.length);
  });

  test('tasks: add and toggle are stored', () async {
    final cubit = TasksCubit(deps.tasks, deps.clock);
    await cubit.load();
    final task = await cubit.addTask(
      title: 'Buy bread',
      dueDate: DateTime(2026, 6, 17),
      assigneeId: 'm3',
    );
    await cubit.toggleTask('t1');

    final fresh = TasksCubit(deps.tasks, deps.clock);
    await fresh.load();
    expect(fresh.state.taskById(task.id).title, 'Buy bread');
    expect(fresh.state.taskById('t1').completedOn, DateTime(2026, 6, 16));
    expect(fresh.state.openTaskCount, 3);
  });

  test('deleting a bill and a task is stored, payments go with the bill',
      () async {
    final bills = BillsCubit(deps.bills, deps.clock);
    await bills.load();
    expect(bills.state.paymentsFor('b1'), isNotEmpty);
    await bills.deleteBill('b1');
    final tasks = TasksCubit(deps.tasks, deps.clock);
    await tasks.load();
    await tasks.deleteTask('t1');

    final freshBills = BillsCubit(deps.bills, deps.clock);
    await freshBills.load();
    expect(freshBills.state.findBill('b1'), isNull);
    expect(
        (await db.query('payments', where: 'bill_id = ?', whereArgs: ['b1'])),
        isEmpty);
    final freshTasks = TasksCubit(deps.tasks, deps.clock);
    await freshTasks.load();
    expect(freshTasks.state.tasks.map((t) => t.id), isNot(contains('t1')));
  });

  test('family: invite, profile edit and demo sign-in are stored', () async {
    final cubit = FamilyCubit(deps.family, deps.auth);
    await cubit.load();
    expect(cubit.state.members.first.role, MemberRole.owner);

    final invited =
        await cubit.inviteMember(name: 'Samira', email: 'samira@x.dz');
    await deps.auth.signIn(login: 'omar.larbi@example.com', password: 'x');
    await cubit.load();
    await cubit.updateProfile(
      name: 'Omar L.',
      email: 'omar.larbi@example.com',
      phone: '0555',
    );

    final members = await deps.family.fetchMembers();
    expect(members.last.id, invited.id);
    expect(members.last.inviteCode, matches(RegExp(r'^DARNA-[A-Z0-9]{4}$')));
    expect(members.firstWhere((m) => m.id == 'm2').name, 'Omar L.');
    expect(await deps.family.fetchHouseholdName(), 'Larbi household');
  });

  test('settings are stored', () async {
    final cubit = SettingsCubit(deps.settings);
    await cubit.load();
    expect(cubit.state, const AppSettings());

    await cubit.setToggle(SettingsToggle.weeklySummary, true);
    await cubit.setLocale('ar');

    final fresh = SettingsCubit(deps.settings);
    await fresh.load();
    expect(fresh.state.isOn(SettingsToggle.weeklySummary), isTrue);
    expect(fresh.state.languageCode, 'ar');
  });
}
