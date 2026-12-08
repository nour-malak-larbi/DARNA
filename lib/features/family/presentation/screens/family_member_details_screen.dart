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
import 'package:darna_app/features/family/data/models/member.dart';
import 'package:darna_app/features/bills/data/models/bill.dart';
import 'package:darna_app/features/planner/data/models/household_task.dart';
import 'package:darna_app/core/widgets/widgets.dart';

/// Family Member Details screen (`06 — Family Space / 12 Family Member Details`).
class FamilyMemberDetailsScreen extends StatelessWidget {
  const FamilyMemberDetailsScreen({
    super.key,
    required this.memberId,
    this.onBack,
    this.onAssignResponsibility,
    this.onBillTap,
  });

  final String memberId;
  final VoidCallback? onBack;
  final VoidCallback? onAssignResponsibility;

  /// Called with a bill id when an assigned bill is tapped.
  final ValueChanged<String>? onBillTap;

  @override
  Widget build(BuildContext context) {
    final billsState = context.watch<BillsCubit>().state;
    final tasksState = context.watch<TasksCubit>().state;
    final familyState = context.watch<FamilyCubit>().state;
    final member = familyState.memberById(memberId);
    final bills = billsState.billsFor(memberId);
    final unpaidBills = bills
        .where((b) => billsState.statusOf(b) != BillStatus.paid)
        .toList();
    final tasks = tasksState.tasksFor(memberId);
    final pending = tasks.where((t) => !t.isDone).toList();
    final completed = tasks.where((t) => t.isDone).toList().reversed.toList();
    final purchases = pending.where((t) => t.category == 'Purchase').toList();

    final upcomingDates = [
      ...unpaidBills.map((b) => b.dueDate),
      ...pending.map((t) => t.dueDate),
    ]..sort();

    return Scaffold(
      backgroundColor: const Color(0xFFF7F3E9),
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
              _buildHero(
                familyState,
                member,
                summary:
                    '${bills.length} ${bills.length == 1 ? 'bill' : 'bills'} · '
                    '${pending.length} pending ${pending.length == 1 ? 'task' : 'tasks'}',
                next: upcomingDates.isEmpty ? null : upcomingDates.first,
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _assignedBills(billsState, member, bills, unpaidBills),
                      const SizedBox(height: 12),
                      _tasksSection(
                        context,
                        familyState,
                        'Pending',
                        pending,
                        empty: 'Nothing pending for ${member.firstName}.',
                      ),
                      const SizedBox(height: 12),
                      _tasksSection(
                        context,
                        familyState,
                        'Completed',
                        completed,
                        empty: 'No completed tasks yet.',
                      ),
                      const SizedBox(height: 12),
                      _linkedPurchasesCard(member, purchases),
                      const SizedBox(height: 16),
                      _assignAnotherButton(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHero(
    FamilyState familyState,
    Member member, {
    required String summary,
    required DateTime? next,
  }) {
    final isMe = member.id == familyState.me.id;
    return Container(
      width: double.infinity,
      color: DarnaColors.primary,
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
                    height: 40,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: SvgPicture.asset(
                        'assets/icons/arrow_left_white.svg',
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
                        '${familyState.householdName} · ${member.roleLabel}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFA8C5BC),
                          height: 1.5,
                          letterSpacing: 0.6,
                        ),
                      ),
                      Text(
                        member.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w600,
                          color: DarnaColors.ivory,
                          height: 1.18,
                          letterSpacing: -0.8,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: DarnaColors.mutedGold, width: 2),
                  ),
                  child: ClipOval(
                    child: Image.asset(member.avatarAsset, fit: BoxFit.cover),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isMe
                            ? 'Your share of the household.'
                            : 'Thanks for your help, ${member.firstName}.',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: DarnaColors.ivory,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            summary,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                              color: Color(0xFFA8C5BC),
                              height: 1.5,
                            ),
                          ),
                          if (next != null) ...[
                            Container(
                              width: 3,
                              height: 3,
                              margin: const EdgeInsets.symmetric(horizontal: 8),
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: DarnaColors.mutedGold,
                              ),
                            ),
                            Text(
                              'Next: ${formatShortDate(next)}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: DarnaColors.mutedGold,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(height: 3, color: DarnaColors.mutedGold),
        ],
      ),
    );
  }

  static const _heading = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w700,
    color: DarnaColors.textPrimary,
    height: 1.0,
  );

  static const _muted = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: DarnaColors.textSecondary,
    height: 1.5,
  );

  BoxDecoration get _card => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(14),
    border: Border.all(color: DarnaColors.border),
    boxShadow: DarnaColors.cardShadow,
  );

  Widget _assignedBills(
    BillsState billsState,
    Member member,
    List<Bill> bills,
    List<Bill> unpaid,
  ) {
    final total = bills.fold<int>(0, (sum, b) => sum + b.amount);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Assigned bills', style: _heading),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          clipBehavior: Clip.antiAlias,
          decoration: _card,
          child: bills.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'No bills assigned to ${member.firstName} yet.',
                    style: _muted,
                  ),
                )
              : Column(
                  children: [
                    for (var i = 0; i < bills.length; i++)
                      _billRow(billsState, bills[i], divider: i > 0),
                    Container(
                      color: const Color(0xFFF7F3E8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${unpaid.length} still to record',
                              style: _muted,
                            ),
                          ),
                          Text(
                            formatDzd(total),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: DarnaColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _billRow(BillsState billsState, Bill bill, {required bool divider}) {
    return InkWell(
      onTap: onBillTap == null ? null : () => onBillTap!(bill.id),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        decoration: BoxDecoration(
          border: divider
              ? const Border(top: BorderSide(color: Color(0xFFF0EDE6)))
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: const Color(0xFFF7F3E8),
                borderRadius: BorderRadius.circular(11),
              ),
              alignment: Alignment.center,
              child: SvgPicture.asset(
                serviceIconAsset(bill.service),
                width: 20,
                height: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    bill.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: DarnaColors.textPrimary,
                      height: 1.4,
                    ),
                  ),
                  Text('Due ${formatShortDate(bill.dueDate)}', style: _muted),
                  const SizedBox(height: 6),
                  DarnaStatusBadge(
                    type: statusBadge(billsState.statusOf(bill)),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              formatDzd(bill.amount),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: DarnaColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tasksSection(
    BuildContext context,
    FamilyState familyState,
    String heading,
    List<HouseholdTask> tasks, {
    required String empty,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(heading, style: _heading),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: _card,
          child: tasks.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Text(empty, style: _muted),
                )
              : Column(
                  children: [
                    for (var i = 0; i < tasks.length; i++)
                      DarnaTaskRow(
                        title: tasks[i].title,
                        subtitle: tasks[i].isDone
                            ? 'Completed ${formatShortDate(tasks[i].completedOn ?? tasks[i].dueDate)}'
                            : '${formatShortDate(tasks[i].dueDate)} · ${tasks[i].category.toLowerCase()}',
                        isCompleted: tasks[i].isDone,
                        showDivider: i < tasks.length - 1,
                        assigneeAvatarAsset: familyState
                            .memberById(tasks[i].assigneeId)
                            .avatarAsset,
                        onToggle: () =>
                            context.read<TasksCubit>().toggleTask(tasks[i].id),
                      ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _linkedPurchasesCard(Member member, List<HouseholdTask> purchases) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: _card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Linked purchases',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: DarnaColors.textPrimary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            purchases.isEmpty
                ? 'No purchases assigned to ${member.firstName} yet. You can share a shopping responsibility from Family Space.'
                : purchases.map((p) => p.title).join(' · '),
            style: _muted,
          ),
        ],
      ),
    );
  }

  Widget _assignAnotherButton() {
    return GestureDetector(
      onTap: onAssignResponsibility,
      child: Container(
        width: double.infinity,
        height: 50,
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.all(Radius.circular(14)),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0F4D46), Color(0xFF1A6459)],
          ),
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
          'Assign another responsibility',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: DarnaColors.ivory,
          ),
        ),
      ),
    );
  }
}
