import 'package:darna_app/core/constants/load_status.dart';
import 'package:darna_app/features/planner/data/models/household_task.dart';
import 'package:darna_app/features/planner/logic/task_rules.dart' as rules;
import 'package:equatable/equatable.dart';

/// Everything the screens need about household tasks.
class TasksState extends Equatable {
  TasksState({
    required this.today,
    this.status = LoadStatus.initial,
    List<HouseholdTask> tasks = const [],
    this.error,
  }) : tasks = rules.sortTasksByDueDate(tasks);

  final LoadStatus status;

  /// Sorted by due date, earliest first.
  final List<HouseholdTask> tasks;
  final DateTime today;
  final String? error;

  TasksState copyWith({LoadStatus? status, String? error}) => TasksState(
        status: status ?? this.status,
        tasks: tasks,
        today: today,
        error: error,
      );

  HouseholdTask taskById(String id) => tasks.firstWhere((t) => t.id == id);

  /// Tasks assigned to this member, by due date.
  List<HouseholdTask> tasksFor(String memberId) =>
      tasks.where((t) => t.assigneeId == memberId).toList();

  int get openTaskCount => rules.openTaskCount(tasks);

  int get completedThisMonth => rules.completedInMonth(tasks, today);

  HouseholdTask? get nextOpenTask => rules.nextOpenTask(tasks);

  @override
  List<Object?> get props => [status, tasks, today, error];
}
