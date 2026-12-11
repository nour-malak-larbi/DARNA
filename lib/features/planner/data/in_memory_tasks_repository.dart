import 'package:darna_app/core/database/current_household.dart';
import 'package:darna_app/features/planner/data/models/household_task.dart';
import 'package:darna_app/features/planner/data/tasks_repository.dart';

/// Keeps tasks in a list per household space (see [CurrentHousehold]); the
/// given ones belong to the starting household. Nothing survives an app
/// restart.
class InMemoryTasksRepository implements TasksRepository {
  InMemoryTasksRepository({
    List<HouseholdTask> tasks = const [],
    CurrentHousehold? household,
  }) : _household = household ?? CurrentHousehold() {
    _tasksBy[_household.id] = List.of(tasks);
  }

  final CurrentHousehold _household;
  final Map<String, List<HouseholdTask>> _tasksBy = {};
  int _nextId = 0;

  List<HouseholdTask> get _tasks =>
      _tasksBy.putIfAbsent(_household.id, () => []);

  /// Whether a task of the current household names [memberId].
  bool mentionsMember(String memberId) =>
      _tasks.any((t) => t.assigneeId == memberId);

  @override
  Future<List<HouseholdTask>> fetchTasks() async => List.unmodifiable(_tasks);

  @override
  Future<HouseholdTask> insertTask(HouseholdTask draft) async {
    final used = _tasksBy.values.expand((l) => l).map((t) => t.id).toSet();
    String id;
    do {
      id = 'task-${++_nextId}';
    } while (used.contains(id));

    final task = HouseholdTask(
      id: id,
      title: draft.title,
      dueDate: draft.dueDate,
      assigneeId: draft.assigneeId,
      category: draft.category,
      notes: draft.notes,
      isDone: draft.isDone,
      completedOn: draft.completedOn,
    );
    _tasks.add(task);
    return task;
  }

  @override
  Future<void> updateTask(HouseholdTask task) async {
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index == -1) throw StateError('No task with id ${task.id}');
    _tasks[index] = task;
  }

  @override
  Future<void> deleteTask(String taskId) async {
    final before = _tasks.length;
    _tasks.removeWhere((t) => t.id == taskId);
    if (_tasks.length == before) throw StateError('No task with id $taskId');
  }
}
