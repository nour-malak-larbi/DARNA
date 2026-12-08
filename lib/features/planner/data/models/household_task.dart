import 'package:darna_app/core/database/db_codec.dart';
import 'package:equatable/equatable.dart';

/// Task types offered when creating or assigning a task.
const taskCategories = ['Task', 'Event', 'Purchase', 'Bill'];

class HouseholdTask extends Equatable {
  const HouseholdTask({
    required this.id,
    required this.title,
    required this.dueDate,
    required this.assigneeId,
    this.category = 'Task',
    this.notes = '',
    this.isDone = false,
    this.completedOn,
  });

  final String id;
  final String title;
  final DateTime dueDate;
  final String assigneeId;
  final String category;
  final String notes;
  final bool isDone;
  final DateTime? completedOn;

  HouseholdTask toggled(DateTime today) => HouseholdTask(
        id: id,
        title: title,
        dueDate: dueDate,
        assigneeId: assigneeId,
        category: category,
        notes: notes,
        isDone: !isDone,
        completedOn: isDone ? null : today,
      );

  HouseholdTask copyWith({
    String? id,
    DateTime? dueDate,
    DateTime? completedOn,
  }) =>
      HouseholdTask(
        id: id ?? this.id,
        title: title,
        dueDate: dueDate ?? this.dueDate,
        assigneeId: assigneeId,
        category: category,
        notes: notes,
        isDone: isDone,
        completedOn: completedOn ?? this.completedOn,
      );

  /// A row of the `tasks` table.
  Map<String, Object?> toMap({required String householdId}) => {
        'id': id,
        'household_id': householdId,
        'title': title,
        'due_date': dbDate(dueDate),
        'assignee_id': assigneeId,
        'category': category,
        'notes': notes,
        'is_done': dbBool(isDone),
        'completed_on': completedOn == null ? null : dbDate(completedOn!),
      };

  factory HouseholdTask.fromMap(Map<String, Object?> row) => HouseholdTask(
        id: row['id'] as String,
        title: row['title'] as String,
        dueDate: parseDbDate(row['due_date']),
        assigneeId: row['assignee_id'] as String,
        category: row['category'] as String? ?? 'Task',
        notes: row['notes'] as String? ?? '',
        isDone: parseDbBool(row['is_done']),
        completedOn: parseDbDateOrNull(row['completed_on']),
      );

  @override
  List<Object?> get props =>
      [id, title, dueDate, assigneeId, category, notes, isDone, completedOn];
}
