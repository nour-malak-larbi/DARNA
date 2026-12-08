import 'package:darna_app/features/planner/data/models/household_task.dart';
import 'package:darna_app/features/planner/data/tasks_repository.dart';

/// Keeps tasks in a list. Nothing survives an app restart.
class InMemoryTasksRepository implements TasksRepository {
  InMemoryTasksRepository({List<HouseholdTask> tasks = const []})
      : _tasks = List.of(tasks);

  final List<HouseholdTask> _tasks;
  int _nextId = 0;

  @override
  Future<List<HouseholdTask>> fetchTasks() async => List.unmodifiable(_tasks);

  @override
  Future<HouseholdTask> insertTask(HouseholdTask draft) async {
    final used = _tasks.map((t) => t.id).toSet();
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
}
