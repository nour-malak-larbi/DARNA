import 'package:darna_app/features/planner/data/models/household_task.dart';

/// Business rules for household tasks, as pure functions.

/// Tasks sorted by due date, earliest first.
List<HouseholdTask> sortTasksByDueDate(Iterable<HouseholdTask> tasks) =>
    List.of(tasks)..sort((a, b) => a.dueDate.compareTo(b.dueDate));

/// How many tasks are not done yet.
int openTaskCount(Iterable<HouseholdTask> tasks) =>
    tasks.where((t) => !t.isDone).length;

/// How many tasks were completed in the same month as [today].
int completedInMonth(Iterable<HouseholdTask> tasks, DateTime today) => tasks
    .where((t) =>
        t.completedOn != null &&
        t.completedOn!.year == today.year &&
        t.completedOn!.month == today.month)
    .length;

/// The earliest task that is not done, if any.
HouseholdTask? nextOpenTask(Iterable<HouseholdTask> tasks) {
  for (final task in sortTasksByDueDate(tasks)) {
    if (!task.isDone) return task;
  }
  return null;
}
