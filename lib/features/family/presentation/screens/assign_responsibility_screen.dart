import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:darna_app/core/utils/formatters.dart';
import 'package:darna_app/core/theme/darna_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:darna_app/features/bills/logic/bills_cubit.dart';
import 'package:darna_app/features/bills/logic/bills_state.dart';
import 'package:darna_app/features/planner/logic/tasks_cubit.dart';
import 'package:darna_app/features/planner/logic/tasks_state.dart';
import 'package:darna_app/features/family/logic/family_cubit.dart';
import 'package:darna_app/features/family/logic/family_state.dart';
import 'package:darna_app/features/family/data/models/member.dart';
import 'package:darna_app/features/bills/data/models/bill.dart';

/// Assign Responsibility screen (`06 — Family Space / 11 Assign Responsibility`).
///
/// Either hands an unpaid bill to a member, or creates a purchase / task
/// assigned to them.
class AssignResponsibilityScreen extends StatefulWidget {
  const AssignResponsibilityScreen({
    super.key,
    this.memberId,
    this.onBack,
    this.onConfirmAssignment,
  });

  /// Member to preselect; defaults to the current user.
  final String? memberId;
  final VoidCallback? onBack;

  /// Called after the assignment is saved to the store.
  final VoidCallback? onConfirmAssignment;

  @override
  State<AssignResponsibilityScreen> createState() =>
      _AssignResponsibilityScreenState();
}

enum _Kind { bill, purchase, task }

class _AssignResponsibilityScreenState
    extends State<AssignResponsibilityScreen> {
  final _titleController = TextEditingController();
  final _noteController = TextEditingController();
  _Kind _kind = _Kind.bill;
  String? _assigneeId;
  String? _billId;
  DateTime? _deadline;
  String? _titleError;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final billsState = context.read<BillsCubit>().state;
    final tasksState = context.read<TasksCubit>().state;
    final familyState = context.read<FamilyCubit>().state;
    _assigneeId ??= widget.memberId ?? familyState.me.id;
    _deadline ??= billsState.today.add(const Duration(days: 1));
    final unpaid = _unpaidBills(billsState, tasksState, familyState);
    if (_billId == null && unpaid.isNotEmpty) _billId = unpaid.first.id;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  List<Bill> _unpaidBills(BillsState billsState, TasksState tasksState, FamilyState familyState) =>
      billsState.bills.where((b) => billsState.statusOf(b) != BillStatus.paid).toList();

  Future<void> _pickDeadline(DateTime today) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _deadline!,
      firstDate: DateTime(today.year - 1),
      lastDate: DateTime(today.year + 2),
    );
    if (picked != null) setState(() => _deadline = picked);
  }

  Future<void> _confirm() async {
    if (_kind == _Kind.bill) {
      if (_billId == null) return;
      await context.read<BillsCubit>().reassign(_billId!, _assigneeId!);
    } else {
      final title = _titleController.text.trim();
      setState(
          () => _titleError = title.isEmpty ? 'Give the task a title.' : null);
      if (title.isEmpty) return;
      await context.read<TasksCubit>().addTask(
        title: title,
        dueDate: _deadline!,
        assigneeId: _assigneeId!,
        category: _kind == _Kind.purchase ? 'Purchase' : 'Task',
        notes: _noteController.text,
      );
    }
    if (!mounted) return;
    widget.onConfirmAssignment?.call();
  }

  @override
  Widget build(BuildContext context) {
    final billsState = context.watch<BillsCubit>().state;
    final tasksState = context.watch<TasksCubit>().state;
    final familyState = context.watch<FamilyCubit>().state;
    final assignee = familyState.memberById(_assigneeId!);
    return Scaffold(
      backgroundColor: const Color(0xFFC7E4DB),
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
              _buildHeading(familyState),
              _buildArt(assignee),
              const Divider(color: DarnaColors.border, height: 1),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Who can help?', style: _sectionStyle),
                      const SizedBox(height: 7),
                      for (final m in familyState.activeMembers) ...[
                        _MemberRow(
                          member: m,
                          subtitle: _workload(billsState, tasksState, familyState, m),
                          selected: m.id == _assigneeId,
                          onTap: () => setState(() => _assigneeId = m.id),
                        ),
                        const SizedBox(height: 6),
                      ],
                      const SizedBox(height: 10),
                      const Text('What needs a hand?', style: _sectionStyle),
                      const SizedBox(height: 7),
                      Row(
                        children: [
                          for (final kind in _Kind.values) ...[
                            if (kind != _Kind.bill) const SizedBox(width: 6),
                            _FilterTab(
                              label: switch (kind) {
                                _Kind.bill => 'Bill',
                                _Kind.purchase => 'Purchase',
                                _Kind.task => 'Task',
                              },
                              selected: _kind == kind,
                              onTap: () => setState(() {
                                _kind = kind;
                                _titleError = null;
                              }),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 14),
                      if (_kind == _Kind.bill)
                        ..._billFields(billsState, tasksState, familyState, assignee)
                      else
                        ..._taskFields(billsState, familyState),
                    ],
                  ),
                ),
              ),
              _buildActionFooter(),
            ],
          ),
        ),
      ),
    );
  }

  String _workload(BillsState billsState, TasksState tasksState, FamilyState familyState, Member m) {
    final bills = billsState
        .billsFor(m.id)
        .where((b) => billsState.statusOf(b) != BillStatus.paid)
        .length;
    final tasks = tasksState.tasksFor(m.id).where((t) => !t.isDone).length;
    final load = '$bills upcoming ${bills == 1 ? 'bill' : 'bills'} · '
        '$tasks ${tasks == 1 ? 'task' : 'tasks'}';
    return m.id == familyState.me.id ? 'You · $load' : load;
  }

  List<Widget> _billFields(BillsState billsState, TasksState tasksState, FamilyState familyState, Member assignee) {
    final unpaid = _unpaidBills(billsState, tasksState, familyState);
    if (unpaid.isEmpty) {
      return [
        const Text(
          'Every bill is already recorded as paid.',
          style: TextStyle(fontSize: 13, color: DarnaColors.textSecondary),
        ),
      ];
    }
    final bill = billsState.billById(_billId!);
    final current = familyState.memberById(bill.responsibleId);
    final sameMember = current.id == assignee.id;
    return [
      _label('Choose bill'),
      const SizedBox(height: 6),
      _box(
        DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            key: const ValueKey('assign-bill'),
            value: _billId,
            isExpanded: true,
            isDense: true,
            style: _inputStyle,
            items: [
              for (final b in unpaid)
                DropdownMenuItem(
                  value: b.id,
                  child: Text(
                    '${b.title} · ${formatDzd(b.amount)} · ${formatShortDate(b.dueDate)}',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (id) => setState(() => _billId = id),
          ),
        ),
      ),
      const SizedBox(height: 14),
      _AssignmentAlert(
        title: '${assignee.firstName} will see the assignment',
        body: sameMember
            ? '${assignee.firstName} is already responsible for ${bill.title}.'
            : '${bill.title} moves from ${current.firstName} to ${assignee.firstName}. '
                'The bill amount and due date stay the same. This does not make a payment.',
      ),
    ];
  }

  List<Widget> _taskFields(BillsState billsState, FamilyState familyState) {
    final noun = _kind == _Kind.purchase ? 'purchase' : 'task';
    return [
      _label(_kind == _Kind.purchase ? 'What to buy' : 'Task'),
      const SizedBox(height: 6),
      Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(
            color: _titleError != null
                ? DarnaColors.errorForeground
                : DarnaColors.border,
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: TextField(
          key: const ValueKey('assign-title'),
          controller: _titleController,
          style: _inputStyle,
          decoration: InputDecoration(
            border: InputBorder.none,
            isDense: true,
            hintText: _kind == _Kind.purchase
                ? 'e.g. Bread and milk'
                : 'e.g. Call the plumber',
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          ),
        ),
      ),
      if (_titleError != null) ...[
        const SizedBox(height: 6),
        Text(
          _titleError!,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: DarnaColors.errorForeground,
          ),
        ),
      ],
      const SizedBox(height: 14),
      _label('Deadline'),
      const SizedBox(height: 6),
      GestureDetector(
        key: const ValueKey('assign-deadline'),
        onTap: () => _pickDeadline(billsState.today),
        child: _box(
          Row(
            children: [
              Expanded(
                child: Text(formatLongDate(_deadline!), style: _inputStyle),
              ),
              const Icon(Icons.calendar_today,
                  size: 16, color: DarnaColors.textSecondary),
            ],
          ),
        ),
      ),
      const SizedBox(height: 14),
      _label('Note · optional'),
      const SizedBox(height: 6),
      Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: DarnaColors.border),
          borderRadius: BorderRadius.circular(10),
        ),
        child: TextField(
          controller: _noteController,
          maxLines: 3,
          style: _inputStyle,
          decoration: const InputDecoration(
            border: InputBorder.none,
            isDense: true,
            contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          ),
        ),
      ),
      const SizedBox(height: 14),
      _AssignmentAlert(
        title:
            '${familyState.memberById(_assigneeId!).firstName} will see the assignment',
        body: 'The $noun appears in their to-do list. Nothing moves money.',
      ),
    ];
  }

  static const _sectionStyle = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w700,
    color: DarnaColors.primary,
    height: 1.0,
  );

  static const _inputStyle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: DarnaColors.textPrimary,
    height: 1.5,
  );

  Widget _label(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: DarnaColors.textPrimary,
        height: 1.5,
      ),
    );
  }

  Widget _box(Widget child) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: DarnaColors.border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: child,
    );
  }

  Widget _buildHeading(FamilyState familyState) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: widget.onBack,
            behavior: HitTestBehavior.opaque,
            child: SizedBox(
              width: 30,
              height: 40,
              child: Align(
                alignment: Alignment.centerLeft,
                child: SvgPicture.asset(
                  'assets/icons/arrow_left_dark.svg',
                  width: 22,
                  height: 22,
                ),
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  familyState.householdName.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: DarnaColors.textSecondary,
                    height: 1.5,
                    letterSpacing: 0.5,
                  ),
                ),
                const Text(
                  'Share a responsibility',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: DarnaColors.primary,
                    height: 1.18,
                    letterSpacing: -0.9,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildArt(Member assignee) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "A small handoff can make everyone's day lighter.",
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: DarnaColors.textSecondary,
                    height: 1.38,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: const BoxDecoration(
                    color: DarnaColors.primary,
                    borderRadius: BorderRadius.all(Radius.circular(20)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.person,
                          size: 12, color: DarnaColors.ivory),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          'Assigning to ${assignee.firstName}',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: DarnaColors.ivory,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          ClipOval(
            child: Image.asset(
              assignee.avatarAsset,
              width: 56,
              height: 56,
              fit: BoxFit.cover,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionFooter() {
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: () => _confirm(),
            child: Container(
              width: double.infinity,
              height: 50,
              decoration: const BoxDecoration(
                color: DarnaColors.primary,
                borderRadius: BorderRadius.all(Radius.circular(14)),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x330F4D46),
                    blurRadius: 12,
                    offset: Offset(0, 7),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: const Text(
                'Confirm assignment',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: DarnaColors.ivory,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: 112,
            height: 4,
            decoration: const BoxDecoration(
              color: DarnaColors.textPrimary,
              borderRadius: BorderRadius.all(Radius.circular(100)),
            ),
          ),
        ],
      ),
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({
    required this.member,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final Member member;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? DarnaColors.primary : DarnaColors.border,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0F09351B),
              blurRadius: 6,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipOval(
              child: Image.asset(
                member.avatarAsset,
                width: 36,
                height: 36,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    member.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: selected
                          ? DarnaColors.primary
                          : DarnaColors.textPrimary,
                      height: 1.33,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: selected
                          ? const Color(0xFF2E6F63)
                          : DarnaColors.textSecondary,
                      height: 1.42,
                    ),
                  ),
                ],
              ),
            ),
            if (selected)
              const Icon(Icons.check_circle,
                  size: 18, color: DarnaColors.primary),
          ],
        ),
      ),
    );
  }
}

class _FilterTab extends StatelessWidget {
  const _FilterTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 34,
          decoration: BoxDecoration(
            color: selected ? DarnaColors.primary : Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected ? DarnaColors.primary : DarnaColors.border,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
              color: selected ? DarnaColors.ivory : DarnaColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _AssignmentAlert extends StatelessWidget {
  const _AssignmentAlert({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: const BoxDecoration(
        color: Color(0xFFE8F4F1),
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, size: 20, color: Color(0xFF0F4D46)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: DarnaColors.primary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFF2E6F63),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
