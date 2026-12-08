import 'package:darna_app/features/planner/data/holidays_repository.dart';
import 'package:darna_app/features/planner/data/models/public_holiday.dart';
import 'package:darna_app/features/planner/presentation/screens/planner_screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_app.dart';

/// Public holidays on the Planner calendars (demo household, today =
/// 16 June 2026).
void main() {
  final holidays = StaticHolidaysRepository([
    PublicHoliday(date: DateTime(2026, 5, 1), name: 'Labour Day'),
    PublicHoliday(date: DateTime(2026, 7, 5), name: 'Independence Day'),
    PublicHoliday(date: DateTime(2027, 1, 1), name: "New Year's Day"),
  ]);

  Future<void> tapKey(WidgetTester tester, String key) async {
    await tester.ensureVisible(find.byKey(ValueKey(key)));
    await tester.tap(find.byKey(ValueKey(key)));
    await tester.pumpAndSettle();
  }

  testWidgets('Planner tab: holiday dots, and the name on the day',
      (tester) async {
    await pumpWithStore(tester, const TodoListScreen(),
        store: TestHousehold.seeded(holidays: holidays));

    // The legend explains the red dots once holidays are loaded.
    expect(find.text('Public holiday'), findsOneWidget);
    await tapKey(tester, 'next-month');
    expect(find.text('July 2026'), findsOneWidget);
    expect(find.byKey(const ValueKey('holiday-2026-07-05')), findsOneWidget);
    expect(find.byKey(const ValueKey('holiday-2026-07-06')), findsNothing);

    await tapKey(tester, 'day-2026-07-05');
    expect(find.byKey(const ValueKey('todo-holiday')), findsOneWidget);
    expect(find.text('Public holiday · Independence Day'), findsOneWidget);

    await tapKey(tester, 'day-2026-07-06');
    expect(find.byKey(const ValueKey('todo-holiday')), findsNothing);
  });

  testWidgets('Planner tab: going to next year loads its holidays',
      (tester) async {
    final store = TestHousehold.seeded(holidays: holidays);
    await pumpWithStore(tester, const TodoListScreen(), store: store);
    expect(store.holidaysCubit.state.byYear.keys, [2026]);

    for (var i = 0; i < 7; i++) {
      await tapKey(tester, 'next-month');
    }
    expect(find.text('January 2027'), findsOneWidget);
    expect(store.holidaysCubit.state.byYear.keys, containsAll([2026, 2027]));
    expect(find.byKey(const ValueKey('holiday-2027-01-01')), findsOneWidget);
  });

  testWidgets('Planner calendar: the next holidays are in "Coming up"',
      (tester) async {
    // Nothing else planned, so "Coming up" (3 items) shows the holidays.
    await pumpWithStore(tester, const PlannerCalendarScreen(),
        store: TestHousehold(
            bills: const [], tasks: const [], holidays: holidays));

    final comingUp = find.byKey(const ValueKey('coming-up-card'));
    expect(
        find.descendant(of: comingUp, matching: find.text('Independence Day')),
        findsOneWidget);
    // Past holidays are not "coming up".
    expect(find.descendant(of: comingUp, matching: find.text('Labour Day')),
        findsNothing);
  });

  testWidgets('Planner calendar: the holiday is in the day list',
      (tester) async {
    await pumpWithStore(tester, const PlannerCalendarScreen(),
        store: TestHousehold.seeded(holidays: holidays));

    await tapKey(tester, 'next-month');
    await tapKey(tester, 'day-2026-07-05');
    final dayCard = find.byKey(const ValueKey('selected-day-card'));
    expect(
        find.descendant(of: dayCard, matching: find.text('Independence Day')),
        findsOneWidget);
    expect(find.descendant(of: dayCard, matching: find.text('HOLIDAY')),
        findsOneWidget);
    // A holiday gets the red dot, not the gold "planned" one.
    expect(find.byKey(const ValueKey('holiday-2026-07-05')), findsOneWidget);
    expect(find.byKey(const ValueKey('dot-2026-07-05')), findsNothing);
  });

  testWidgets('Arabic: the holiday name is translated', (tester) async {
    await pumpWithStore(tester, const TodoListScreen(),
        store: TestHousehold.seeded(holidays: holidays),
        locale: const Locale('ar'));
    await tapKey(tester, 'next-month');
    await tapKey(tester, 'day-2026-07-05');
    expect(find.text('عطلة رسمية · عيد الاستقلال'), findsOneWidget);
  });
}
