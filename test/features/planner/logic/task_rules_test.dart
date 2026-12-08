import 'package:darna_app/core/database/seed_data.dart';
import 'package:darna_app/features/planner/data/models/household_task.dart';
import 'package:darna_app/features/planner/logic/task_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final today = DateTime(2026, 6, 16);
  late List<HouseholdTask> tasks;

  setUp(() => tasks = SeedData.tasks());

  test('sortTasksByDueDate puts the earliest first', () {
    expect(sortTasksByDueDate(tasks).map((t) => t.id),
        ['t5', 't4', 't1', 't2', 't3']);
  });

  test('openTaskCount and completedInMonth', () {
    expect(openTaskCount(tasks), 3);
    expect(completedInMonth(tasks, today), 2);
    expect(completedInMonth(tasks, DateTime(2026, 7, 1)), 0);
  });

  test('nextOpenTask is the earliest open task', () {
    expect(nextOpenTask(tasks)!.id, 't1');
  });

  test('completing the next task moves on to the following one', () {
    final updated = [
      for (final t in tasks) t.id == 't1' ? t.toggled(today) : t,
    ];
    expect(nextOpenTask(updated)!.id, 't2');
    expect(openTaskCount(updated), 2);
    expect(completedInMonth(updated, today), 3);
  });

  test('nextOpenTask is null when everything is done', () {
    final allDone = [for (final t in tasks) t.isDone ? t : t.toggled(today)];
    expect(nextOpenTask(allDone), isNull);
  });
}
