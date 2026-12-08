/// Task types offered when creating or assigning a task.
const taskCategories = ['Task', 'Event', 'Purchase', 'Bill'];

class HouseholdTask {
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
}
