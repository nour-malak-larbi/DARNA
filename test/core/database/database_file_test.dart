import 'dart:io';

import 'package:darna_app/core/config/app_dependencies.dart';
import 'package:darna_app/core/config/clock.dart';
import 'package:darna_app/core/constants/service_type.dart';
import 'package:darna_app/core/database/app_database.dart';
import 'package:darna_app/core/database/seed_data.dart';
import 'package:darna_app/features/bills/data/models/bill.dart';
import 'package:darna_app/features/bills/logic/bills_cubit.dart';
import 'package:darna_app/features/planner/logic/tasks_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// The database as a real file through FFI, the engine the Windows app uses:
/// what is saved is still there after the app is closed and opened again.
void main() {
  late Directory folder;

  setUp(() async {
    sqfliteFfiInit();
    folder = await Directory.systemTemp.createTemp('darna_db_test');
  });
  tearDown(() => folder.delete(recursive: true));

  Future<Database> open(String file, {required bool demo}) => AppDatabase.open(
        installDay: SeedData.today,
        demo: demo,
        factory: databaseFactoryFfi,
        path: p.join(folder.path, file),
      );

  for (final demo in [true, false]) {
    final file = demo ? AppDatabase.fileName : AppDatabase.accountFileName;

    test('$file: bills and tasks survive closing and reopening', () async {
      final clock = FixedClock(SeedData.today);

      // First run: add a bill, pay it, add a task and tick it.
      var db = await open(file, demo: demo);
      var deps = AppDependencies.sqlite(db, clock: clock);
      final meId = (await deps.family.fetchMembers()).firstOrNull?.id;
      final responsible = meId ?? await _addMember(db);
      final bills = BillsCubit(deps.bills, clock);
      await bills.load();
      final bill = await bills.addBill(
        service: DarnaServiceType.electricity,
        title: 'Electricity',
        amount: 4800,
        dueDate: DateTime(2026, 6, 20),
        responsibleId: responsible,
      );
      await bills.recordPayment(
        billId: bill.id,
        amount: 4800,
        paidOn: SeedData.today,
        paidById: responsible,
      );
      final tasks = TasksCubit(deps.tasks, clock);
      await tasks.load();
      await tasks.addTask(
        title: 'Buy bread',
        dueDate: SeedData.today,
        assigneeId: responsible,
        category: 'Purchase',
      );
      final task = tasks.state.tasks.firstWhere((t) => t.title == 'Buy bread');
      await tasks.toggleTask(task.id);
      await db.close();

      // Second run: a new connection to the same file.
      db = await open(file, demo: demo);
      deps = AppDependencies.sqlite(db, clock: clock);
      final reopenedBills = BillsCubit(deps.bills, clock);
      await reopenedBills.load();
      final reopenedTasks = TasksCubit(deps.tasks, clock);
      await reopenedTasks.load();

      final saved = reopenedBills.state.billById(bill.id);
      expect(saved.title, 'Electricity');
      expect(reopenedBills.state.statusOf(saved), BillStatus.paid);
      expect(
        reopenedTasks.state.tasks.firstWhere((t) => t.id == task.id).isDone,
        isTrue,
      );
      await db.close();
    });
  }

  test('reopening the demo file does not add the demo data twice', () async {
    var db = await open(AppDatabase.fileName, demo: true);
    final before = (await db.query('bills')).length;
    await db.close();

    db = await open(AppDatabase.fileName, demo: true);
    expect((await db.query('bills')).length, before);
    await db.close();
  });
}

/// The real-accounts file starts with no members; add one to own the data.
Future<String> _addMember(Database db) async {
  await db.insert('members', {
    'id': 'me',
    'household_id': SeedData.householdId,
    'name': 'Maya',
    'email': 'maya@example.com',
    'phone': '',
    'role': 'owner',
    'avatar_asset': '',
    'is_pending': 0,
  });
  return 'me';
}
