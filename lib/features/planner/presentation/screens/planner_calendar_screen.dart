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
import 'package:darna_app/features/planner/logic/holidays_cubit.dart';
import 'package:darna_app/features/planner/logic/holidays_state.dart';
import 'package:darna_app/features/family/logic/family_cubit.dart';
import 'package:darna_app/features/family/logic/family_state.dart';
import 'package:darna_app/features/bills/data/models/bill.dart';
import 'package:darna_app/core/widgets/widgets.dart';
import 'package:darna_app/features/planner/presentation/widgets/month_calendar.dart';

/// Planner Calendar screen (`07 — Planner / 14 Planner Calendar`).
///
/// Shows the household's bills, recorded payments and tasks by day.
class PlannerCalendarScreen extends StatefulWidget {
  const PlannerCalendarScreen({
    super.key,
    this.onBack,
    this.onAddEvent,
    this.onTabSelected,
    this.onBillTap,
  });

  final VoidCallback? onBack;
  final VoidCallback? onAddEvent;
  final ValueChanged<DarnaNavTab>? onTabSelected;

  /// Called with a bill id when a bill or payment row is tapped.
  final ValueChanged<String>? onBillTap;

  @override
  State<PlannerCalendarScreen> createState() => _PlannerCalendarScreenState();
}

/// One line in the day list or "Coming up".
class _AgendaItem {
  const _AgendaItem({
    required this.date,
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isOpen,
    this.billId,
    this.isHoliday = false,
  });

  /// A public holiday (red calendar dot, not the gold "planned" one).
  final bool isHoliday;

  final DateTime date;
  final String badge;
  final String title;
  final String subtitle;
  final IconData icon;

  /// Unpaid bill or unfinished task.
  final bool isOpen;
  final String? billId;
}

IconData _serviceIcon(DarnaServiceType s) => switch (s) {
      DarnaServiceType.electricity => Icons.bolt,
      DarnaServiceType.water => Icons.water_drop_outlined,
      DarnaServiceType.gas => Icons.local_fire_department_outlined,
      DarnaServiceType.rent => Icons.key_outlined,
      DarnaServiceType.housingInstallments => Icons.home_outlined,
    };

/// Every bill due date, earlier payment, task and public holiday, in date
/// order.
List<_AgendaItem> _agenda(AppLocalizations l10n, BillsState billsState,
    TasksState tasksState, FamilyState familyState, HolidaysState holidays) {
  final items = <_AgendaItem>[];
  for (final list in holidays.byYear.values) {
    for (final h in list) {
      items.add(_AgendaItem(
        date: h.date,
        badge: l10n.holidayBadge,
        title: l10n.holiday(h),
        subtitle: l10n.holidayPublic,
        icon: Icons.celebration_outlined,
        isOpen: true,
        isHoliday: true,
      ));
    }
  }
  for (final bill in billsState.bills) {
    final status = billsState.statusOf(bill);
    final who = familyState.memberById(bill.responsibleId).firstName;
    items.add(_AgendaItem(
      date: bill.dueDate,
      badge: l10n.calBillBadge,
      title: l10n.calBillDue(bill.title),
      subtitle: '${formatDzd(bill.amount)} · $who · ${switch (status) {
        BillStatus.paid => l10n.commonPaid,
        BillStatus.overdue => l10n.statusOverdue,
        BillStatus.upcoming => l10n.commonUnpaid,
      }}',
      icon: _serviceIcon(bill.service),
      isOpen: status != BillStatus.paid,
      billId: bill.id,
    ));
    for (final p in billsState.paymentsFor(bill.id)) {
      // The current cycle's payment is already shown by the bill's status.
      if (p.forDueDate == bill.dueDate && p.paidOn == bill.dueDate) continue;
      items.add(_AgendaItem(
        date: p.paidOn,
        badge: l10n.calPaidBadge,
        title: l10n.calBillPaid(bill.title),
        subtitle:
            '${formatDzd(p.amount)} · ${familyState.memberById(p.paidById).firstName}',
        icon: _serviceIcon(bill.service),
        isOpen: false,
        billId: bill.id,
      ));
    }
  }
  for (final task in tasksState.tasks) {
    items.add(_AgendaItem(
      date: task.dueDate,
      badge: l10n.category(task.category).toUpperCase(),
      title: task.title,
      subtitle:
          '${familyState.memberById(task.assigneeId).firstName} · ${task.isDone ? l10n.commonDone : l10n.commonOpen}',
      icon: Icons.checklist,
      isOpen: !task.isDone,
    ));
  }
  items.sort((a, b) => a.date.compareTo(b.date));
  return items;
}

class _PlannerCalendarScreenState extends State<PlannerCalendarScreen> {
  DarnaNavTab _tab = DarnaNavTab.planner;
  DateTime? _month;
  DateTime? _selected;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final today = context.read<BillsCubit>().state.today;
    _selected ??= today;
    _month ??= DateTime(today.year, today.month);
  }

  void _select(DateTime day) {
    setState(() {
      _selected = day;
      _month = DateTime(day.year, day.month);
    });
    context.read<HolidaysCubit>().loadYear(day.year);
  }

  /// Shows [month] and loads that year's public holidays if needed.
  void _changeMonth(DateTime month) {
    setState(() => _month = month);
    context.read<HolidaysCubit>().loadYear(month.year);
  }

  @override
  Widget build(BuildContext context) {
    final billsState = context.watch<BillsCubit>().state;
    final tasksState = context.watch<TasksCubit>().state;
    final familyState = context.watch<FamilyCubit>().state;
    final holidays = context.watch<HolidaysCubit>().state;
    final agenda = _agenda(
        context.l10n, billsState, tasksState, familyState, holidays);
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
              _buildHeading(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(22, 0, 22, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _calendarCard(billsState, agenda),
                      const SizedBox(height: 14),
                      _selectedDayCard(billsState, agenda),
                      const SizedBox(height: 14),
                      _comingUp(billsState, agenda),
                    ],
                  ),
                ),
              ),
              _buildActionFooter(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: DarnaBottomNavBar(
        selectedTab: _tab,
        onTabSelected: (t) {
          setState(() => _tab = t);
          widget.onTabSelected?.call(t);
        },
      ),
    );
  }

  Widget _buildHeading() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
      child: Row(
        children: [
          if (widget.onBack != null)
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
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.calEyebrow,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: DarnaColors.textSecondary,
                    height: 1.0,
                    letterSpacing: 0.6,
                  ),
                ),
                Text(
                  context.l10n.calTitle,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A2E23),
                    height: 1.18,
                    letterSpacing: -0.9,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: widget.onAddEvent,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0F09151B),
                    blurRadius: 3,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child:
                  const Icon(Icons.add, size: 20, color: DarnaColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _calendarCard(BillsState billsState, List<_AgendaItem> agenda) {
    return MonthCalendar(
      month: _month!,
      today: billsState.today,
      selected: _selected,
      activeDays: {
        for (final i in agenda)
          if (!i.isHoliday) i.date,
      },
      holidayDays: {
        for (final i in agenda)
          if (i.isHoliday) i.date,
      },
      onSelect: _select,
      onMonthChanged: _changeMonth,
    );
  }

  BoxDecoration get _cardDecoration => BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8E4DA)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F0F4D46),
            blurRadius: 3,
            offset: Offset(0, 3),
          ),
        ],
      );

  Widget _selectedDayCard(BillsState billsState, List<_AgendaItem> agenda) {
    final day = _selected!;
    final items = agenda.where((i) => i.date == day).toList();
    final heading =
        '${formatMonthDay(day)}${day == billsState.today ? context.l10n.calTodaySuffix : ''}';
    return Container(
      key: const ValueKey('selected-day-card'),
      width: double.infinity,
      decoration: _cardDecoration,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
            child: Text(
              heading,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFF2E6F63),
              ),
            ),
          ),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
              child: Text(
                context.l10n.calNothingPlanned(formatMonthDay(day)),
                style: const TextStyle(
                  fontSize: 13,
                  color: DarnaColors.textSecondary,
                  height: 1.5,
                ),
              ),
            ),
          for (var i = 0; i < items.length; i++)
            _agendaRow(items[i], divider: i > 0),
        ],
      ),
    );
  }

  Widget _comingUp(BillsState billsState, List<_AgendaItem> agenda) {
    final next = agenda
        .where((i) => i.isOpen && i.date.isAfter(billsState.today))
        .take(3)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 3,
              height: 18,
              margin: const EdgeInsetsDirectional.only(end: 8),
              decoration: const BoxDecoration(
                color: DarnaColors.navActive,
                borderRadius: BorderRadius.all(Radius.circular(2)),
              ),
            ),
            Text(
              context.l10n.calComingUp,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A2E23),
                height: 1.0,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          key: const ValueKey('coming-up-card'),
          width: double.infinity,
          decoration: _cardDecoration,
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              if (next.isEmpty)
                Padding(
                  padding: EdgeInsets.all(14),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      context.l10n.calNothingElse,
                      style: TextStyle(
                        fontSize: 13,
                        color: DarnaColors.textSecondary,
                        height: 1.5,
                      ),
                    ),
                  ),
                ),
              for (var i = 0; i < next.length; i++)
                _agendaRow(next[i], divider: i > 0, showDate: true),
            ],
          ),
        ),
      ],
    );
  }

  Widget _agendaRow(
    _AgendaItem item, {
    required bool divider,
    bool showDate = false,
  }) {
    final onTap = item.billId == null || widget.onBillTap == null
        ? null
        : () => widget.onBillTap!(item.billId!);
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
        decoration: BoxDecoration(
          border: divider
              ? const Border(top: BorderSide(color: Color(0xFFE8E4DA)))
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: item.isHoliday
                    ? DarnaColors.errorBackground
                    : item.billId != null
                        ? const Color(0xFFDCE7D8)
                        : const Color(0xFFEBF2EB),
                borderRadius: BorderRadius.circular(8),
              ),
              alignment: Alignment.center,
              child: Icon(item.icon,
                  size: 18,
                  color: item.isHoliday
                      ? DarnaColors.errorForeground
                      : const Color(0xFF254C3B)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    showDate
                        ? '${item.badge} · ${formatShortDate(item.date)}'
                        : item.badge,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF2E6F63),
                      letterSpacing: 0.5,
                    ),
                  ),
                  Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1A2E23),
                      height: 1.4,
                    ),
                  ),
                  Text(
                    item.subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: Color(0xFF7D8880),
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            if (onTap != null)
              const Icon(Icons.chevron_right,
                  size: 16, color: Color(0xFF7D8880)),
          ],
        ),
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
            onTap: widget.onAddEvent,
            child: Container(
              width: double.infinity,
              height: 52,
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(14)),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF2E6F63), Color(0xFF0F4D46)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x330F4D46),
                    blurRadius: 12,
                    offset: Offset(0, 7),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  context.l10n.calAddEvent,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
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
