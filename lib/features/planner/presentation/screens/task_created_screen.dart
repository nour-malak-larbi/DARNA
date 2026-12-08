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

/// Task / event created successfully (`07 — Planner / Task created`).
class TaskCreatedScreen extends StatelessWidget {
  const TaskCreatedScreen({
    super.key,
    required this.taskId,
    this.onBack,
    this.onViewPlanner,
    this.onBackToTodoList,
  });

  final String taskId;
  final VoidCallback? onBack;
  final VoidCallback? onViewPlanner;
  final VoidCallback? onBackToTodoList;

  @override
  Widget build(BuildContext context) {
    final billsState = context.watch<BillsCubit>().state;
    final tasksState = context.watch<TasksCubit>().state;
    final familyState = context.watch<FamilyCubit>().state;
    final task = tasksState.taskById(taskId);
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
              _buildHeader(context),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _successHero(context, task),
                      const SizedBox(height: 20),
                      _summaryCard(context, billsState, familyState, task),
                      const SizedBox(height: 16),
                      _savedBanner(context, task),
                    ],
                  ),
                ),
              ),
              _buildBottomActions(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      color: const Color(0xFFC7E4DB),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
            child: Row(
              children: [
                GestureDetector(
                  onTap: onBack,
                  behavior: HitTestBehavior.opaque,
                  child: SizedBox(
                    width: 30,
                    height: 36,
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
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.taskCreatedEyebrow,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: DarnaColors.textSecondary,
                          height: 1.5,
                          letterSpacing: 0.8,
                        ),
                      ),
                      Text(
                        context.l10n.taskCreatedTitle,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          color: DarnaColors.textPrimary,
                          height: 1.18,
                          letterSpacing: -0.7,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: DarnaColors.border, height: 1),
        ],
      ),
    );
  }

  Widget _successHero(BuildContext context, HouseholdTask task) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                color: Color(0xFFDCE7D8),
                borderRadius: BorderRadius.all(Radius.circular(100)),
                border: Border(
                  top: BorderSide(color: Color(0xFFC8D9C3)),
                ),
              ),
              child: Center(
                child: SvgPicture.asset(
                  'assets/icons/check_white.svg',
                  width: 26,
                  height: 26,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(36)),
              ),
              child: ClipOval(
                child: Image.asset(
                  'assets/images/todo_list/artwork_gentle_reminder.png',
                  width: 72,
                  height: 72,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Column(
          children: [
            Text(
              context.l10n.taskCreatedOnList(
                  context.l10n.category(task.category).toLowerCase()),
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w600,
                color: DarnaColors.textPrimary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.taskCreatedHouseholdSees,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: DarnaColors.textSecondary,
                height: 1.5,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _summaryCard(BuildContext context, BillsState billsState, FamilyState familyState, HouseholdTask task) {
    final when = task.dueDate == billsState.today
        ? context.l10n.commonToday
        : context.l10n.commonUpcoming;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: DarnaColors.border),
        boxShadow: DarnaColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: const BoxDecoration(
                color: Color(0xFFDCE7D8),
                borderRadius: BorderRadius.all(Radius.circular(6)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.schedule,
                      size: 12, color: DarnaColors.primary),
                  const SizedBox(width: 4),
                  Text(
                    when,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: DarnaColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.only(top: 14),
            height: 1,
            color: const Color(0xFFF0F2EE),
          ),
          _billRow(context, 
              task.title,
              context.l10n.taskCreatedKind(
                  context.l10n.category(task.category).toLowerCase()),
              bold: true),
          _billRow(context, context.l10n.commonType, context.l10n.category(task.category),
              bold: false),
          _billRow(context, context.l10n.commonDate, formatLongDate(task.dueDate), bold: false),
          _billRow(context, context.l10n.commonAssignee, familyState.memberById(task.assigneeId).name,
              bold: false, divider: task.notes.isNotEmpty),
          if (task.notes.isNotEmpty)
            _billRow(context, context.l10n.commonNotes, task.notes, bold: false, divider: false),
        ],
      ),
    );
  }

  Widget _billRow(BuildContext context, String label, String value, {required bool bold, bool divider = true}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: divider
            ? const Border(bottom: BorderSide(color: Color(0xFFF0F2EE)))
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: DarnaColors.textSecondary,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: bold ? 16 : 13,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
              color: bold ? DarnaColors.textPrimary : DarnaColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _savedBanner(BuildContext context, HouseholdTask task) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF2EA),
        borderRadius: BorderRadius.all(Radius.circular(10)),
        border: Border.all(color: Color(0xFFC8DDCA)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle, size: 20, color: Color(0xFF245D40)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.taskCreatedSavedTo(formatMonth(task.dueDate)),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF245D40),
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.l10n.taskCreatedPlanKnows,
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

  Widget _buildBottomActions(BuildContext context) {
    return Container(
      width: double.infinity,
      color: DarnaColors.ivory,
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
      child: Column(
        children: [
          GestureDetector(
            onTap: onViewPlanner,
            child: Container(
              width: double.infinity,
              height: 50,
              decoration: const BoxDecoration(
                color: DarnaColors.primary,
                borderRadius: BorderRadius.all(Radius.circular(14)),
              ),
              alignment: Alignment.center,
              child: Text(
                context.l10n.taskCreatedViewPlanner,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: DarnaColors.ivory,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: onBackToTodoList,
            child: Container(
              width: double.infinity,
              height: 50,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: DarnaColors.border),
              ),
              alignment: Alignment.center,
              child: Text(
                context.l10n.taskCreatedBack,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: DarnaColors.primary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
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
