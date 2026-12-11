import 'package:darna_app/core/database/new_id.dart';
import 'package:darna_app/core/database/current_household.dart';
import 'package:darna_app/features/planner/data/models/household_task.dart';
import 'package:darna_app/features/planner/data/tasks_repository.dart';
import 'package:sqflite/sqflite.dart';

/// Household tasks in the local database (`tasks` table).
class SqfliteTasksRepository implements TasksRepository {
  SqfliteTasksRepository(
    this._db, {
    CurrentHousehold? household,
  }) : _household = household ?? CurrentHousehold();

  final Database _db;
  final CurrentHousehold _household;

  /// The household whose rows are read and written (see [CurrentHousehold]).
  String get householdId => _household.id;

  @override
  Future<List<HouseholdTask>> fetchTasks() async {
    final rows = await _db.query(
      'tasks',
      where: 'household_id = ?',
      whereArgs: [householdId],
      orderBy: 'due_date',
    );
    return rows.map(HouseholdTask.fromMap).toList();
  }

  @override
  Future<HouseholdTask> insertTask(HouseholdTask draft) async {
    final task = draft.copyWith(id: newId('task'));
    await _db.insert('tasks', task.toMap(householdId: householdId));
    return task;
  }

  @override
  Future<void> updateTask(HouseholdTask task) async {
    final count = await _db.update(
      'tasks',
      task.toMap(householdId: householdId),
      where: 'id = ?',
      whereArgs: [task.id],
    );
    if (count == 0) throw StateError('No task with id ${task.id}');
  }

  @override
  Future<void> deleteTask(String taskId) async {
    final count = await _db.delete(
      'tasks',
      where: 'id = ? AND household_id = ?',
      whereArgs: [taskId, householdId],
    );
    if (count == 0) throw StateError('No task with id $taskId');
  }
}
