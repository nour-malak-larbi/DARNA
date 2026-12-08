import 'package:darna_app/data/demo_store.dart';
import 'package:darna_app/core/router/app_shell.dart';
import 'package:darna_app/features/home/presentation/screens/home_screen.dart';
import 'package:darna_app/features/planner/presentation/screens/planner_screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_app.dart';

Finder _field(String key) => find.byKey(ValueKey(key));

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// The filter tabs sit above the task rows, so the first match is the tab.
Finder _filterTab(String label) => find.text(label).first;

void main() {
  group('To-do list', () {
    testWidgets('shows seeded tasks by section', (tester) async {
      await pumpWithStore(tester, const TodoListScreen());

      expect(find.text('3 things to do. Many hands to help.'), findsOneWidget);
      expect(find.text('Today · June 16'), findsOneWidget);
      expect(find.text('Today · purchase · Lina'), findsOneWidget);
      expect(find.text('Jun 17 · task · Omar'), findsOneWidget);
      expect(find.text('Completed Jun 12 · Omar'), findsOneWidget);
      expect(
        find.text(
            '2 household tasks completed this month. Thanks for keeping things moving.'),
        findsOneWidget,
      );
    });

    testWidgets('completing a task moves it to Completed', (tester) async {
      final store = await pumpWithStore(tester, const TodoListScreen());

      await _tap(tester, find.text('Pick up pantry essentials'));

      expect(store.taskById('t1').isDone, isTrue);
      expect(find.text('Completed Jun 16 · Lina'), findsOneWidget);
      expect(find.text('2 things to do. Many hands to help.'), findsOneWidget);
      expect(find.text('Today · June 16'), findsNothing);
    });

    testWidgets('reopening a past task shows it as overdue', (tester) async {
      await pumpWithStore(tester, const TodoListScreen());

      await _tap(tester, find.text('Compare electricity statements'));

      expect(find.text('Overdue · Jun 12 · task · Omar'), findsOneWidget);
      expect(find.text('4 things to do. Many hands to help.'), findsOneWidget);
    });

    testWidgets('Mine shows only my tasks', (tester) async {
      await pumpWithStore(tester, const TodoListScreen());

      await _tap(tester, _filterTab('Mine'));

      expect(find.text('Prepare building documents'), findsOneWidget);
      expect(find.text('Upload rent receipt'), findsOneWidget);
      expect(find.text('Check meter reading'), findsNothing);
      expect(find.text('Pick up pantry essentials'), findsNothing);
      expect(find.text('1 thing to do. Many hands to help.'), findsOneWidget);
    });
  });

  group('Create task', () {
    testWidgets('Planner → Add Task → Create → Back to To-do List',
        (tester) async {
      final store = await pumpWithStore(tester, const AppShell());

      await _tap(tester, find.text('Planner'));
      await _tap(tester, find.text('Add Task'));
      expect(find.text('Create task'), findsOneWidget);
      expect(find.text('LARBI HOUSEHOLD · PLANNER'), findsOneWidget);

      await tester.enterText(_field('task-title'), 'Buy bread');
      await _tap(tester, _field('task-assignee'));
      await tester.tap(find.text('Lina Larbi').last);
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Create Task'));

      expect(find.text('Buy bread'), findsOneWidget);
      expect(find.text('Lina Larbi'), findsOneWidget);
      expect(find.text('June 17, 2026'), findsOneWidget);

      await _tap(tester, find.text('Back to To-do List'));
      expect(find.text('Buy bread'), findsOneWidget);
      expect(find.text('4 things to do. Many hands to help.'), findsOneWidget);
      expect(store.tasks.length, 6);
    });

    testWidgets('empty title is rejected', (tester) async {
      String? savedId;
      final store = await pumpWithStore(
        tester,
        CreateTaskScreen(onSaveTask: (id) => savedId = id),
      );

      await tester.enterText(_field('task-title'), '   ');
      await _tap(tester, find.text('Create Task'));

      expect(find.text('Give the task a title.'), findsOneWidget);
      expect(savedId, isNull);
      expect(store.tasks.length, 5);
    });

    testWidgets('type, date and notes are saved', (tester) async {
      String? savedId;
      final store = await pumpWithStore(
        tester,
        CreateTaskScreen(onSaveTask: (id) => savedId = id),
      );

      await tester.enterText(_field('task-title'), 'Family dinner');
      await _tap(tester, _field('task-type'));
      await tester.tap(find.text('Event').last);
      await tester.pumpAndSettle();
      await _tap(tester, _field('task-date'));
      await tester.tap(find.text('20'));
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.enterText(_field('task-notes'), 'At grandma\'s');
      await _tap(tester, find.text('Create Task'));

      final task = store.taskById(savedId!);
      expect(task.category, 'Event');
      expect(task.dueDate, DateTime(2026, 6, 20));
      expect(task.assigneeId, 'm1');
      expect(task.notes, 'At grandma\'s');
    });

    testWidgets('View in Planner opens the calendar', (tester) async {
      await pumpWithStore(tester, const AppShell());
      await _tap(tester, find.text('Planner'));
      await _tap(tester, find.text('Add Task'));
      await tester.enterText(_field('task-title'), 'Call the plumber');
      await _tap(tester, find.text('Create Task'));

      await _tap(tester, find.text('View in Planner'));

      expect(find.byType(PlannerCalendarScreen), findsOneWidget);
    });

    testWidgets('a long title does not overflow', (tester) async {
      const longTitle =
          'Collect the building documents from the syndic office downtown';
      final store = DemoStore.seeded();
      final task = store.addTask(
        title: longTitle,
        dueDate: DateTime(2026, 6, 18),
        assigneeId: 'm2',
      );

      await pumpWithStore(tester, TaskCreatedScreen(taskId: task.id),
          store: store);
      expect(find.text(longTitle), findsOneWidget);

      await pumpWithStore(tester, const TodoListScreen(), store: store);
      expect(find.text(longTitle), findsOneWidget);
    });
  });

  group('Home reminder', () {
    testWidgets('shows the next open task and follows the store',
        (tester) async {
      final store = await pumpWithStore(tester, const HomeScreen());

      expect(find.text('Pick up pantry essentials'), findsOneWidget);
      expect(find.text('Today · Lina · Household purchase'), findsOneWidget);

      store.toggleTask('t1');
      await tester.pumpAndSettle();

      expect(find.text('Check meter reading'), findsOneWidget);
      expect(find.text('Tomorrow · Omar · Household task'), findsOneWidget);
    });
  });
}
