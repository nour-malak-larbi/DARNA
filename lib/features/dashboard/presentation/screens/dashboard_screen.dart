import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:darna_app/core/utils/formatters.dart';
import 'package:darna_app/core/utils/l10n.dart';
import 'package:darna_app/core/theme/darna_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:darna_app/features/bills/logic/bills_cubit.dart';
import 'package:darna_app/features/bills/logic/bills_state.dart';
import 'package:darna_app/features/bills/data/models/bill.dart';
import 'package:darna_app/features/bills/data/models/month_summary.dart';
import 'package:darna_app/core/widgets/widgets.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    this.onTabSelected,
    this.onViewFinancialDetails,
    this.onAllBills,
    this.onBillTap,
  });

  final ValueChanged<DarnaNavTab>? onTabSelected;
  final VoidCallback? onViewFinancialDetails;
  final VoidCallback? onAllBills;

  /// Called with a bill id when a due-date row is tapped.
  final ValueChanged<String>? onBillTap;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  DarnaNavTab _tab = DarnaNavTab.dashboard;

  @override
  Widget build(BuildContext context) {
    final billsState = context.watch<BillsCubit>().state;
    final installment = billsState.installmentBill;
    return Scaffold(
      backgroundColor: Colors.transparent,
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
              _PageHeading(today: billsState.today, onAllBills: widget.onAllBills),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _HeroCard(summary: billsState.monthSummary),
                      const SizedBox(height: 14),
                      _MonthlyPaymentsSection(billsState: billsState),
                      if (installment != null) ...[
                        const SizedBox(height: 14),
                        _HousingProgressSection(
                          bill: installment,
                          isPaid: billsState.statusOf(installment) == BillStatus.paid,
                        ),
                      ],
                      const SizedBox(height: 14),
                      _DueDatesSection(
                        billsState: billsState,
                        onAllBills: widget.onAllBills,
                        onBillTap: widget.onBillTap,
                      ),
                      const SizedBox(height: 14),
                    ],
                  ),
                ),
              ),
              _CtaButton(onTap: widget.onViewFinancialDetails),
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
}

/// A rounded progress bar filled to [fraction] (0–1).
class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.fraction});

  final double fraction;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 6,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF2E6F63),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: FractionallySizedBox(
          widthFactor: fraction.clamp(0.0, 1.0),
          child: Container(
            height: 6,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [DarnaColors.mutedGold, Color(0xFFF0D060)],
              ),
              borderRadius: BorderRadius.circular(100),
            ),
          ),
        ),
      ),
    );
  }
}

class _PageHeading extends StatelessWidget {
  const _PageHeading({required this.today, this.onAllBills});

  final DateTime today;
  final VoidCallback? onAllBills;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.billsEyebrow(formatMonthYear(today).toUpperCase()),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF626B64),
                    height: 1.5,
                  ),
                ),
                Text(
                  context.l10n.dashTitle,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: DarnaColors.textPrimary,
                    height: 1.18,
                    letterSpacing: -0.9,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: onAllBills,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: DarnaColors.border),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x40000000),
                    blurRadius: 4,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: SvgPicture.asset(
                'assets/icons/sliders_horizontal.svg',
                width: 20,
                height: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.summary});

  final MonthSummary summary;

  @override
  Widget build(BuildContext context) {
    final fraction =
        summary.totalDue == 0 ? 0.0 : summary.totalPaid / summary.totalDue;
    const caption = TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w500,
      color: Color(0xFFA8C5BC),
    );
    const figure = TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w700,
      color: DarnaColors.ivory,
      height: 1.2,
    );
    final l10n = context.l10n;

    return Padding(
      key: const ValueKey('dashboard-hero'),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: const Color(0xFF0F4D46),
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: Color.fromRGBO(15, 46, 38, 0.28),
              blurRadius: 24,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(height: 3, color: DarnaColors.mutedGold),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      formatDzd(summary.remaining),
                      style: const TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.w700,
                        color: DarnaColors.ivory,
                        height: 1.1,
                        letterSpacing: -1.5,
                      ),
                    ),
                  ),
                  Text(
                    l10n.dashRemaining,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: Color(0xFFA8C5BC),
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 1,
                    color: DarnaColors.mutedGold.withValues(alpha: 0.3),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l10n.dashPaidBills(l10n.commonBillCount(summary.paidCount)),
                                style: caption),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(formatDzd(summary.totalPaid),
                                  style: figure),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 44,
                        color: DarnaColors.mutedGold.withValues(alpha: 0.25),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsetsDirectional.only(start: 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l10n.dashUnpaidBills(l10n.commonBillCount(summary.unpaidCount)),
                                  style: caption),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(formatDzd(summary.remaining),
                                    style: figure),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _ProgressBar(fraction: fraction),
                  const SizedBox(height: 8),
                  Text(
                    l10n.dashPercentPaid((fraction * 100).round(), formatDzd(summary.totalDue)),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: Color(0xFFA8C5BC),
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MonthlyPaymentsSection extends StatelessWidget {
  const _MonthlyPaymentsSection({required this.billsState});

  final BillsState billsState;

  @override
  Widget build(BuildContext context) {
    final today = billsState.today;
    // The current month and the two before it.
    final months = [
      for (var i = 2; i >= 0; i--) DateTime(today.year, today.month - i),
    ];
    final totals = [
      for (final m in months)
        billsState
            .paymentsIn(m.year, m.month)
            .fold<int>(0, (sum, p) => sum + p.amount),
    ];
    final thisMonth = billsState.paymentsIn(today.year, today.month);
    final maxTotal = totals.fold<int>(0, (a, b) => a > b ? a : b);
    final remaining = billsState.monthSummary.remaining;
    const rowLabel = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w400,
      color: Color(0xFF626B64),
      height: 1.5,
    );
    const rowValue = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w700,
      color: DarnaColors.textPrimary,
    );

    return Padding(
      key: const ValueKey('dashboard-monthly'),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.dashMonthlyPayments,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: DarnaColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: DarnaColors.border),
              boxShadow: const [
                BoxShadow(
                  color: Color.fromRGBO(38, 46, 41, 0.05),
                  blurRadius: 16,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.l10n.dashRecordedSoFar, style: rowLabel),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    formatDzd(totals.last),
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w700,
                      color: DarnaColors.textPrimary,
                      height: 1.1,
                      letterSpacing: -1,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Container(height: 1, color: DarnaColors.border),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          context.l10n.dashPaymentsRecorded(thisMonth.length),
                          style: rowLabel,
                        ),
                      ),
                      Text(formatDzd(totals.last), style: rowValue),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(context.l10n.dashStillToRecord, style: rowLabel),
                      ),
                      Text(formatDzd(remaining), style: rowValue),
                    ],
                  ),
                ),
                Container(height: 1, color: DarnaColors.border),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (var i = 0; i < months.length; i++)
                      _MonthBar(
                        topLabel: formatDzd(totals[i]),
                        barHeight: maxTotal == 0
                            ? 2
                            : 4 + 40 * totals[i] / maxTotal,
                        barColor: i == months.length - 1
                            ? const Color(0xFF0F4D46)
                            : const Color(0xFFDCE7D8),
                        bottomLabel:
                            '${formatShortMonth(months[i])}'
                            '${i == months.length - 1 ? '¹' : ''}',
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  context.l10n.dashInProgress(
                      formatMonth(today), formatMonthDay(today)),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFF9CA3A0),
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

class _MonthBar extends StatelessWidget {
  const _MonthBar({
    required this.topLabel,
    required this.barHeight,
    required this.barColor,
    required this.bottomLabel,
  });

  final String topLabel;
  final double barHeight;
  final Color barColor;
  final String bottomLabel;

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      fontSize: 10,
      fontWeight: FontWeight.w400,
      color: Color(0xFF626B64),
    );
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(topLabel, style: style),
            ),
            const SizedBox(height: 5),
            Container(
              height: barHeight,
              width: double.infinity,
              decoration: BoxDecoration(
                color: barColor,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 5),
            Text(bottomLabel, style: style),
          ],
        ),
      ),
    );
  }
}

class _HousingProgressSection extends StatelessWidget {
  const _HousingProgressSection({required this.bill, required this.isPaid});

  final Bill bill;
  final bool isPaid;

  @override
  Widget build(BuildContext context) {
    final total = bill.totalInstallments!;
    final paid = bill.paidInstallments;
    final planTotal = total * bill.amount;
    final paidAmount = paid * bill.amount;
    const caption = TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w400,
      color: Color(0xFFA8C5BC),
    );
    final l10n = context.l10n;
    final note = l10n.dashInstallmentNote(paid, total, total - paid) +
        (isPaid ? '' : l10n.dashNextDate(formatLongDate(bill.dueDate)));

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: const Color(0xFF0F4D46),
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(
              color: Color.fromRGBO(15, 46, 38, 0.22),
              blurRadius: 20,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: const Color(0xFF2E6F63),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        alignment: Alignment.center,
                        child: SvgPicture.asset(
                          'assets/icons/house_gold.svg',
                          width: 18,
                          height: 18,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.dashHomeStep,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: DarnaColors.ivory,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(l10n.dashPaidToward(formatDzd(planTotal)),
                            style: caption),
                      ),
                      Text(
                        formatDzd(paidAmount),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: DarnaColors.ivory,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _ProgressBar(fraction: total == 0 ? 0 : paid / total),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(child: Text(l10n.dashRemainingShort, style: caption)),
                      Text(
                        formatDzd(planTotal - paidAmount),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: DarnaColors.ivory,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    note,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w400,
                      color: Color(0xFF7FAAA0),
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              height: 4,
              color: DarnaColors.mutedGold.withValues(alpha: 0.7),
            ),
          ],
        ),
      ),
    );
  }
}

String _dueIcon(DarnaServiceType s) => switch (s) {
      DarnaServiceType.electricity => 'assets/icons/icon_electricity.svg',
      DarnaServiceType.water => 'assets/icons/icon_water.svg',
      DarnaServiceType.gas => 'assets/icons/icon_gas.svg',
      DarnaServiceType.rent => 'assets/icons/key_round.svg',
      DarnaServiceType.housingInstallments =>
        'assets/icons/icon_housing_installments.svg',
    };

class _DueDatesSection extends StatelessWidget {
  const _DueDatesSection({
    required this.billsState,
    this.onAllBills,
    this.onBillTap,
  });

  final BillsState billsState;
  final VoidCallback? onAllBills;
  final ValueChanged<String>? onBillTap;

  @override
  Widget build(BuildContext context) {
    final due = billsState.bills
        .where((b) => billsState.statusOf(b) != BillStatus.paid)
        .take(4)
        .toList();
    return Padding(
      key: const ValueKey('dashboard-due'),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.dashNextDue,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: DarnaColors.textPrimary,
                  ),
                ),
              ),
              GestureDetector(
                onTap: onAllBills,
                child: Text(
                  context.l10n.homeAllBills,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFF0F4D46),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: DarnaColors.border),
              boxShadow: const [
                BoxShadow(
                  color: Color.fromRGBO(38, 46, 41, 0.05),
                  blurRadius: 16,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: due.isEmpty
                ? Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Text(
                      context.l10n.dashAllPaid,
                      style: TextStyle(
                        fontSize: 13,
                        color: DarnaColors.textSecondary,
                      ),
                    ),
                  )
                : Column(
                    children: [
                      for (var i = 0; i < due.length; i++)
                        _DueRow(
                          icon: _dueIcon(due[i].service),
                          title: due[i].title,
                          date: formatShortDate(due[i].dueDate),
                          amount: formatDzd(due[i].amount),
                          overdue:
                              billsState.statusOf(due[i]) == BillStatus.overdue,
                          showDivider: i < due.length - 1,
                          onTap: onBillTap == null
                              ? null
                              : () => onBillTap!(due[i].id),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _DueRow extends StatelessWidget {
  const _DueRow({
    required this.icon,
    required this.title,
    required this.date,
    required this.amount,
    required this.overdue,
    required this.showDivider,
    this.onTap,
  });

  final String icon;
  final String title;
  final String date;
  final String amount;
  final bool overdue;
  final bool showDivider;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          border: showDivider
              ? const Border(bottom: BorderSide(color: Color(0xFFF0EDE6)))
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: const Color(0xFFDCE7D8),
                borderRadius: BorderRadius.circular(8),
              ),
              alignment: Alignment.center,
              child: SvgPicture.asset(icon, width: 22, height: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: DarnaColors.textPrimary,
                    ),
                  ),
                  Text(
                    date,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w400,
                      color: Color(0xFF626B64),
                    ),
                  ),
                ],
              ),
            ),
            Text(
              amount,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: DarnaColors.textPrimary,
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: overdue
                    ? DarnaColors.errorBackground
                    : const Color(0xFFDCE7D8),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                overdue
                    ? context.l10n.statusOverdue
                    : context.l10n.statusUpcoming,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: overdue
                      ? DarnaColors.errorForeground
                      : const Color(0xFF254C3B),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CtaButton extends StatelessWidget {
  const _CtaButton({this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 50,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: DarnaColors.border),
            boxShadow: const [
              BoxShadow(
                color: Color(0x40000000),
                blurRadius: 4,
                offset: Offset(0, 4),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            context.l10n.dashViewDetails,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Color(0xFF0F4D46),
            ),
          ),
        ),
      ),
    );
  }
}
