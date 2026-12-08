import 'package:darna_app/core/config/app_dependencies.dart';
import 'package:darna_app/core/router/app_shell.dart';
import 'package:darna_app/core/widgets/widgets.dart';
import 'package:darna_app/features/bills/presentation/screens/bills_screens.dart';
import 'package:darna_app/features/dashboard/presentation/screens/dashboard_screens.dart';
import 'package:darna_app/features/family/data/models/member.dart';
import 'package:darna_app/features/family/presentation/screens/family_screens.dart';
import 'package:darna_app/features/home/presentation/screens/home_screen.dart';
import 'package:darna_app/features/planner/presentation/screens/planner_screens.dart';
import 'package:darna_app/features/profile/presentation/screens/profile_screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_backend.dart';
import '../helpers/pump_app.dart';
import '../helpers/test_database.dart';

/// With real accounts the phone starts empty: no demo bills, tasks or
/// members. Every screen must work with only the new account.
void main() {
  late FakeServer server;

  setUp(() => server = FakeServer());

  Future<TestHousehold> newAccount() async {
    final store = TestHousehold.seeded(backend: server.phone());
    await store.ready;
    await store.auth.register(
        name: 'Amina Benali', email: 'amina@x.dz', password: 'secret123');
    await store.family.load();
    return store;
  }

  test('a new account starts with no demo data', () async {
    final s = await newAccount();
    expect(s.bills, isEmpty);
    expect(s.tasks, isEmpty);
    expect(s.members, hasLength(1));
    expect(s.me.name, 'Amina Benali');
    expect(s.me.role, MemberRole.owner);
    expect(s.family.state.householdName, 'Benali household');
    expect(server.households.values, ['Benali household']);
  });

  test('on the phone, the real-accounts database starts empty', () async {
    final db = await openTestDatabase(demo: false);
    addTearDown(db.close);
    final deps = AppDependencies.sqlite(db, backend: server.phone());
    expect(await deps.family.fetchMembers(), isEmpty);
    expect(await deps.family.fetchHouseholdName(), '');
    expect(await deps.bills.fetchBills(), isEmpty);
    expect(await deps.tasks.fetchTasks(), isEmpty);
  });

  final screens = <String, Widget>{
    'Home': const HomeScreen(),
    'All bills': const AllBillsScreen(),
    'Choose service': const ChooseServiceScreen(),
    'Add bill': const AddBillScreen(),
    'Dashboard': const DashboardScreen(),
    'Financial details': const FinancialDetailsScreen(),
    'Family space': const FamilySpaceScreen(),
    'Assign responsibility': const AssignResponsibilityScreen(),
    'Invite member': const InviteMemberScreen(),
    'Planner calendar': const PlannerCalendarScreen(),
    'To-do list': const TodoListScreen(),
    'Create task': const CreateTaskScreen(),
    'Profile': const ProfileScreen(),
    'Settings': const SettingsScreen(),
  };
  for (final entry in screens.entries) {
    testWidgets('${entry.key} works with no data', (tester) async {
      final s = await newAccount();
      await pumpWithStore(tester, entry.value, store: s);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the first bill and task can be added', (tester) async {
    final s = await newAccount();
    await s.addBill(
      service: DarnaServiceType.water,
      title: 'Water',
      amount: 1200,
      dueDate: DateTime.now().add(const Duration(days: 3)),
      responsibleId: s.me.id,
    );
    await s.addTask(
      title: 'Buy bread',
      dueDate: DateTime.now(),
      assigneeId: s.me.id,
    );
    await pumpWithStore(tester, const AppShell(), store: s);
    expect(find.text('Your services'), findsOneWidget);
    expect(s.bills, hasLength(1));
    expect(s.tasks, hasLength(1));
  });
}
