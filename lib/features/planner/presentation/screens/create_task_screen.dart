import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:darna_app/core/widgets/widgets.dart';
import 'package:darna_app/core/utils/formatters.dart';
import 'package:darna_app/core/theme/darna_colors.dart';
import 'package:darna_app/core/utils/l10n.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:darna_app/features/bills/logic/bills_cubit.dart';
import 'package:darna_app/features/bills/logic/bills_state.dart';
import 'package:darna_app/features/planner/logic/tasks_cubit.dart';
import 'package:darna_app/features/family/logic/family_cubit.dart';
import 'package:darna_app/features/family/logic/family_state.dart';
import 'package:darna_app/features/planner/data/models/household_task.dart';

/// Create Task / Event screen (`07 — Planner / Create Task/Event`).
class CreateTaskScreen extends StatefulWidget {
  const CreateTaskScreen({
    super.key,
    this.onBack,
    this.onSaveTask,
  });

  final VoidCallback? onBack;

  /// Called with the new task's id after it is saved to the store.
  final ValueChanged<String>? onSaveTask;

  @override
  State<CreateTaskScreen> createState() => _CreateTaskScreenState();
}

class _CreateTaskScreenState extends State<CreateTaskScreen> {
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();
  String _category = taskCategories.first;
  DateTime? _dueDate;
  String? _assigneeId;
  String? _titleError;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final billsState = context.read<BillsCubit>().state;
    final familyState = context.read<FamilyCubit>().state;
    _dueDate ??= billsState.today.add(const Duration(days: 1));
    _assigneeId ??= familyState.me.id;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(DateTime today) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate!,
      firstDate: DateTime(today.year - 1),
      lastDate: DateTime(today.year + 2),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    setState(() => _titleError =
        title.isEmpty ? context.l10n.validationTaskTitle : null);
    if (title.isEmpty) return;
    final task = await context.read<TasksCubit>().addTask(
      title: title,
      dueDate: _dueDate!,
      assigneeId: _assigneeId!,
      category: _category,
      notes: _notesController.text,
    );
    if (!mounted) return;
    widget.onSaveTask?.call(task.id);
  }

  @override
  Widget build(BuildContext context) {
    final billsState = context.watch<BillsCubit>().state;
    final familyState = context.watch<FamilyCubit>().state;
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
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFormCard(billsState, familyState),
                      const SizedBox(height: 14),
                      _buildInfoAlert(),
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

  Widget _buildHeading(FamilyState familyState) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: widget.onBack,
            behavior: HitTestBehavior.opaque,
            child: SizedBox(
              width: 30,
              height: 40,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: MirrorInRtl(child: SvgPicture.asset(
                  'assets/icons/arrow_left_dark.svg',
                  width: 22,
                  height: 22,
                )),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.createEyebrow(familyState.householdName.toUpperCase()),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: DarnaColors.textSecondary,
                    height: 1.5,
                    letterSpacing: 0.5,
                  ),
                ),
                Text(
                  context.l10n.createTitle,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: DarnaColors.primary,
                    height: 1.18,
                    letterSpacing: -0.8,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static const _inputStyle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: DarnaColors.textPrimary,
    height: 1.5,
  );

  Widget _buildFormCard(BillsState billsState, FamilyState familyState) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: DarnaColors.border),
        boxShadow: DarnaColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _formField(
            context.l10n.createFieldTitle,
            _titleController,
            fieldKey: 'task-title',
            hint: context.l10n.createHint,
            errorText: _titleError,
          ),
          const SizedBox(height: 14),
          _label(context.l10n.commonType),
          const SizedBox(height: 6),
          _box(
            DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                key: const ValueKey('task-type'),
                value: _category,
                isExpanded: true,
                isDense: true,
                style: _inputStyle,
                items: [
                  for (final c in taskCategories)
                    DropdownMenuItem(
                        value: c, child: Text(context.l10n.category(c))),
                ],
                onChanged: (c) => setState(() => _category = c!),
              ),
            ),
          ),
          const SizedBox(height: 14),
          _label(context.l10n.commonDate),
          const SizedBox(height: 6),
          GestureDetector(
            key: const ValueKey('task-date'),
            onTap: () => _pickDate(billsState.today),
            child: _box(
              Row(
                children: [
                  Expanded(
                    child: Text(formatLongDate(_dueDate!), style: _inputStyle),
                  ),
                  const Icon(Icons.calendar_today_outlined,
                      size: 16, color: DarnaColors.textSecondary),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          _label(context.l10n.commonAssignee),
          const SizedBox(height: 6),
          _box(
            DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                key: const ValueKey('task-assignee'),
                value: _assigneeId,
                isExpanded: true,
                isDense: true,
                style: _inputStyle,
                items: [
                  for (final m in familyState.members.where((m) => !m.isPending))
                    DropdownMenuItem(
                      value: m.id,
                      child: Text(m.name, overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: (id) => setState(() => _assigneeId = id),
              ),
            ),
          ),
          const SizedBox(height: 14),
          _formField(
            context.l10n.createNotes,
            _notesController,
            fieldKey: 'task-notes',
            maxLines: true,
          ),
        ],
      ),
    );
  }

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
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        border: Border.all(color: DarnaColors.border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: child,
    );
  }

  Widget _formField(
    String label,
    TextEditingController controller, {
    String? fieldKey,
    String? hint,
    String? errorText,
    bool maxLines = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(label),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            border: Border.all(
              color: errorText != null
                  ? DarnaColors.errorForeground
                  : DarnaColors.border,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: TextField(
            key: fieldKey == null ? null : ValueKey(fieldKey),
            controller: controller,
            maxLines: maxLines ? 3 : 1,
            style: _inputStyle,
            decoration: InputDecoration(
              border: InputBorder.none,
              isDense: true,
              hintText: hint,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            ),
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 6),
          Text(
            errorText,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: DarnaColors.errorForeground,
              height: 1.4,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildInfoAlert() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: DarnaColors.infoBackground,
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, size: 20, color: Color(0xFF345A71)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.createInfoTitle,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF345A71),
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.l10n.createInfoBody,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: DarnaColors.textPrimary,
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

  Widget _buildActionFooter() {
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: _save,
            child: Container(
              width: double.infinity,
              height: 50,
              decoration: const BoxDecoration(
                color: DarnaColors.primary,
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
              alignment: Alignment.center,
              child: Text(
                context.l10n.createButton,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: DarnaColors.ivory,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: 112,
            height: 4,
            decoration: BoxDecoration(
              color: DarnaColors.textPrimary,
              borderRadius: BorderRadius.all(Radius.circular(100)),
            ),
          ),
        ],
      ),
    );
  }
}
