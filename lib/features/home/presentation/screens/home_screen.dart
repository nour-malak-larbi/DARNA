import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:darna_app/core/utils/formatters.dart';
import 'package:darna_app/core/utils/l10n.dart';
import 'package:darna_app/core/theme/darna_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:darna_app/features/bills/logic/bills_cubit.dart';
import 'package:darna_app/features/bills/logic/bills_state.dart';
import 'package:darna_app/features/planner/logic/tasks_cubit.dart';
import 'package:darna_app/features/planner/logic/tasks_state.dart';
import 'package:darna_app/features/family/logic/family_cubit.dart';
import 'package:darna_app/features/family/logic/family_state.dart';
import 'package:darna_app/features/bills/data/models/bill.dart';
import 'package:darna_app/features/planner/data/models/household_task.dart';
import 'package:darna_app/core/widgets/widgets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.onTabSelected,
    this.onAllBills,
    this.onServiceTap,
    this.onAddObligation,
    this.onReviewBill,
    this.onOpenPlanner,
    this.onOpenFamilySpace,
    this.onOpenTodoList,
    this.onOpenSalary,
  });

  final ValueChanged<DarnaNavTab>? onTabSelected;
  final VoidCallback? onAllBills;

  /// Called when one of the "Your services" cards is tapped.
  final ValueChanged<DarnaServiceType>? onServiceTap;
  final VoidCallback? onAddObligation;
  /// Called with the id of the bill shown in the next-up card.
  final ValueChanged<String>? onReviewBill;
  final VoidCallback? onOpenPlanner;
  final VoidCallback? onOpenFamilySpace;
  final VoidCallback? onOpenTodoList;
  final VoidCallback? onOpenSalary;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DarnaNavTab _tab = DarnaNavTab.home;

  String _reminderSubtitle(HouseholdTask task, FamilyState familyState) {
    final today = context.read<TasksCubit>().state.today;
    final days = task.dueDate.difference(today).inDays;
    final l10n = context.l10n;
    final when = switch (days) {
      0 => l10n.commonToday,
      1 => l10n.commonTomorrow,
      < 0 => l10n.commonOverdue,
      _ => formatShortDate(task.dueDate),
    };
    final who = familyState.memberById(task.assigneeId).firstName;
    return l10n.homeTaskSubtitle(when, who, l10n.category(task.category).toLowerCase());
  }

  /// Overdue bills, bills due within a week, and tasks due today or earlier.
  List<_Reminder> _reminders(BillsState billsState, TasksState tasksState, FamilyState familyState) {
    final items = <_Reminder>[];
    final l10n = context.l10n;
    for (final bill in billsState.bills) {
      final status = billsState.statusOf(bill);
      if (status == BillStatus.paid) continue;
      final days = bill.dueDate.difference(billsState.today).inDays;
      if (days > 7) continue;
      final who = familyState.memberById(bill.responsibleId).firstName;
      items.add(_Reminder(
        title: switch (days) {
          < 0 => l10n.homeBillOverdue(bill.title),
          0 => l10n.homeBillDueToday(bill.title),
          1 => l10n.homeBillDueTomorrow(bill.title),
          _ => l10n.homeBillDueInDays(bill.title, days),
        },
        subtitle:
            '${formatShortDate(bill.dueDate)} · ${formatDzd(bill.amount)} · $who',
        isOverdue: days < 0,
        onTap: widget.onReviewBill == null
            ? null
            : () => widget.onReviewBill!(bill.id),
      ));
    }
    for (final task in tasksState.tasks) {
      if (task.isDone || task.dueDate.isAfter(billsState.today)) continue;
      final who = familyState.memberById(task.assigneeId).firstName;
      final overdue = task.dueDate.isBefore(billsState.today);
      items.add(_Reminder(
        title: task.title,
        subtitle: overdue
            ? l10n.homeTaskOverdue(formatShortDate(task.dueDate), who)
            : l10n.homeTaskToday(who),
        isOverdue: overdue,
        isTask: true,
        onTap: widget.onOpenTodoList,
      ));
    }
    return items;
  }

  void _showReminders(List<_Reminder> reminders) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: DarnaColors.ivory,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          key: const ValueKey('reminders-sheet'),
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.homeReminders,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: DarnaColors.primary,
                ),
              ),
              const SizedBox(height: 12),
              if (reminders.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    context.l10n.homeAllCaughtUp,
                    style: const TextStyle(
                      fontSize: 14,
                      color: DarnaColors.textSecondary,
                    ),
                  ),
                ),
              for (final r in reminders)
                InkWell(
                  onTap: r.onTap == null
                      ? null
                      : () {
                          Navigator.of(sheetContext).pop();
                          r.onTap!();
                        },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: r.isOverdue
                                ? DarnaColors.errorBackground
                                : DarnaColors.sageTint,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            r.isTask ? Icons.checklist : Icons.receipt_long,
                            size: 18,
                            color: r.isOverdue
                                ? DarnaColors.errorForeground
                                : DarnaColors.primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                r.title,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: DarnaColors.textPrimary,
                                ),
                              ),
                              Text(
                                r.subtitle,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: DarnaColors.textSecondary,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (r.onTap != null)
                          const Icon(Icons.chevron_right,
                              size: 18, color: DarnaColors.textSecondary),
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

  @override
  Widget build(BuildContext context) {
    final billsState = context.watch<BillsCubit>().state;
    final tasksState = context.watch<TasksCubit>().state;
    final familyState = context.watch<FamilyCubit>().state;
    final nextBill = billsState.nextUpcomingBill;
    final reminders = _reminders(billsState, tasksState, familyState);
    return Scaffold(
      backgroundColor: DarnaColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _HeroSection(
                      firstName: familyState.me.firstName,
                      householdName: familyState.householdName,
                      avatarAsset: familyState.me.avatarAsset,
                      hasReminders: reminders.isNotEmpty,
                      onBell: () => _showReminders(reminders),
                      onHousehold: widget.onOpenFamilySpace,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (nextBill != null) ...[
                            _UpcomingBillCard(
                              bill: nextBill,
                              responsibleFirstName: familyState
                                  .memberById(nextBill.responsibleId)
                                  .firstName,
                              daysUntilDue: nextBill.dueDate
                                  .difference(billsState.today)
                                  .inDays,
                              onReviewBill: widget.onReviewBill == null
                                  ? null
                                  : () => widget.onReviewBill!(nextBill.id),
                            ),
                            const SizedBox(height: 16),
                          ],
                          _ServicesSection(
                            onAllBills: widget.onAllBills,
                            onServiceTap: widget.onServiceTap,
                          ),
                          const SizedBox(height: 16),
                          _AddObligationButton(
                            onTap: widget.onAddObligation,
                          ),
                          const SizedBox(height: 16),
                          _QuickAccessSection(
                            onFamilySpace: widget.onOpenFamilySpace,
                            onTodoList: widget.onOpenTodoList,
                            onSalary: widget.onOpenSalary,
                          ),
                          const SizedBox(height: 16),
                          if (tasksState.nextOpenTask != null) ...[
                            _RemindersSection(
                              title: tasksState.nextOpenTask!.title,
                              subtitle: _reminderSubtitle(
                                  tasksState.nextOpenTask!, familyState),
                              onOpenTask: widget.onOpenTodoList,
                              onOpenPlanner: widget.onOpenPlanner,
                            ),
                            const SizedBox(height: 16),
                          ],
                        ],
                      ),
                    ),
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
    );
  }
}

class _Reminder {
  const _Reminder({
    required this.title,
    required this.subtitle,
    required this.isOverdue,
    this.isTask = false,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final bool isOverdue;
  final bool isTask;
  final VoidCallback? onTap;
}

class _HeroSection extends StatelessWidget {
  const _HeroSection({
    required this.firstName,
    required this.householdName,
    required this.avatarAsset,
    required this.hasReminders,
    this.onBell,
    this.onHousehold,
  });

  final String firstName;
  final String householdName;
  final String avatarAsset;
  final bool hasReminders;
  final VoidCallback? onBell;
  final VoidCallback? onHousehold;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 204,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFC7E4DB), Colors.white],
        ),
      ),
      child: Stack(
        children: [
          PositionedDirectional(
            start: 104,
            top: 10,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.l10n.homeGoodMorning, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: DarnaColors.textPrimary, height: 1.14, letterSpacing: -0.8)),
                Text(firstName, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: DarnaColors.textPrimary, height: 1.14, letterSpacing: -0.8)),
              ],
            ),
          ),
          PositionedDirectional(
            end: 24,
            top: 12,
            child: GestureDetector(
              key: const ValueKey('home-bell'),
              onTap: onBell,
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F0E5),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
                ),
                alignment: Alignment.center,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    SvgPicture.asset('assets/icons/bell.svg', width: 18, height: 18),
                    if (hasReminders)
                      PositionedDirectional(
                        end: -2,
                        top: -2,
                        child: Container(
                          key: const ValueKey('bell-dot'),
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: DarnaColors.mutedGold,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          PositionedDirectional(
            start: 24,
            top: 108,
            child: GestureDetector(
              onTap: onHousehold,
              child: Container(
              height: 32,
              padding: const EdgeInsetsDirectional.only(start: 10, end: 14),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipOval(child: Image.asset(avatarAsset, width: 22, height: 22, fit: BoxFit.cover)),
                  const SizedBox(width: 8),
                  Text(householdName, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: DarnaColors.textPrimary)),
                ],
              ),
            ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UpcomingBillCard extends StatelessWidget {
  const _UpcomingBillCard({
    required this.bill,
    required this.responsibleFirstName,
    required this.daysUntilDue,
    this.onReviewBill,
  });

  final Bill bill;
  final String responsibleFirstName;
  final int daysUntilDue;
  final VoidCallback? onReviewBill;

  String _dueLabel(AppLocalizations l10n) => switch (daysUntilDue) {
        0 => l10n.homeNextUpToday,
        1 => l10n.homeNextUpTomorrow,
        _ => l10n.homeNextUpInDays(daysUntilDue),
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      constraints: const BoxConstraints(minHeight: 156),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [DarnaColors.primary, Color(0xFF2E6F63)],
        ),
        boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 2, offset: Offset(0, 4))],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Opacity(
                opacity: 0.15,
                child: Image.asset('assets/images/home/card_flow_art.png', fit: BoxFit.cover),
              ),
            ),
          ),
          PositionedDirectional(
            start: 20,
            top: 0,
            child: Container(
              width: 60,
              height: 2,
              decoration: BoxDecoration(
                color: DarnaColors.mutedGold,
                borderRadius: BorderRadius.all(Radius.circular(1)),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Row(
                        children: [
                          SvgPicture.asset('assets/icons/clock_3.svg', width: 12, height: 12, colorFilter: const ColorFilter.mode(DarnaColors.mutedGold, BlendMode.srcIn)),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(_dueLabel(l10n), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: DarnaColors.mutedGold, letterSpacing: 0.8)),
                          ),
                        ],
                      ),
                    ),
                    SvgPicture.asset('assets/icons/zap.svg', width: 20, height: 20, colorFilter: const ColorFilter.mode(DarnaColors.ivory, BlendMode.srcIn)),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.homeBillDueOn(bill.title, formatMonthDay(bill.dueDate)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: DarnaColors.ivory, height: 1.3),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(formatDzd(bill.amount), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: -1)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(l10n.homeIsOnIt(responsibleFirstName), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Color(0xFFD9EDD9))),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: onReviewBill,
                  child: Container(
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.arrow_forward, size: 14, color: DarnaColors.ivory),
                        const SizedBox(width: 8),
                        Text(l10n.homeReviewBill, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: DarnaColors.ivory)),
                      ],
                    ),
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

class _ServicesSection extends StatelessWidget {
  const _ServicesSection({this.onAllBills, this.onServiceTap});

  final VoidCallback? onAllBills;
  final ValueChanged<DarnaServiceType>? onServiceTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final services = [
      for (final s in DarnaServiceType.values)
        (
          s,
          s == DarnaServiceType.housingInstallments
              ? l10n.homeHousingShort
              : l10n.service(s),
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(l10n.homeYourServices, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: DarnaColors.primary)),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: onAllBills,
              child: _Pill(label: l10n.homeAllBills),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: services.map((s) {
            return Expanded(
              child: GestureDetector(
                key: ValueKey('home-service-${s.$1.name}'),
                onTap: onServiceTap == null ? null : () => onServiceTap!(s.$1),
                behavior: HitTestBehavior.opaque,
                child: Column(
                  children: [
                    Image.asset(serviceArtwork3d(s.$1), width: 64, height: 64, fit: BoxFit.contain),
                    const SizedBox(height: 4),
                    Text(s.$2, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: DarnaColors.textPrimary, height: 1.37)),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label});
  final String label;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: DarnaColors.primary, borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: DarnaColors.ivory)),
    );
  }
}

class _AddObligationButton extends StatelessWidget {
  const _AddObligationButton({this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 54,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: const LinearGradient(colors: [DarnaColors.primary, Color(0xFF1A6459)]),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.add, size: 18, color: DarnaColors.ivory),
            const SizedBox(width: 8),
            Text(context.l10n.homeAddObligation, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: DarnaColors.ivory)),
          ],
        ),
      ),
    );
  }
}

class _QuickAccessSection extends StatelessWidget {
  const _QuickAccessSection({
    this.onFamilySpace,
    this.onTodoList,
    this.onSalary,
  });

  final VoidCallback? onFamilySpace;
  final VoidCallback? onTodoList;
  final VoidCallback? onSalary;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.l10n.homeQuickAccess, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: DarnaColors.primary)),
        const SizedBox(height: 8),
        Row(
          children: [
            _QuickAccess(icon: 'assets/icons/users.svg', label: context.l10n.homeFamilySpace, active: false, onTap: onFamilySpace),
            _QuickAccess(icon: 'assets/icons/check_white.svg', label: context.l10n.homeTodoList, active: false, onTap: onTodoList),
            _QuickAccess(icon: 'assets/icons/chart.svg', label: context.l10n.homeSalary, active: false, onTap: onSalary),
          ],
        ),
      ],
    );
  }
}

class _QuickAccess extends StatelessWidget {
  const _QuickAccess({required this.icon, required this.label, required this.active, this.onTap});
  final String icon;
  final String label;
  final bool active;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(color: const Color(0xFFEEF5EC), borderRadius: BorderRadius.circular(10)),
              alignment: Alignment.center,
              child: SvgPicture.asset(icon, width: 18, height: 18),
            ),
            const SizedBox(height: 4),
            Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: DarnaColors.textPrimary, height: 1.33)),
          ],
        ),
      ),
    );
  }
}

class _RemindersSection extends StatelessWidget {
  const _RemindersSection({
    required this.title,
    required this.subtitle,
    this.onOpenTask,
    this.onOpenPlanner,
  });

  final String title;
  final String subtitle;

  /// The reminder card itself (opens the to-do list).
  final VoidCallback? onOpenTask;

  /// The "Planner →" link (opens the calendar).
  final VoidCallback? onOpenPlanner;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(context.l10n.homeDontForget, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: DarnaColors.primary)),
            GestureDetector(
              onTap: onOpenPlanner,
              child: Text(context.l10n.homePlannerLink, style: const TextStyle(fontSize: 12, color: Color(0xFF2E6F63))),
            ),
          ],
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onOpenTask,
          child: Container(
            height: 54,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE8EDE5)),
            ),
            child: Row(
              children: [
                Container(width: 3, height: 30, margin: const EdgeInsetsDirectional.only(start: 0), decoration: BoxDecoration(color: DarnaColors.mutedGold, borderRadius: BorderRadius.circular(2))),
                const SizedBox(width: 16),
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(color: const Color(0xFFEEF5EC), borderRadius: BorderRadius.circular(12)),
                  alignment: Alignment.center,
                  child: SvgPicture.asset('assets/icons/bell.svg', width: 18, height: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: DarnaColors.primary)),
                      Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: Color(0xFF6B7567))),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 16),
                  child: MirrorInRtl(child: SvgPicture.asset('assets/icons/chevron_right.svg', width: 16, height: 16)),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}