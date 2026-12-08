import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:darna_app/core/utils/formatters.dart';
import 'package:darna_app/core/theme/darna_colors.dart';
import 'package:darna_app/core/utils/l10n.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:darna_app/features/bills/logic/bills_cubit.dart';
import 'package:darna_app/features/bills/logic/bills_state.dart';
import 'package:darna_app/features/planner/logic/tasks_cubit.dart';
import 'package:darna_app/features/planner/logic/tasks_state.dart';
import 'package:darna_app/features/family/logic/family_cubit.dart';
import 'package:darna_app/features/family/logic/family_state.dart';
import 'package:darna_app/features/family/data/models/member.dart';
import 'package:darna_app/features/bills/data/models/bill.dart';
import 'package:darna_app/features/planner/data/models/household_task.dart';
import 'package:darna_app/core/widgets/widgets.dart';

/// Family Space overview screen (`06 — Family Space / 10 Family Space Overview`).
class FamilySpaceScreen extends StatefulWidget {
  const FamilySpaceScreen({
    super.key,
    this.onInvite,
    this.onJoin,
    this.onAssignResponsibility,
    this.onAllBills,
    this.onTodoList,
    this.onTabSelected,
    this.onMemberTap,
    this.onBillTap,
  });

  final VoidCallback? onInvite;

  /// "Have an invite code? Join a household" (hidden when null).
  final VoidCallback? onJoin;
  final VoidCallback? onAssignResponsibility;
  final VoidCallback? onAllBills;
  final VoidCallback? onTodoList;
  final ValueChanged<DarnaNavTab>? onTabSelected;

  /// Called with a member id when an active member row is tapped.
  final ValueChanged<String>? onMemberTap;

  /// Called with a bill id when a shared bill row is tapped.
  final ValueChanged<String>? onBillTap;

  @override
  State<FamilySpaceScreen> createState() => _FamilySpaceScreenState();
}

class _FamilySpaceScreenState extends State<FamilySpaceScreen> {
  DarnaNavTab _tab = DarnaNavTab.family;

  @override
  Widget build(BuildContext context) {
    final billsState = context.watch<BillsCubit>().state;
    final tasksState = context.watch<TasksCubit>().state;
    final familyState = context.watch<FamilyCubit>().state;
    return Scaffold(
      backgroundColor: DarnaColors.ivory,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _HouseholdHeader(billsState: billsState, tasksState: tasksState, familyState: familyState, onInvite: widget.onInvite),
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFC7E4DB), Colors.white],
                  ),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _WeeklyOverviewCard(
                        billsState: billsState, tasksState: tasksState, familyState: familyState,
                        onAssign: widget.onAssignResponsibility,
                      ),
                      const SizedBox(height: 16),
                      _MembersSection(
                        billsState: billsState, tasksState: tasksState, familyState: familyState,
                        onMemberTap: widget.onMemberTap,
                        onInvite: widget.onInvite,
                      ),
                      if (widget.onJoin != null)
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: TextButton(
                            key: const ValueKey('family-join'),
                            onPressed: widget.onJoin,
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              foregroundColor: DarnaColors.primary,
                            ),
                            child: Text(
                              context.l10n.familyJoinLink,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: 16),
                      _SharedBillsSection(
                        billsState: billsState, tasksState: tasksState, familyState: familyState,
                        onAllBills: widget.onAllBills,
                        onBillTap: widget.onBillTap,
                      ),
                      const SizedBox(height: 16),
                      _SharedTasksSection(
                        billsState: billsState, tasksState: tasksState, familyState: familyState,
                        onTodoList: widget.onTodoList,
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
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
    );
  }
}

class _HouseholdHeader extends StatelessWidget {
  const _HouseholdHeader({required this.billsState, required this.tasksState, required this.familyState, this.onInvite});

  final BillsState billsState;
  final TasksState tasksState;
  final FamilyState familyState;
  final VoidCallback? onInvite;

  @override
  Widget build(BuildContext context) {
    final active = familyState.activeMembers;
    final pending = familyState.pendingInviteCount;
    final l10n = context.l10n;
    final countLine = l10n.familyMemberCount(active.length) +
        (pending > 0 ? l10n.familyPendingCount(pending) : '');
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: DarnaColors.primary,
        boxShadow: [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 4,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [Color(0x002E6F63), Color(0x400F4D46)],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.familyEyebrow,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0x99D4AF37),
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            familyState.householdName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                              color: DarnaColors.ivory,
                              height: 1.15,
                              letterSpacing: -0.8,
                            ),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: onInvite,
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.09),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.13),
                          ),
                        ),
                        alignment: Alignment.center,
                        child: SvgPicture.asset(
                          'assets/icons/user_plus.svg',
                          width: 20,
                          height: 20,
                          colorFilter: const ColorFilter.mode(
                            DarnaColors.ivory,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.familyTagline,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: Color(0xCCF7F3E8),
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (var i = 0; i < active.length && i < 4; i++)
                      Transform.translate(
                        offset: Offset(-10.0 * i, 0),
                        child: _AvatarCircle(asset: active[i].avatarAsset),
                      ),
                    Transform.translate(
                      offset: Offset(-10.0 * (active.length.clamp(0, 4)) + 4, 0),
                      child: GestureDetector(
                        onTap: onInvite,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Text(
                            l10n.familyInviteButton,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: DarnaColors.ivory,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  countLine,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xCCF7F3E8),
                  ),
                ),
              ],
            ),
          ),
          PositionedDirectional(
            start: 0,
            end: 0,
            bottom: 3,
            child: Container(
              height: 3,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    DarnaColors.mutedGold,
                    DarnaColors.mutedGold,
                    Colors.transparent,
                  ],
                  stops: [0.0, 0.4, 0.7, 1.0],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AvatarCircle extends StatelessWidget {
  const _AvatarCircle({required this.asset});

  final String asset;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: DarnaColors.primary, width: 2),
      ),
      child: ClipOval(child: Image.asset(asset, fit: BoxFit.cover)),
    );
  }
}

class _WeeklyOverviewCard extends StatelessWidget {
  const _WeeklyOverviewCard({required this.billsState, required this.tasksState, required this.familyState, this.onAssign});

  final BillsState billsState;
  final TasksState tasksState;
  final FamilyState familyState;
  final VoidCallback? onAssign;

  @override
  Widget build(BuildContext context) {
    final today = billsState.today;
    final weekEnd = today.add(const Duration(days: 6));
    final summary = billsState.monthSummary;
    final openThisWeek = tasksState.tasks
        .where((t) => !t.isDone && !t.dueDate.isAfter(weekEnd))
        .length;
    final next = billsState.nextUpcomingBill;
    final l10n = context.l10n;
    final english = Localizations.localeOf(context).languageCode == 'en';
    final weekLabel = weekEnd.month == today.month && english
        ? '${formatShortDate(today).replaceAll(' 0', ' ')}–${weekEnd.day}'
        : '${formatShortDate(today)} – ${formatShortDate(weekEnd)}';
    final message = next == null
        ? l10n.familyAllRecorded
        : l10n.familyCouldSomeoneHelp(
            next.title,
            formatMonthDay(next.dueDate),
            familyState.memberById(next.responsibleId).firstName,
          );

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: DarnaColors.sageTint,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1C09332B),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.familyThisWeek,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: DarnaColors.primary,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: DarnaColors.primary.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  weekLabel,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: DarnaColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  value: '${summary.unpaidCount}',
                  label: l10n.familyBillsToRecord,
                  footer: formatDzd(summary.remaining),
                  emphasizeFooter: true,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatTile(
                  value: '$openThisWeek',
                  label: l10n.familyOpenTasks,
                  footer: l10n.familyThisWeekFooter,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: DarnaColors.textPrimary,
              height: 18 / 13,
            ),
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: onAssign,
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: DarnaColors.primary,
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x3309332B),
                    blurRadius: 12,
                    offset: Offset(0, 7),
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
                    colorFilter: const ColorFilter.mode(
                      DarnaColors.ivory,
                      BlendMode.srcIn,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                    context.l10n.familyAssign,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: DarnaColors.ivory,
                    ),
                  ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.value,
    required this.label,
    required this.footer,
    this.emphasizeFooter = false,
  });

  final String value;
  final String label;
  final String footer;
  final bool emphasizeFooter;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: DarnaColors.surface,
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1209332B),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: DarnaColors.primary,
              height: 1.0,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Color(0xFF2E6F63),
              height: 16 / 12,
            ),
          ),
          Text(
            footer,
            style: TextStyle(
              fontSize: 12,
              fontWeight: emphasizeFooter ? FontWeight.w600 : FontWeight.w400,
              color: emphasizeFooter
                  ? DarnaColors.textPrimary
                  : DarnaColors.textSecondary,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, {this.action, this.onAction});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: DarnaColors.textPrimary,
              height: 1.2,
            ),
          ),
        ),
        if (action != null)
          GestureDetector(
            onTap: onAction,
            child: Text(
              action!,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: DarnaColors.primary,
              ),
            ),
          ),
      ],
    );
  }
}

BoxDecoration get _cardDecoration => BoxDecoration(
      color: DarnaColors.surface,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: DarnaColors.border),
      boxShadow: const [
        BoxShadow(
          color: Color(0x1C09332B),
          blurRadius: 18,
          offset: Offset(0, 8),
        ),
      ],
    );

class _MembersSection extends StatelessWidget {
  const _MembersSection({
    required this.billsState, required this.tasksState, required this.familyState,
    this.onMemberTap,
    this.onInvite,
  });

  final BillsState billsState;
  final TasksState tasksState;
  final FamilyState familyState;
  final ValueChanged<String>? onMemberTap;
  final VoidCallback? onInvite;

  @override
  Widget build(BuildContext context) {
    final members = familyState.members;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(context.l10n.familyMembers,
            action: context.l10n.familyInvite, onAction: onInvite),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: _cardDecoration,
          child: Column(
            children: [
              for (var i = 0; i < members.length; i++)
                _MemberRow(
                  member: members[i],
                  isMe: members[i].id == familyState.me.id,
                  showDivider: i < members.length - 1,
                  onTap: members[i].isPending || onMemberTap == null
                      ? null
                      : () => onMemberTap!(members[i].id),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({
    required this.member,
    required this.isMe,
    required this.showDivider,
    this.onTap,
  });

  final Member member;
  final bool isMe;
  final bool showDivider;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final subtitle = member.isPending
        ? context.l10n.familyInvitationPending(member.inviteCode ?? '')
        : context.l10n.role(member.role);
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          border: showDivider
              ? const Border(bottom: BorderSide(color: DarnaColors.border))
              : null,
        ),
        child: Row(
          children: [
            if (member.isPending)
              const CircleAvatar(
                radius: 18,
                backgroundColor: Color(0xFFDCE7D8),
                child: Icon(Icons.mail_outline, size: 18, color: Color(0xFF254C3B)),
              )
            else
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
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: DarnaColors.textPrimary,
                      height: 1.4,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: DarnaColors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            if (isMe)
              Padding(
                padding: EdgeInsetsDirectional.only(start: 8),
                child: Text(
                  context.l10n.commonYou,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: DarnaColors.primary,
                  ),
                ),
              ),
            if (onTap != null)
              const Icon(Icons.chevron_right,
                  size: 18, color: DarnaColors.textSecondary),
          ],
        ),
      ),
    );
  }
}

class _SharedBillsSection extends StatelessWidget {
  const _SharedBillsSection({
    required this.billsState, required this.tasksState, required this.familyState,
    this.onAllBills,
    this.onBillTap,
  });

  final BillsState billsState;
  final TasksState tasksState;
  final FamilyState familyState;
  final VoidCallback? onAllBills;
  final ValueChanged<String>? onBillTap;

  @override
  Widget build(BuildContext context) {
    final unpaid = billsState.bills
        .where((b) => billsState.statusOf(b) != BillStatus.paid)
        .take(3)
        .toList();
    final paid =
        billsState.bills.where((b) => billsState.statusOf(b) == BillStatus.paid).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(
          context.l10n.familyWhoTakesCare,
          action: context.l10n.homeAllBills,
          onAction: onAllBills,
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          decoration: _cardDecoration,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (unpaid.isEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    context.l10n.familyAllPaid,
                    style: TextStyle(
                      fontSize: 13,
                      color: DarnaColors.textSecondary,
                    ),
                  ),
                ),
              for (var i = 0; i < unpaid.length; i++)
                _BillRow(
                  bill: unpaid[i],
                  billsState: billsState, tasksState: tasksState, familyState: familyState,
                  showDivider: i < unpaid.length - 1,
                  onTap: onBillTap == null
                      ? null
                      : () => onBillTap!(unpaid[i].id),
                ),
              for (final bill in paid)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    _paidLine(context, bill),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: DarnaColors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  String _paidLine(BuildContext context, Bill bill) {
    final payment = billsState
        .paymentsFor(bill.id)
        .firstWhere((p) => p.forDueDate == bill.dueDate);
    return context.l10n.familyPaidLine(
      bill.title,
      formatDzd(payment.amount),
      familyState.memberById(payment.paidById).firstName,
      formatShortDate(payment.paidOn),
    );
  }
}

class _BillRow extends StatelessWidget {
  const _BillRow({
    required this.bill,
    required this.billsState, required this.tasksState, required this.familyState,
    required this.showDivider,
    this.onTap,
  });

  final Bill bill;
  final BillsState billsState;
  final TasksState tasksState;
  final FamilyState familyState;
  final bool showDivider;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final overdue = billsState.statusOf(bill) == BillStatus.overdue;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          border: showDivider
              ? const Border(bottom: BorderSide(color: DarnaColors.border))
              : null,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: DarnaColors.sageTint,
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: SvgPicture.asset(serviceIconAsset(bill.service),
                  width: 20, height: 20),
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
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${formatShortDate(bill.dueDate)} · '
                    '${familyState.memberById(bill.responsibleId).firstName}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: DarnaColors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: overdue
                          ? DarnaColors.errorBackground
                          : DarnaColors.sageTint,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SvgPicture.asset(
                          'assets/icons/clock_3.svg',
                          width: 12,
                          height: 12,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          overdue
                              ? context.l10n.statusOverdue
                              : context.l10n.statusUpcoming,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: overdue
                                ? DarnaColors.errorForeground
                                : DarnaColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              formatDzd(bill.amount),
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: DarnaColors.textPrimary,
                height: 1.0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SharedTasksSection extends StatelessWidget {
  const _SharedTasksSection({required this.billsState, required this.tasksState, required this.familyState, this.onTodoList});

  final BillsState billsState;
  final TasksState tasksState;
  final FamilyState familyState;
  final VoidCallback? onTodoList;

  String _when(BuildContext context, HouseholdTask task) {
    final days = task.dueDate.difference(billsState.today).inDays;
    final date = formatShortDate(task.dueDate);
    return switch (days) {
      0 => context.l10n.familyWhenToday(date),
      1 => context.l10n.familyWhenTomorrow(date),
      < 0 => context.l10n.familyWhenOverdue(date),
      _ => date,
    };
  }

  @override
  Widget build(BuildContext context) {
    final open = tasksState.tasks.where((t) => !t.isDone).take(3).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(
          context.l10n.familyLittleThings,
          action: context.l10n.homeTodoList,
          onAction: onTodoList,
        ),
        const SizedBox(height: 8),
        if (open.isEmpty)
          Text(
            context.l10n.familyNothingOpen,
            style: TextStyle(fontSize: 13, color: DarnaColors.textSecondary),
          ),
        for (final task in open)
          DarnaTaskRow(
            title: task.title,
            subtitle:
                '${_when(context, task)} · ${familyState.memberById(task.assigneeId).firstName}',
            isCompleted: task.isDone,
            assigneeAvatarAsset: familyState.memberById(task.assigneeId).avatarAsset,
            assigneeName: familyState.memberById(task.assigneeId).firstName,
            onToggle: () => context.read<TasksCubit>().toggleTask(task.id),
          ),
      ],
    );
  }
}
