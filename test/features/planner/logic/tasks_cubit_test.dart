import 'package:darna_app/core/config/clock.dart';
import 'package:darna_app/core/constants/load_status.dart';
import 'package:darna_app/core/database/seed_data.dart';
import 'package:darna_app/features/planner/data/in_memory_tasks_repository.dart';
import 'package:darna_app/features/planner/logic/tasks_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late TasksCubit cubit;

  setUp(() async {
    cubit = TasksCubit(
      InMemoryTasksRepository(tasks: SeedData.tasks()),
      FixedClock(SeedData.today),
    );
    await cubit.load();
  });

  tearDown(() => cubit.close());

  test('seeded tasks sorted by due date, with counts', () {
    final s = cubit.state;
    expect(s.status, LoadStatus.loaded);
    expect(s.tasks.map((t) => t.id), ['t5', 't4', 't1', 't2', 't3']);
    expect(s.openTaskCount, 3);
    expect(s.completedThisMonth, 2);
    expect(s.nextOpenTask!.id, 't1');
    expect(s.tasksFor('m2').map((t) => t.id), ['t4', 't2']);
  });

  test('toggleTask completes today and reopens', () async {
    await cubit.toggleTask('t1');
    expect(cubit.state.taskById('t1').isDone, isTrue);
    expect(cubit.state.taskById('t1').completedOn, DateTime(2026, 6, 16));
    expect(cubit.state.openTaskCount, 2);
    expect(cubit.state.nextOpenTask!.id, 't2');

    await cubit.toggleTask('t1');
    expect(cubit.state.taskById('t1').isDone, isFalse);
    expect(cubit.state.taskById('t1').completedOn, isNull);
  });

  test('addTask stores a trimmed open task', () async {
    final task = await cubit.addTask(
      title: '  Buy bread ',
      dueDate: DateTime(2026, 6, 17, 15, 30),
      assigneeId: 'm3',
      category: 'Purchase',
      notes: ' Two baguettes ',
    );

    expect(task.title, 'Buy bread');
    expect(task.dueDate, DateTime(2026, 6, 17));
    expect(task.isDone, isFalse);
    expect(cubit.state.tasks.length, 6);
    expect(cubit.state.taskById(task.id).notes, 'Two baguettes');
  });

  test('deleteTask removes only that task', () async {
    await cubit.deleteTask('t1');

    expect(cubit.state.tasks.map((t) => t.id), ['t5', 't4', 't2', 't3']);
    expect(cubit.state.openTaskCount, 2);
    expect(cubit.deleteTask('t1'), throwsStateError);
  });
}
