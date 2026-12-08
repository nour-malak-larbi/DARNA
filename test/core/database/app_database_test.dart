import 'package:darna_app/core/database/seed_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../helpers/test_database.dart';

void main() {
  late Database db;

  setUp(() async => db = await openTestDatabase());
  tearDown(() => db.close());

  test('creates every table', () async {
    final rows = await db.query(
      'sqlite_master',
      columns: ['name'],
      where: "type = 'table' AND name NOT LIKE 'sqlite_%'",
    );
    expect(rows.map((r) => r['name']), containsAll([
      'household',
      'members',
      'bills',
      'payments',
      'tasks',
      'settings',
      'holidays_cache',
    ]));
  });

  test('foreign keys are on', () async {
    final rows = await db.rawQuery('PRAGMA foreign_keys');
    expect(rows.single.values.single, 1);
  });

  test('inserts the demo household', () async {
    Future<int> count(String table) async =>
        (await db.rawQuery('SELECT COUNT(*) AS n FROM $table')).single['n']
            as int;
    expect(await count('household'), 1);
    expect(await count('members'), 3);
    expect(await count('bills'), 5);
    expect(await count('payments'), 8);
    expect(await count('tasks'), 5);
  });

  test('deleting a bill deletes its payments', () async {
    await db.delete('bills', where: 'id = ?', whereArgs: ['b1']);
    final left = await db.query('payments', where: 'bill_id = ?', whereArgs: ['b1']);
    expect(left, isEmpty);
  });

  test('rejects a payment for a bill that does not exist', () async {
    expect(
      () => db.insert('payments', {
        'id': 'x',
        'bill_id': 'nope',
        'amount': 10,
        'paid_on': '2026-06-16',
        'for_due_date': '2026-06-16',
        'paid_by_id': 'm1',
      }),
      throwsA(isA<DatabaseException>()),
    );
  });

  test('seed dates follow the install day', () async {
    await db.close();
    db = await openTestDatabase(installDay: DateTime(2026, 12, 8));
    final electricity =
        (await db.query('bills', where: 'id = ?', whereArgs: ['b1'])).single;
    // 16 June -> 18 June becomes 8 Dec -> 10 Dec.
    expect(electricity['due_date'], '2026-12-10');
    expect(SeedData.billsOn(DateTime(2027, 3, 1)).first.dueDate,
        DateTime(2027, 3, 3));
  });
}
