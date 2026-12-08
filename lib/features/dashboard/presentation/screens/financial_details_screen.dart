import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:darna_app/core/utils/formatters.dart';
import 'package:darna_app/core/utils/l10n.dart';
import 'package:darna_app/core/theme/darna_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:darna_app/features/bills/logic/bills_cubit.dart';
import 'package:darna_app/features/bills/logic/bills_state.dart';
import 'package:darna_app/features/bills/data/models/bill.dart';
import 'package:darna_app/core/widgets/widgets.dart';

/// Financial details screen (`04 — Home & Dashboard / Financial details`).
class FinancialDetailsScreen extends StatelessWidget {
  const FinancialDetailsScreen({
    super.key,
    this.onBack,
    this.onViewAllBills,
    this.onSalaryDistribution,
  });

  final VoidCallback? onBack;
  final VoidCallback? onViewAllBills;
  final VoidCallback? onSalaryDistribution;

  @override
  Widget build(BuildContext context) {
    final billsState = context.watch<BillsCubit>().state;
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
              _buildHeading(context, billsState.today),
              Padding(
                padding: EdgeInsets.fromLTRB(24, 12, 24, 12),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    context.l10n.finIntro,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: DarnaColors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 4, 24, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _ObligationsSection(
                        billsState: billsState,
                        onViewAllBills: onViewAllBills,
                      ),
                      const SizedBox(height: 28),
                      _SpendingSection(billsState: billsState),
                      const SizedBox(height: 28),
                      const _PlanSection(),
                    ],
                  ),
                ),
              ),
              _buildPinnedAction(context),
              Container(
                height: 34,
                alignment: Alignment.center,
                child: Container(
                  width: 112,
                  height: 4,
                  decoration: BoxDecoration(
                    color: DarnaColors.textPrimary,
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeading(BuildContext context, DateTime today) {
    return Padding(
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
                  context.l10n.billsEyebrow(formatMonthYear(today).toUpperCase()),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2E6F63),
                    height: 1.5,
                    letterSpacing: 0.5,
                  ),
                ),
                Text(
                  context.l10n.finTitle,
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    color: DarnaColors.primary,
                    height: 1.18,
                    letterSpacing: -1,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPinnedAction(BuildContext context) {
    return Container(
      color: DarnaColors.ivory,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      child: SizedBox(
        height: 48,
        width: double.infinity,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF2E6F63), DarnaColors.primary],
            ),
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(
                color: Color.fromRGBO(15, 77, 70, 0.25),
                blurRadius: 6,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: onSalaryDistribution,
              child: Center(
                child: Text(
                  context.l10n.finSalary,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: DarnaColors.ivory,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.trailing});

  final String title;
  final String trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: DarnaColors.primary,
            ),
          ),
        ),
        Text(
          trailing,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: Color(0xFF2E6F63),
          ),
        ),
      ],
    );
  }
}

class _GoldRule extends StatelessWidget {
  const _GoldRule();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1,
      width: double.infinity,
      color: DarnaColors.mutedGold.withValues(alpha: 0.5),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.valueColor = DarnaColors.textPrimary,
    this.valueWeight = FontWeight.w600,
    this.valueSize = 14,
    this.height = 46,
    this.showDivider = true,
  });

  final String label;
  final String value;
  final Color valueColor;
  final FontWeight valueWeight;
  final double valueSize;
  final double height;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minHeight: height),
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: showDivider
            ? const Border(bottom: BorderSide(color: DarnaColors.border))
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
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
          Text(
            value,
            style: TextStyle(
              fontSize: valueSize,
              fontWeight: valueWeight,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}

/// Salary planning is outside the MVP; this block shows the design's example
/// plan and is labelled as a preview.
class _PlanSection extends StatelessWidget {
  const _PlanSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeading(
          title: context.l10n.finPlan,
          trailing: context.l10n.finPreview,
        ),
        const SizedBox(height: 16),
        const _GoldRule(),
        _DetailRow(label: context.l10n.finIncome, value: formatDzd(6500),
            valueColor: DarnaColors.primary, valueWeight: FontWeight.w700,
            valueSize: 17),
        _DetailRow(label: context.l10n.finAllocated, value: formatDzd(3500)),
        _DetailRow(
          label: context.l10n.finUnallocated,
          value: formatDzd(3000),
          showDivider: false,
        ),
        const SizedBox(height: 16),
        Container(
          height: 6,
          width: double.infinity,
          decoration: BoxDecoration(
            color: DarnaColors.sageTint,
            borderRadius: BorderRadius.circular(100),
          ),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: FractionallySizedBox(
              widthFactor: 3500 / 6500,
              child: Container(
                height: 6,
                decoration: BoxDecoration(
                  color: DarnaColors.primary,
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          context.l10n.finAllocatedOf(formatDzd(3500), formatDzd(6500)),
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: DarnaColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _ObligationsSection extends StatelessWidget {
  const _ObligationsSection({required this.billsState, this.onViewAllBills});

  final BillsState billsState;
  final VoidCallback? onViewAllBills;

  @override
  Widget build(BuildContext context) {
    final summary = billsState.monthSummary;
    final month = formatMonth(billsState.today);
    final l10n = context.l10n;
    int sum(Iterable<Bill> bills) =>
        bills.fold<int>(0, (total, b) => total + b.amount);

    final utilities = billsState.bills.where((b) => isVariableService(b.service));
    final rent =
        billsState.bills.where((b) => b.service == DarnaServiceType.rent);
    final housing = billsState.bills
        .where((b) => b.service == DarnaServiceType.housingInstallments);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeading(
          title: l10n.finObligations(month),
          trailing: l10n.commonBillCount(summary.billCount),
        ),
        const SizedBox(height: 16),
        const _GoldRule(),
        if (utilities.isNotEmpty)
          _DetailRow(
            label: l10n.finUtilities(l10n.commonBillCount(utilities.length)),
            value: formatDzd(sum(utilities)),
          ),
        if (rent.isNotEmpty)
          _DetailRow(
            label: l10n.finRent(l10n.commonBillCount(rent.length)),
            value: formatDzd(sum(rent)),
          ),
        if (housing.isNotEmpty)
          _DetailRow(
            label: l10n.finHousing(housing.length),
            value: formatDzd(sum(housing)),
          ),
        _DetailRow(
          label: l10n.finTotal(l10n.commonBillCount(summary.billCount)),
          value: formatDzd(summary.totalDue),
          valueColor: DarnaColors.primary,
          valueWeight: FontWeight.w700,
          valueSize: 18,
          height: 52,
        ),
        _DetailRow(
          label: l10n.finPaidOf(summary.paidCount, summary.billCount),
          value: formatDzd(summary.totalPaid),
          valueColor: const Color(0xFF2E6F63),
        ),
        _DetailRow(
          label: l10n.finUnpaidOf(summary.unpaidCount, summary.billCount),
          value: formatDzd(summary.remaining),
          valueColor: const Color(0xFFC18C66),
          showDivider: false,
        ),
        const SizedBox(height: 16),
        GestureDetector(
          onTap: onViewAllBills,
          child: Container(
            height: 46,
            decoration: BoxDecoration(
              color: DarnaColors.ivory,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: DarnaColors.primary),
            ),
            alignment: Alignment.center,
            child: Text(
              context.l10n.finViewAll,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: DarnaColors.primary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SpendingSection extends StatelessWidget {
  const _SpendingSection({required this.billsState});

  final BillsState billsState;

  @override
  Widget build(BuildContext context) {
    final today = billsState.today;
    final payments = billsState.paymentsIn(today.year, today.month);
    final total = payments.fold<int>(0, (sum, p) => sum + p.amount);
    final l10n = context.l10n;
    final through = l10n.finThrough(formatShortDate(today));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeading(title: l10n.finSpending, trailing: through),
        const SizedBox(height: 16),
        const _GoldRule(),
        if (payments.isEmpty)
          _DetailRow(
            label: l10n.finNoPayments,
            value: '—',
          ),
        for (final p in payments)
          _DetailRow(
            label: l10n.finPaidOn(
                billsState.billById(p.billId).title, formatShortDate(p.paidOn)),
            value: formatDzd(p.amount),
          ),
        _DetailRow(
          label: l10n.finTotalThrough(formatShortDate(today)),
          value: formatDzd(total),
          valueColor: DarnaColors.primary,
          valueWeight: FontWeight.w700,
          valueSize: 18,
          height: 52,
          showDivider: false,
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: DarnaColors.infoBackground,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SvgPicture.asset(
                'assets/icons/info.svg',
                width: 20,
                height: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.finPlannedNotSpent,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF345A71),
                        height: 1.5,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      l10n.finPlannedBody,
                      style: TextStyle(
                        fontSize: 12,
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
        ),
      ],
    );
  }
}
