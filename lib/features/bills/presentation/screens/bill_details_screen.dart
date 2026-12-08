import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:darna_app/core/utils/formatters.dart';
import 'package:darna_app/core/theme/darna_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:darna_app/features/bills/logic/bills_cubit.dart';
import 'package:darna_app/features/bills/logic/bills_state.dart';
import 'package:darna_app/features/family/logic/family_cubit.dart';
import 'package:darna_app/features/family/logic/family_state.dart';
import 'package:darna_app/features/bills/data/models/bill.dart';

/// Bill Details screen (`05 — Bills & Services / 09 Bill Details`).
class BillDetailsScreen extends StatefulWidget {
  const BillDetailsScreen({
    super.key,
    required this.billId,
    this.onBack,
    this.onEditBill,
    this.onMarkPaid,
    this.onAssign,
    this.onEditReminder,
    this.onReviewBillAlert,
  });

  final String billId;
  final VoidCallback? onBack;
  final VoidCallback? onEditBill;
  final VoidCallback? onMarkPaid;
  final VoidCallback? onAssign;
  final VoidCallback? onEditReminder;
  final VoidCallback? onReviewBillAlert;

  @override
  State<BillDetailsScreen> createState() => _BillDetailsScreenState();
}

/// A bill this far above its recent average gets a "Worth a look" alert.
const _alertThreshold = 1.15;

class _BillDetailsScreenState extends State<BillDetailsScreen> {
  bool _showAllHistory = false;

  @override
  Widget build(BuildContext context) {
    final billsState = context.watch<BillsCubit>().state;
    final familyState = context.watch<FamilyCubit>().state;
    final bill = billsState.billById(widget.billId);
    final status = billsState.statusOf(bill);
    final average = billsState.recentAverage(bill.id);
    final showAlert = average != null &&
        status != BillStatus.paid &&
        bill.amount >= average * _alertThreshold;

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
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
                child: _buildHeading(bill),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeroCard(bill, status, showAlert),
                      const SizedBox(height: 16),
                      _buildDetailsCard(bill),
                      const SizedBox(height: 16),
                      _buildHistorySection(billsState, familyState, bill, average),
                      if (_nextOccurrence(bill) != null) ...[
                        const SizedBox(height: 16),
                        _buildNextOccurrence(bill),
                      ],
                      if (showAlert) ...[
                        const SizedBox(height: 16),
                        _buildAnomalyAlert(bill, average),
                      ],
                      const SizedBox(height: 16),
                      _buildResponsibilitySection(familyState, bill),
                      const SizedBox(height: 16),
                      _buildInfoAlert(),
                      const SizedBox(height: 16),
                      _buildEditBillButton(),
                    ],
                  ),
                ),
              ),
              _buildActionFooter(status),
            ],
          ),
        ),
      ),
    );
  }

  /// The next due date for monthly / quarterly / yearly bills.
  DateTime? _nextOccurrence(Bill bill) {
    final months = switch (bill.recurrence.toLowerCase()) {
      'monthly' => 1,
      'quarterly' => 3,
      'yearly' => 12,
      _ => null,
    };
    if (months == null) return null;
    final d = bill.dueDate;
    return DateTime(d.year, d.month + months, d.day);
  }

  Widget _buildHeading(Bill bill) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 30,
          height: 36,
          child: GestureDetector(
            key: const ValueKey('bill-details-back'),
            onTap: widget.onBack,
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
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${serviceLabel(bill.service)} · ${formatMonthYear(bill.dueDate)}'
                    .toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF2E6F63),
                  height: 1.4,
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                bill.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF0F4D46),
                  height: 1.18,
                  letterSpacing: -0.9,
                ),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: widget.onEditBill,
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: DarnaColors.border),
            ),
            alignment: Alignment.center,
            child: SvgPicture.asset(
              'assets/icons/bill_details_pencil.svg',
              width: 18,
              height: 18,
            ),
          ),
        ),
      ],
    );
  }

  Widget _goldDot() {
    return const SizedBox(
      width: 3,
      height: 3,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Color(0xFFD4AF37),
          borderRadius: BorderRadius.all(Radius.circular(2)),
        ),
      ),
    );
  }

  Widget _buildHeroCard(Bill bill, BillStatus status, bool showAlert) {
    const metaStyle = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w500,
      color: Color(0xB3F7F3E8),
      height: 1.0,
    );
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          begin: Alignment(0.33, -0.94),
          end: Alignment(1.06, 1.34),
          colors: [Color(0xFF0F4D46), Color(0xFF23B3A3)],
          stops: [0.498, 1.0],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x300F4D46),
            blurRadius: 20,
            offset: Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 14),
                _buildStatusPill(status),
                const SizedBox(height: 14),
                const Text(
                  'Current bill',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: Color(0xCCF7F3E8),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  formatDzd(bill.amount),
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFF7F3E8),
                    height: 1.1,
                    letterSpacing: -0.8,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  runSpacing: 6,
                  children: [
                    _goldDot(),
                    const SizedBox(width: 6),
                    Text('Due ${formatLongDate(bill.dueDate)}', style: metaStyle),
                    const SizedBox(width: 6),
                    _goldDot(),
                    const SizedBox(width: 6),
                    Text('${bill.recurrence} · day ${bill.dueDate.day}',
                        style: metaStyle),
                  ],
                ),
                if (showAlert) ...[
                  const SizedBox(height: 14),
                  _buildReviewAlertButton(),
                ],
              ],
            ),
          ),
          Positioned(
            top: -9,
            right: -18,
            child: Opacity(
              opacity: 0.22,
              child: Image.asset(
                'assets/images/bill_details_motion_artwork.png',
                width: 52,
                height: 52,
                fit: BoxFit.cover,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewAlertButton() {
    return GestureDetector(
      onTap: widget.onReviewBillAlert,
      child: Container(
        height: 46,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0x40D4AF37)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x40000000),
              blurRadius: 4,
              offset: Offset(0, 4),
            ),
          ],
          gradient: const LinearGradient(
            begin: Alignment(0.09, 0.96),
            end: Alignment(0.91, 0.04),
            colors: [Color(0xFF1A6358), Color(0xFF2E6F63), Color(0xFF1A6358)],
            stops: [0.25, 0.5, 0.75],
          ),
        ),
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(
                'assets/icons/bill_details_arrow_right.svg',
                width: 16,
                height: 16,
              ),
              const SizedBox(width: 8),
              const Text(
                'Review bill alert',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFF7F3E8),
                  height: 1.0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusPill(BillStatus status) {
    final label = switch (status) {
      BillStatus.upcoming => 'Unpaid · upcoming',
      BillStatus.overdue => 'Unpaid · overdue',
      BillStatus.paid => 'Paid · recorded',
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0x1AFFFFFF),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x26FFFFFF)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            'assets/icons/bill_details_clock_3.svg',
            width: 11,
            height: 11,
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Color(0xFFF7F3E8),
              height: 1.0,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsCard(Bill bill) {
    final rows = <(String, String, Color)>[
      ('Provider', bill.provider.isEmpty ? '—' : bill.provider,
          const Color(0xFF0F4D46)),
      if (bill.reference.isNotEmpty)
        ('Reference', bill.reference, const Color(0xFF262E29)),
      ('Recurrence', '${bill.recurrence} · day ${bill.dueDate.day}',
          const Color(0xFF262E29)),
      if (bill.totalInstallments != null)
        (
          'Installments',
          '${bill.paidInstallments} of ${bill.totalInstallments} installments recorded',
          const Color(0xFF262E29),
        ),
      if (bill.notes.isNotEmpty) ('Notes', bill.notes, const Color(0xFF262E29)),
    ];
    return _card(
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++)
            _detailRow(rows[i].$1, rows[i].$2, rows[i].$3, i < rows.length - 1),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value, Color valueColor, bool divider) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: BoxDecoration(
        border: divider
            ? const Border(bottom: BorderSide(color: Color(0xFFF0EDE6)))
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: Color(0xFF626B64),
              height: 1.5,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: valueColor,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistorySection(BillsState billsState, FamilyState familyState, Bill bill, int? average) {
    final payments = billsState.paymentsFor(bill.id);
    final visible = _showAllHistory ? payments : payments.take(3).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Recent bill history',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF262E29),
                  height: 1.0,
                ),
              ),
            ),
            if (payments.length > 3)
              GestureDetector(
                onTap: () =>
                    setState(() => _showAllHistory = !_showAllHistory),
                child: Text(
                  _showAllHistory ? 'Show less' : 'View history',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F4D46),
                    height: 1.0,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        _card(
          child: Column(
            children: [
              if (payments.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'No payments recorded yet.',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        color: Color(0xFF626B64),
                        height: 1.5,
                      ),
                    ),
                  ),
                ),
              for (var i = 0; i < visible.length; i++)
                _historyRow(
                  '${formatShortDate(visible[i].paidOn)} · Paid · '
                  '${familyState.memberById(visible[i].paidById).firstName}',
                  formatDzd(visible[i].amount),
                  i < visible.length - 1 || average != null,
                ),
              if (average != null)
                Container(
                  color: const Color(0xFFF7F3E8),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          '3-month average',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                            color: Color(0xFF626B64),
                            height: 1.5,
                          ),
                        ),
                      ),
                      Text(
                        formatDzd(average),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0F4D46),
                          height: 1.0,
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

  Widget _historyRow(String label, String amount, bool divider) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: divider
            ? const Border(bottom: BorderSide(color: Color(0xFFF0EDE6)))
            : null,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: Color(0xFF626B64),
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            amount,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF262E29),
              height: 1.0,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNextOccurrence(Bill bill) {
    final next = _nextOccurrence(bill)!;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFDCE7D8),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Next occurrence · ${formatMonthDay(next)}',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF0F4D46),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isVariableService(bill.service)
                ? "Expected around ${formatDzd(bill.amount)}. Enter the actual amount when the bill arrives."
                : 'Same amount: ${formatDzd(bill.amount)}.',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: Color(0xFF262E29),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnomalyAlert(Bill bill, int average) {
    final difference = bill.amount - average;
    final percent = (difference / average * 100).round();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFFDF6EE),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEDD9C0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SvgPicture.asset(
                'assets/icons/bill_details_circle_alert.svg',
                width: 12,
                height: 12,
              ),
              const SizedBox(width: 6),
              const Text(
                'Worth a look',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF805421),
                  height: 1.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${formatDzd(difference)} higher than your usual bill',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Color(0xFF262E29),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '+$percent% compared with your ${formatDzd(average)} average. A change in usage or rates may explain it.',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: Color(0xFF626B64),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResponsibilitySection(FamilyState familyState, Bill bill) {
    final responsible = familyState.memberById(bill.responsibleId);
    final reminder = bill.dueDate.subtract(const Duration(days: 2));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                "Who's taking care of it?",
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF262E29),
                  height: 1.0,
                ),
              ),
            ),
            GestureDetector(
              onTap: widget.onAssign,
              child: const Text(
                'Assign',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0F4D46),
                  height: 1.0,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: widget.onAssign,
          child: _card(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                ClipOval(
                  child: Image.asset(
                    responsible.avatarAsset,
                    width: 38,
                    height: 38,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        responsible.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF262E29),
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        'Responsible · due ${formatMonthDay(bill.dueDate)}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: Color(0xFF626B64),
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                SvgPicture.asset(
                  'assets/icons/bill_details_chevron_right.svg',
                  width: 16,
                  height: 16,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: widget.onEditReminder,
          child: _card(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                  child: SvgPicture.asset(
                    'assets/icons/bill_details_bell.svg',
                    width: 16,
                    height: 16,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Reminder is on',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF262E29),
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        '${formatMonthDay(reminder)} · 9:00 AM · Edit reminder',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: Color(0xFF626B64),
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                SvgPicture.asset(
                  'assets/icons/bill_details_chevron_right_small.svg',
                  width: 14,
                  height: 14,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoAlert() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF0F4),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgPicture.asset(
            'assets/icons/bill_details_info.svg',
            width: 20,
            height: 20,
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Recording is not paying',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF345A71),
                    height: 1.5,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Recording a payment does not pay the provider. Pay externally first, then add your payment record here.',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFF262E29),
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

  Widget _buildEditBillButton() {
    return GestureDetector(
      onTap: widget.onEditBill,
      child: Container(
        height: 50,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: DarnaColors.border),
        ),
        alignment: Alignment.center,
        child: const Text(
          'Edit Bill',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Color(0xFF0F4D46),
            height: 1.0,
          ),
        ),
      ),
    );
  }

  Widget _buildActionFooter(BillStatus status) {
    final isPaid = status == BillStatus.paid;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE0E3DA))),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: isPaid ? null : widget.onMarkPaid,
            child: Container(
              height: 50,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0x33D4AF37)),
                color: isPaid ? const Color(0xFFDCE7D8) : null,
                boxShadow: isPaid
                    ? null
                    : const [
                        BoxShadow(
                          color: Color(0x400F4D46),
                          blurRadius: 14,
                          offset: Offset(0, 4),
                        ),
                      ],
                gradient: isPaid
                    ? null
                    : const LinearGradient(
                        begin: Alignment(0.09, 0.96),
                        end: Alignment(0.91, 0.04),
                        colors: [
                          Color(0xFF0F4D46),
                          Color(0xFF1A6358),
                          Color(0xFF0F4D46),
                        ],
                        stops: [0.25, 0.475, 0.75],
                      ),
              ),
              alignment: Alignment.center,
              child: Text(
                isPaid ? 'Payment recorded' : 'Mark as Paid',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: isPaid
                      ? const Color(0xFF0F4D46)
                      : const Color(0xFFF7F3E8),
                  height: 1.0,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: 112,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFF262E29),
              borderRadius: BorderRadius.circular(100),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card({
    required Widget child,
    EdgeInsetsGeometry? padding,
  }) {
    return Container(
      width: double.infinity,
      padding: padding,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: DarnaColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x05262E29),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}
