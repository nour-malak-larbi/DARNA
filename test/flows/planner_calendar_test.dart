import 'package:darna_app/features/planner/presentation/screens/planner_screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_app.dart';

Finder _day(int month, int day) => find.byKey(
    ValueKey('day-2026-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}'));

Finder _dot(int month, int day) => find.byKey(
    ValueKey('dot-2026-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}'));

Finder _selectedCard() => find.byKey(const ValueKey('selected-day-card'));

Finder _comingUp() => find.byKey(const ValueKey('coming-up-card'));

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('opens on the current month with today selected',
      (tester) async {
    await pumpWithStore(tester, const PlannerCalendarScreen());

    expect(find.text('June 2026'), findsOneWidget);
    expect(find.text('Outlined: today, Jun 16'), findsOneWidget);
    expect(
      find.descendant(of: _selectedCard(), matching: find.text('June 16 · Today')),
      findsOneWidget,
    );
    expect(
      find.descendant(
          of: _selectedCard(), matching: find.text('Pick up pantry essentials')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: _selectedCard(), matching: find.text('Lina · Open')),
      findsOneWidget,
    );
  });

  testWidgets('days with bills or tasks get a dot', (tester) async {
    await pumpWithStore(tester, const PlannerCalendarScreen());

    expect(_dot(6, 18), findsOneWidget); // Electricity
    expect(_dot(6, 17), findsOneWidget); // Check meter reading
    expect(_dot(6, 25), findsNothing);
  });

  testWidgets('selecting a day lists its bills', (tester) async {
    await pumpWithStore(tester, const PlannerCalendarScreen());

    await _tap(tester, _day(6, 18));

    expect(
      find.descendant(of: _selectedCard(), matching: find.text('Electricity due')),
      findsOneWidget,
    );
    expect(
      find.descendant(
          of: _selectedCard(), matching: find.text('4,800 DZD · Omar · Unpaid')),
      findsOneWidget,
    );
  });

  testWidgets('an empty day says so', (tester) async {
    await pumpWithStore(tester, const PlannerCalendarScreen());

    await _tap(tester, _day(6, 25));

    expect(find.text('Nothing planned for June 25.'), findsOneWidget);
  });

  testWidgets('coming up lists the next open items after today',
      (tester) async {
    await pumpWithStore(tester, const PlannerCalendarScreen());

    for (final title in [
      'Check meter reading',
      'Electricity due',
      'Prepare building documents',
    ]) {
      expect(find.descendant(of: _comingUp(), matching: find.text(title)),
          findsOneWidget,
          reason: title);
    }
    expect(
      find.descendant(
          of: _comingUp(), matching: find.text('Pick up pantry essentials')),
      findsNothing,
    );
  });

  testWidgets('month navigation', (tester) async {
    await pumpWithStore(tester, const PlannerCalendarScreen());

    await _tap(tester, find.byKey(const ValueKey('next-month')));
    expect(find.text('July 2026'), findsOneWidget);

    await _tap(tester, find.byKey(const ValueKey('previous-month')));
    await _tap(tester, find.byKey(const ValueKey('previous-month')));
    expect(find.text('May 2026'), findsOneWidget);
    expect(_dot(5, 18), findsOneWidget); // May electricity was paid
  });

  testWidgets('new tasks show up on the calendar', (tester) async {
    final store = await pumpWithStore(tester, const PlannerCalendarScreen());

    await store.addTask(
      title: 'Family dinner',
      dueDate: DateTime(2026, 6, 25),
      assigneeId: 'm1',
      category: 'Event',
    );
    await tester.pumpAndSettle();
    await _tap(tester, _day(6, 25));

    expect(_dot(6, 25), findsOneWidget);
    expect(
      find.descendant(of: _selectedCard(), matching: find.text('Family dinner')),
      findsOneWidget,
    );
  });

  testWidgets('tapping a bill opens it; Add Event creates', (tester) async {
    String? openedBill;
    var added = 0;
    await pumpWithStore(
      tester,
      PlannerCalendarScreen(
        onBillTap: (id) => openedBill = id,
        onAddEvent: () => added++,
      ),
    );

    await _tap(tester, _day(6, 18));
    await _tap(
      tester,
      find.descendant(of: _selectedCard(), matching: find.text('Electricity due')),
    );
    expect(openedBill, 'b1');

    await _tap(tester, find.text('Add Event'));
    expect(added, 1);
  });
}
