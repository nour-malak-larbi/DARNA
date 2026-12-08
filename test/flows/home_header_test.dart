import 'package:darna_app/data/demo_store.dart';
import 'package:darna_app/features/family/data/models/member.dart';
import 'package:darna_app/core/router/app_shell.dart';
import 'package:darna_app/features/bills/presentation/screens/bills_screens.dart';
import 'package:darna_app/features/family/presentation/screens/family_screens.dart';
import 'package:darna_app/features/home/presentation/screens/home_screen.dart';
import 'package:darna_app/features/planner/presentation/screens/planner_screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_app.dart';

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder _sheet(Finder f) =>
    find.descendant(of: find.byKey(const ValueKey('reminders-sheet')), matching: f);

void main() {
  testWidgets('greeting and household chip come from the store',
      (tester) async {
    await pumpWithStore(tester, const HomeScreen());

    expect(find.text('Maya'), findsOneWidget);
    expect(find.text('Larbi household'), findsOneWidget);
    expect(find.text('Nour  household'), findsNothing);
  });

  testWidgets('household chip opens Family Space', (tester) async {
    await pumpWithStore(tester, const AppShell());

    await _tap(tester, find.text('Larbi household'));

    expect(find.byType(FamilySpaceScreen), findsOneWidget);
  });

  testWidgets('"Planner →" opens the calendar', (tester) async {
    await pumpWithStore(tester, const AppShell());

    await _tap(tester, find.text('Planner →'));

    expect(find.byType(PlannerCalendarScreen), findsOneWidget);
  });

  testWidgets('bell shows a dot and lists reminders', (tester) async {
    await pumpWithStore(tester, const HomeScreen());
    expect(find.byKey(const ValueKey('bell-dot')), findsOneWidget);

    await _tap(tester, find.byKey(const ValueKey('home-bell')));

    expect(_sheet(find.text('Reminders')), findsOneWidget);
    expect(_sheet(find.text('Gas is overdue')), findsOneWidget);
    expect(_sheet(find.text('Jun 12 · 2,100 DZD · Omar')), findsOneWidget);
    expect(_sheet(find.text('Electricity due in 2 days')), findsOneWidget);
    expect(_sheet(find.text('Pick up pantry essentials')), findsOneWidget);
    expect(_sheet(find.text('Housing installments due in 12 days')),
        findsNothing); // more than a week away
  });

  testWidgets('tapping a bill reminder opens the bill', (tester) async {
    await pumpWithStore(tester, const AppShell());

    await _tap(tester, find.byKey(const ValueKey('home-bell')));
    await _tap(tester, _sheet(find.text('Gas is overdue')));

    expect(find.byType(BillDetailsScreen), findsOneWidget);
    expect(find.text('GAS · JUNE 2026'), findsOneWidget);
  });

  testWidgets('tapping a task reminder opens the to-do list', (tester) async {
    await pumpWithStore(tester, const AppShell());

    await _tap(tester, find.byKey(const ValueKey('home-bell')));
    await _tap(tester, _sheet(find.text('Pick up pantry essentials')));

    expect(find.byType(TodoListScreen), findsOneWidget);
  });

  testWidgets('no reminders: no dot, calm message', (tester) async {
    final store = DemoStore(
      today: DateTime(2026, 6, 16),
      householdName: 'Test household',
      members: const [
        Member(
          id: 'm1',
          name: 'Maya Larbi',
          email: 'maya@example.com',
          role: MemberRole.owner,
          avatarAsset: 'assets/images/avatar_maya.png',
        ),
      ],
      bills: const [],
      payments: const [],
    );
    await pumpWithStore(tester, const HomeScreen(), store: store);

    expect(find.byKey(const ValueKey('bell-dot')), findsNothing);
    await _tap(tester, find.byKey(const ValueKey('home-bell')));
    expect(_sheet(find.text("You're all caught up.")), findsOneWidget);
  });
}
