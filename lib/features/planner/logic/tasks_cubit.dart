import 'package:darna_app/core/config/clock.dart';
import 'package:darna_app/core/constants/load_status.dart';
import 'package:darna_app/features/planner/data/models/household_task.dart';
import 'package:darna_app/features/planner/data/tasks_repository.dart';
import 'package:darna_app/features/planner/logic/tasks_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Loads household tasks and handles every change to them.
class TasksCubit extends Cubit<TasksState> {
  TasksCubit(this._repository, this._clock)
    : super(TasksState(today: _clock.today));

  final TasksRepository _repository;
  final Clock _clock;

  /// Bumped by [reload]: a read that started before it is dropped.
  int _generation = 0;

  /// Reads everything again for another household (e.g. after signing in
  /// to another account); the old tasks are dropped first, so they never
  /// show.
  Future<void> reload() async {
    _generation++;
    emit(TasksState(today: _clock.today, status: LoadStatus.loading));
    await load();
  }

  Future<void> load() async {
    if (!state.status.isLoaded) {
      emit(state.copyWith(status: LoadStatus.loading));
    }
    try {
      await _refresh();
    } catch (e) {
      emit(state.copyWith(status: LoadStatus.failure, error: '$e'));
    }
  }

  Future<HouseholdTask> addTask({
    required String title,
    required DateTime dueDate,
    required String assigneeId,
    String category = 'Task',
    String notes = '',
  }) async {
    final task = await _repository.insertTask(
      HouseholdTask(
        id: '',
        title: title.trim(),
        dueDate: DateTime(dueDate.year, dueDate.month, dueDate.day),
        assigneeId: assigneeId,
        category: category,
        notes: notes.trim(),
      ),
    );
    await _refresh();
    return task;
  }

  /// Marks the task done today, or open again if it was done.
  Future<void> toggleTask(String taskId) async {
    final tasks = await _repository.fetchTasks();
    final task = tasks.firstWhere((t) => t.id == taskId);
    await _repository.updateTask(task.toggled(_clock.today));
    await _refresh();
  }

  Future<void> deleteTask(String taskId) async {
    await _repository.deleteTask(taskId);
    await _refresh();
  }

  Future<void> _refresh() async {
    final generation = _generation;
    final tasks = await _repository.fetchTasks();
    if (generation != _generation || isClosed) return;
    emit(
      TasksState(status: LoadStatus.loaded, tasks: tasks, today: _clock.today),
    );
  }
}
