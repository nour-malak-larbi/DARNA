import 'package:darna_app/features/planner/data/models/household_task.dart';

/// Where household tasks are stored.
abstract class TasksRepository {
  Future<List<HouseholdTask>> fetchTasks();

  /// Saves a new task. The [draft]'s id is ignored; the saved task is
  /// returned.
  Future<HouseholdTask> insertTask(HouseholdTask draft);

  /// Replaces the task that has the same id.
  Future<void> updateTask(HouseholdTask task);

  Future<void> deleteTask(String taskId);
}
