import 'package:darna_app/features/planner/presentation/screens/planner_screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_app.dart';

/// The Planner tab shows a month calendar above the task list; tapping a
/// day shows that day's tasks (demo household, today = 16 June 2026).
void main() {
  Future<void> tapDay(WidgetTester tester, String id) async {
    await tester.ensureVisible(find.byKey(ValueKey('day-$id')));
    await tester.tap(find.byKey(ValueKey('day-$id')));
    await tester.pumpAndSettle();
  }

  testWidgets('the calendar shows the month with dots on task days',
      (tester) async {
    await pumpWithStore(tester, const TodoListScreen());

    expect(find.byKey(const ValueKey('todo-calendar')), findsOneWidget);
    expect(find.text('June 2026'), findsOneWidget);
    expect(find.byKey(const ValueKey('dot-2026-06-17')), findsOneWidget);
    expect(find.byKey(const ValueKey('dot-2026-06-19')), findsOneWidget);
    expect(find.byKey(const ValueKey('dot-2026-06-15')), findsNothing);
    // Every task is listed until a day is chosen.
    expect(find.text('Check meter reading'), findsOneWidget);
    expect(find.text('Prepare building documents'), findsOneWidget);
  });

  testWidgets('tapping a day lists only its tasks; "Show all" goes back',
      (tester) async {
    await pumpWithStore(tester, const TodoListScreen());

    await tapDay(tester, '2026-06-17');
    expect(find.byKey(const ValueKey('todo-day-section')), findsOneWidget);
    expect(find.text('Check meter reading'), findsOneWidget);
    expect(find.text('Prepare building documents'), findsNothing);

    await tapDay(tester, '2026-06-15');
    expect(find.text('Nothing planned for June 15.'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('todo-show-all')));
    await tester.tap(find.byKey(const ValueKey('todo-show-all')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('todo-day-section')), findsNothing);
    expect(find.text('Prepare building documents'), findsOneWidget);
  });

  testWidgets('tapping the chosen day again shows every task',
      (tester) async {
    await pumpWithStore(tester, const TodoListScreen());
    await tapDay(tester, '2026-06-19');
    expect(find.text('Check meter reading'), findsNothing);
    await tapDay(tester, '2026-06-19');
    expect(find.text('Check meter reading'), findsOneWidget);
  });

  testWidgets('a task can be ticked from the day view', (tester) async {
    final store = await pumpWithStore(tester, const TodoListScreen());
    await tapDay(tester, '2026-06-17');
    final task =
        store.tasks.firstWhere((t) => t.title == 'Check meter reading');
    expect(task.isDone, isFalse);

    await tester.tap(find.text('Check meter reading'));
    await tester.pumpAndSettle();
    expect(store.taskById(task.id).isDone, isTrue);
    // Still on the chosen day.
    expect(find.byKey(const ValueKey('todo-day-section')), findsOneWidget);
  });

  testWidgets('next month has no dots and the list still works',
      (tester) async {
    await pumpWithStore(tester, const TodoListScreen());
    await tester.tap(find.byKey(const ValueKey('next-month')));
    await tester.pumpAndSettle();
    expect(find.text('July 2026'), findsOneWidget);
    expect(find.byKey(const ValueKey('dot-2026-07-17')), findsNothing);
    expect(find.text('Check meter reading'), findsOneWidget);
  });
}
