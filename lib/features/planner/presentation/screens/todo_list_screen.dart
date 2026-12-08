import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:darna_app/core/utils/formatters.dart';
import 'package:darna_app/core/theme/darna_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:darna_app/features/bills/logic/bills_cubit.dart';
import 'package:darna_app/features/bills/logic/bills_state.dart';
import 'package:darna_app/features/planner/logic/tasks_cubit.dart';
import 'package:darna_app/features/family/logic/family_cubit.dart';
import 'package:darna_app/features/family/logic/family_state.dart';
import 'package:darna_app/features/planner/data/models/household_task.dart';
import 'package:darna_app/core/widgets/widgets.dart';

/// To-do List screen (`07 — Planner / 13 To-do List`).
class TodoListScreen extends StatefulWidget {
  const TodoListScreen({
    super.key,
    this.onTabSelected,
    this.onAddTask,
  });

  final ValueChanged<DarnaNavTab>? onTabSelected;
  final VoidCallback? onAddTask;

  @override
  State<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen> {
  static const List<String> _filters = ['Everyone', 'Mine'];
  int _selectedFilter = 0;

  DarnaNavTab _tab = DarnaNavTab.planner;

  String _countLine(int open) => switch (open) {
        0 => 'All done. Enjoy the calm.',
        1 => '1 thing to do. Many hands to help.',
        _ => '$open things to do. Many hands to help.',
      };

  _TaskData _rowFor(BillsState billsState, FamilyState familyState, HouseholdTask task) {
    final assignee = familyState.memberById(task.assigneeId);
    final kind = task.category.toLowerCase();
    final String subtitle;
    if (task.isDone) {
      subtitle =
          'Completed ${formatShortDate(task.completedOn ?? task.dueDate)} · ${assignee.firstName}';
    } else if (task.dueDate == billsState.today) {
      subtitle = 'Today · $kind · ${assignee.firstName}';
    } else if (task.dueDate.isBefore(billsState.today)) {
      subtitle =
          'Overdue · ${formatShortDate(task.dueDate)} · $kind · ${assignee.firstName}';
    } else {
      subtitle =
          '${formatShortDate(task.dueDate)} · $kind · ${assignee.firstName}';
    }
    return _TaskData(
      id: task.id,
      title: task.title,
      subtitle: subtitle,
      avatar: assignee.avatarAsset,
      assignee: assignee.firstName,
      isDone: task.isDone,
    );
  }

  @override
  Widget build(BuildContext context) {
    final billsState = context.watch<BillsCubit>().state;
    final tasksState = context.watch<TasksCubit>().state;
    final familyState = context.watch<FamilyCubit>().state;
    final visible = tasksState.tasks
        .where((t) => _selectedFilter == 0 || t.assigneeId == familyState.me.id)
        .toList();
    final today = visible
        .where((t) => !t.isDone && !t.dueDate.isAfter(billsState.today))
        .map((t) => _rowFor(billsState, familyState, t))
        .toList();
    final upcoming = visible
        .where((t) => !t.isDone && t.dueDate.isAfter(billsState.today))
        .map((t) => _rowFor(billsState, familyState, t))
        .toList();
    final completed = (visible.where((t) => t.isDone).toList()
          ..sort((a, b) => (b.completedOn ?? b.dueDate)
              .compareTo(a.completedOn ?? a.dueDate)))
        .map((t) => _rowFor(billsState, familyState, t))
        .toList();
    final openCount = today.length + upcoming.length;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFC7E4DB), Colors.white],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildPageHeading(),
                      const SizedBox(height: 8),
                      Text(
                        _countLine(openCount),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: Color(0xFF626B64),
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildFilterTabs(),
                      const SizedBox(height: 4),
                      if (today.isNotEmpty)
                        _buildSection(
                          title: 'Today · ${formatMonthDay(billsState.today)}',
                          tasks: today,
                        ),
                      if (upcoming.isNotEmpty)
                        _buildSection(title: 'Upcoming', tasks: upcoming),
                      if (completed.isNotEmpty)
                        _buildSection(
                          title: 'Completed',
                          tasks: completed,
                        ),
                      const SizedBox(height: 4),
                      _buildWinsCard(tasksState.completedThisMonth),
                      const SizedBox(height: 16),
                      _buildAddTaskButton(),
                    ],
                  ),
                ),
              ),
              DarnaBottomNavBar(
                selectedTab: _tab,
                onTabSelected: (t) {
                  setState(() => _tab = t);
                  widget.onTabSelected?.call(t);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPageHeading() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'HOUSEHOLD TO-DO LIST',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF626B64),
                      height: 1.5,
                      letterSpacing: 0.5,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'The little things',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0F4D46),
                      height: 1.18,
                      letterSpacing: -1,
                    ),
                  ),
                ],
              ),
            ),
            SvgPicture.asset(
              'assets/icons/todo_vector.svg',
              width: 12,
              height: 12,
            ),
          ],
        ),
        Positioned(
          right: 0,
          top: 8,
          child: Image.asset(
            'assets/images/todo_list/artwork_gentle_reminder.png',
            width: 62,
            height: 76,
            fit: BoxFit.contain,
          ),
        ),
      ],
    );
  }

  Widget _buildFilterTabs() {
    return Row(
      children: List.generate(_filters.length, (index) {
        final selected = index == _selectedFilter;
        return Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _selectedFilter = index),
            child: Container(
              height: 38,
              margin: EdgeInsets.only(right: index == _filters.length - 1 ? 0 : 8),
              decoration: BoxDecoration(
                color: selected ? const Color(0xFF0F4D46) : Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: selected ? null : Border.all(color: DarnaColors.border),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x1A062924),
                    blurRadius: 5,
                    offset: Offset(0, 3),
                  ),
                  BoxShadow(
                    color: Color(0x38062924),
                    blurRadius: 0,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Text(
                _filters[index],
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  color: selected ? Colors.white : const Color(0xFF626B64),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildSection({
    required String title,
    required List<_TaskData> tasks,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 10, bottom: 4),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F4D46),
              height: 1.0,
            ),
          ),
        ),
        ...tasks.map((task) {
          final isLast = task == tasks.last;
          return DarnaTaskRow(
            title: task.title,
            subtitle: task.subtitle,
            isCompleted: task.isDone,
            assigneeAvatarAsset: task.avatar,
            assigneeName: task.assignee,
            showDivider: !isLast,
            onToggle: () => context.read<TasksCubit>().toggleTask(task.id),
          );
        }),
      ],
    );
  }

  Widget _buildWinsCard(int completedThisMonth) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0x99FFFFFF)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: const Color(0xFFD4AF37),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Small wins count.',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F4D46),
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            completedThisMonth == 0
                ? 'No tasks completed yet this month. The first one feels great.'
                : '$completedThisMonth household '
                    '${completedThisMonth == 1 ? 'task' : 'tasks'} completed this month. '
                    'Thanks for keeping things moving.',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: Color(0xFF2E6F63),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddTaskButton() {
    return GestureDetector(
      onTap: widget.onAddTask,
      child: Container(
        height: 52,
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFF0F4D46),
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(
              color: Color(0x3B062924),
              blurRadius: 12,
              offset: Offset(0, 8),
            ),
            BoxShadow(
              color: Color(0xF2062924),
              blurRadius: 0,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              'assets/icons/plus.svg',
              width: 18,
              height: 18,
              colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
            ),
            const SizedBox(width: 8),
            const Text(
              'Add Task',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TaskData {
  const _TaskData({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.avatar,
    required this.assignee,
    required this.isDone,
  });

  final String id;
  final bool isDone;
  final String title;
  final String subtitle;
  final String avatar;
  final String assignee;
}
