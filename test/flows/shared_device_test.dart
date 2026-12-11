import 'dart:io';

import 'package:darna_app/core/config/app_dependencies.dart';
import 'package:darna_app/core/database/app_database.dart';
import 'package:darna_app/core/database/seed_data.dart';
import 'package:darna_app/core/widgets/widgets.dart';
import 'package:darna_app/features/bills/data/models/bill.dart';
import 'package:darna_app/features/family/data/models/member.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../helpers/fake_backend.dart';
import '../helpers/pump_app.dart';
import '../helpers/test_database.dart';

/// Several real accounts on one phone: each has its own household there,
/// so a new account never lands in the household of the one before.
void main() {
  late FakeServer server;

  setUp(() => server = FakeServer());

  /// What the app does when the account changes (`DarnaAppView`).
  Future<void> accountChanged(TestHousehold s) async {
    await Future.wait([
      s.family.load(),
      s.billsCubit.reload(),
      s.tasksCubit.reload(),
    ]);
  }

  group('one phone, two accounts', () {
    late TestHousehold phone;

    setUp(() async {
      phone = TestHousehold.seeded(backend: server.phone());
      await phone.ready;
      await phone.auth.register(
        name: 'Amina Benali',
        email: 'amina@x.dz',
        password: 'secret123',
      );
      await accountChanged(phone);
      await phone.addBill(
        service: DarnaServiceType.electricity,
        title: 'Amina electricity',
        amount: 3000,
        dueDate: DateTime.now().add(const Duration(days: 5)),
        responsibleId: phone.me.id,
      );
      await phone.addTask(
        title: 'Amina task',
        dueDate: DateTime.now(),
        assigneeId: phone.me.id,
      );
      await phone.inviteMember(name: 'Samira', email: 'samira@x.dz');
      await phone.auth.signOut();
    });

    test('a new account starts with its own empty household', () async {
      await phone.auth.register(
        name: 'Karim Haddad',
        email: 'karim@x.dz',
        password: 'secret123',
      );
      await accountChanged(phone);

      expect(phone.family.state.householdName, 'Haddad household');
      expect(phone.members.map((m) => m.name), ['Karim Haddad']);
      expect(phone.me.role, MemberRole.owner);
      expect(phone.bills, isEmpty);
      expect(phone.tasks, isEmpty);
      expect(
        server.households.values,
        unorderedEquals(['Benali household', 'Haddad household']),
      );
    });

    test('signing back in shows the first account its own household', () async {
      await phone.auth.register(
        name: 'Karim Haddad',
        email: 'karim@x.dz',
        password: 'secret123',
      );
      await accountChanged(phone);
      await phone.addBill(
        service: DarnaServiceType.water,
        title: 'Karim water',
        amount: 900,
        dueDate: DateTime.now().add(const Duration(days: 2)),
        responsibleId: phone.me.id,
      );
      await phone.auth.signOut();

      await phone.auth.signIn(login: 'amina@x.dz', password: 'secret123');
      await accountChanged(phone);

      expect(phone.family.state.householdName, 'Benali household');
      expect(phone.members.map((m) => m.name), ['Amina Benali', 'Samira']);
      expect(phone.me.name, 'Amina Benali');
      expect(phone.bills.map((b) => b.title), ['Amina electricity']);
      expect(phone.tasks.map((t) => t.title), ['Amina task']);
    });

    test(
      'an invite code still brings the new account into the household',
      () async {
        await phone.auth.signIn(login: 'amina@x.dz', password: 'secret123');
        await accountChanged(phone);
        final code = phone.members.singleWhere((m) => m.isPending).inviteCode!;
        await phone.auth.signOut();

        await phone.auth.register(
          name: 'Samira Benali',
          email: 'samira@x.dz',
          password: 'secret123',
        );
        await accountChanged(phone);
        expect(phone.members, hasLength(1));
        await phone.family.joinHousehold(code);

        expect(phone.family.state.householdName, 'Benali household');
        expect(
          phone.members.map((m) => m.name),
          unorderedEquals(['Amina Benali', 'Samira Benali']),
        );
        // Bills and tasks stay on the phone that made them.
        expect(phone.bills, isEmpty);
      },
    );
  });

  test('on SQLite, each account keeps its own household', () async {
    final db = await openTestDatabase(demo: false);
    addTearDown(db.close);
    final deps = AppDependencies.sqlite(db, backend: server.phone());

    final amina = await deps.auth.register(
      name: 'Amina Benali',
      email: 'amina@x.dz',
      password: 'secret123',
    );
    await deps.bills.insertBill(
      Bill(
        id: '',
        service: DarnaServiceType.gas,
        title: 'Amina gas',
        amount: 1500,
        dueDate: DateTime(2026, 12, 20),
        responsibleId: amina,
      ),
    );
    await deps.auth.signOut();

    await deps.auth.register(
      name: 'Karim Haddad',
      email: 'karim@x.dz',
      password: 'secret123',
    );
    expect(await deps.family.fetchHouseholdName(), 'Haddad household');
    expect((await deps.family.fetchMembers()).map((m) => m.name), [
      'Karim Haddad',
    ]);
    expect(await deps.bills.fetchBills(), isEmpty);
    await deps.auth.signOut();

    await deps.auth.signIn(login: 'amina@x.dz', password: 'secret123');
    expect(await deps.family.fetchHouseholdName(), 'Benali household');
    expect((await deps.family.fetchMembers()).map((m) => m.name), [
      'Amina Benali',
    ]);
    expect((await deps.bills.fetchBills()).map((b) => b.title), ['Amina gas']);
  });

  test('a file from before the change is split between the accounts', () async {
    // Both accounts exist online, each with its own household.
    for (final (name, email) in [
      ('Amina Benali', 'amina@x.dz'),
      ('Karim Haddad', 'karim@x.dz'),
    ]) {
      final other = TestHousehold.seeded(backend: server.phone());
      await other.ready;
      await other.auth.register(
        name: name,
        email: email,
        password: 'secret123',
      );
    }
    final aminaId = server.accounts['amina@x.dz']!.id;
    final karimId = server.accounts['karim@x.dz']!.id;

    // Version 1: one household that every account on the phone shared.
    sqfliteFfiInit();
    final dir = await Directory.systemTemp.createTemp('darna_upgrade');
    addTearDown(() => dir.delete(recursive: true));
    final path = p.join(dir.path, AppDatabase.accountFileName);
    final old = await AppDatabase.open(
      installDay: SeedData.today,
      demo: false,
      factory: databaseFactoryFfi,
      path: path,
    );
    const h = SeedData.householdId;
    await old.update('household', {'name': 'Benali household'});
    for (final m in [
      Member(
        id: 'm-amina',
        name: 'Amina Benali',
        email: 'amina@x.dz',
        role: MemberRole.owner,
        avatarAsset: 'a.png',
        remoteUserId: aminaId,
      ),
      Member(
        id: 'm-karim',
        name: 'Karim Haddad',
        email: 'karim@x.dz',
        role: MemberRole.owner,
        avatarAsset: 'a.png',
        remoteUserId: karimId,
      ),
    ]) {
      await old.insert('members', m.toMap(householdId: h));
    }
    await old.insert(
      'bills',
      Bill(
        id: 'b-amina',
        service: DarnaServiceType.water,
        title: 'Amina water',
        amount: 800,
        dueDate: DateTime(2026, 12, 20),
        responsibleId: 'm-amina',
      ).toMap(householdId: h),
    );
    await old.execute('DROP INDEX idx_household_account');
    await old.execute('ALTER TABLE household DROP COLUMN account_id');
    await old.setVersion(1);
    await old.close();

    final db = await AppDatabase.open(
      installDay: SeedData.today,
      demo: false,
      factory: databaseFactoryFfi,
      path: path,
    );
    addTearDown(db.close);
    expect(await db.getVersion(), AppDatabase.version);
    final deps = AppDependencies.sqlite(db, backend: server.phone());

    // The household goes to the account that made it; Karim, who is not
    // in Amina's online household, is no longer listed there.
    await deps.auth.signIn(login: 'amina@x.dz', password: 'secret123');
    expect(await deps.family.fetchHouseholdName(), 'Benali household');
    expect((await deps.family.fetchMembers()).map((m) => m.name), [
      'Amina Benali',
    ]);
    expect((await deps.bills.fetchBills()).map((b) => b.title), [
      'Amina water',
    ]);
    await deps.auth.signOut();

    await deps.auth.signIn(login: 'karim@x.dz', password: 'secret123');
    expect(await deps.family.fetchHouseholdName(), 'Haddad household');
    expect((await deps.family.fetchMembers()).map((m) => m.name), [
      'Karim Haddad',
    ]);
    expect(await deps.bills.fetchBills(), isEmpty);
  });
}
