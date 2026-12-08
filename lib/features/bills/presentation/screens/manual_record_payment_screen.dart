import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:darna_app/core/widgets/widgets.dart';
import 'package:darna_app/core/utils/formatters.dart';
import 'package:darna_app/core/theme/darna_colors.dart';
import 'package:darna_app/core/utils/l10n.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:darna_app/features/bills/logic/bills_cubit.dart';
import 'package:darna_app/features/bills/logic/bills_state.dart';
import 'package:darna_app/features/family/logic/family_cubit.dart';
import 'package:darna_app/features/family/logic/family_state.dart';
import 'package:darna_app/features/bills/data/models/bill.dart';

/// Manual Record Payment confirmation (`05 — Bills & Services / Manual Record Payment confirmation`).
class ManualRecordPaymentScreen extends StatefulWidget {
  const ManualRecordPaymentScreen({
    super.key,
    required this.billId,
    this.onBack,
    this.onConfirmPayment,
  });

  final String billId;
  final VoidCallback? onBack;

  /// Called after the payment is saved to the store.
  final VoidCallback? onConfirmPayment;

  @override
  State<ManualRecordPaymentScreen> createState() =>
      _ManualRecordPaymentScreenState();
}

class _ManualRecordPaymentScreenState extends State<ManualRecordPaymentScreen> {
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  DateTime? _paidOn;
  String? _payerId;
  String? _amountError;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final billsState = context.read<BillsCubit>().state;
    final familyState = context.read<FamilyCubit>().state;
    if (_paidOn == null) {
      _paidOn = billsState.today;
      _payerId = familyState.members.first.id;
      _amountController.text = '${billsState.billById(widget.billId).amount}';
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(DateTime today) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _paidOn!,
      firstDate: DateTime(today.year - 1),
      lastDate: today,
    );
    if (picked != null) setState(() => _paidOn = picked);
  }

  Future<void> _confirm() async {
    final amount = parseAmount(_amountController.text);
    setState(() => _amountError =
        amount == null ? context.l10n.validationAmount : null);
    if (amount == null) return;
    await context.read<BillsCubit>().recordPayment(
      billId: widget.billId,
      amount: amount,
      paidOn: _paidOn!,
      paidById: _payerId!,
      note: _noteController.text,
    );
    if (!mounted) return;
    widget.onConfirmPayment?.call();
  }

  @override
  Widget build(BuildContext context) {
    final billsState = context.watch<BillsCubit>().state;
    final familyState = context.watch<FamilyCubit>().state;
    final bill = billsState.billById(widget.billId);
    return Scaffold(
      backgroundColor: DarnaColors.background,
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
              _buildHeading(bill),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _alreadyPaidAlert(bill),
                      const SizedBox(height: 16),
                      _amountCard(bill),
                      const SizedBox(height: 16),
                      _paymentDateField(billsState),
                      const SizedBox(height: 16),
                      _recordedByField(familyState),
                      const SizedBox(height: 16),
                      _externalNoteField(),
                      const SizedBox(height: 16),
                      _confirmationPreview(billsState, bill),
                      const SizedBox(height: 16),
                      Text(
                        context.l10n.payFootnote,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: DarnaColors.textSecondary,
                          height: 1.5,
                        ),
                      ),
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

  Widget _buildHeading(Bill bill) {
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
                  '${context.l10n.service(bill.service)} · ${formatMonthYear(bill.dueDate)}'
                      .toUpperCase(),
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
                  context.l10n.payTitle,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: DarnaColors.primary,
                    height: 1.15,
                    letterSpacing: -0.8,
                  ),
                ),
              ],
            ),
          ),
          Container(
            margin: const EdgeInsetsDirectional.only(start: 12),
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: const Color(0xFFDCE7D8),
            ),
            child: Center(
              child: Image.asset(
                serviceArtwork3d(bill.service),
                width: 44,
                height: 44,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _alreadyPaidAlert(Bill bill) {
    final provider = bill.provider.isEmpty ? context.l10n.payTheProvider : bill.provider;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F0F5),
        borderRadius: const BorderRadius.all(Radius.circular(10)),
        border: Border.all(color: const Color(0xFFC5D8E6)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, size: 20, color: Color(0xFF2E6F63)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.payAlreadyPaid,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF2E6F63),
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.l10n.payTrackingOnly(provider),
                  style: const TextStyle(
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
    );
  }

  Widget _amountCard(Bill bill) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.all(Radius.circular(14)),
        border: Border.all(color: DarnaColors.border),
        boxShadow: DarnaColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 3,
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFD4AF37), Color(0xFFC4962A)],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            context.l10n.payAmountPaid,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: DarnaColors.textSecondary,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 4),
          TextField(
            key: const ValueKey('payment-amount'),
            controller: _amountController,
            keyboardType: TextInputType.number,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: DarnaColors.primary,
              height: 1.2,
            ),
            decoration: const InputDecoration(
              isDense: true,
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 4),
            ),
          ),
          if (_amountError != null)
            Text(
              _amountError!,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: DarnaColors.errorForeground,
                height: 1.4,
              ),
            ),
          if (bill.reference.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Divider(color: DarnaColors.border, height: 1),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    context.l10n.payProviderReference,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: DarnaColors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                ),
                Text(
                  bill.reference,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: DarnaColors.textPrimary,
                    height: 1.0,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _fieldLabel(String label) {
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

  BoxDecoration get _fieldBox => BoxDecoration(
        border: Border.all(color: DarnaColors.border),
        borderRadius: BorderRadius.circular(10),
      );

  static const _valueStyle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: DarnaColors.textPrimary,
    height: 1.5,
  );

  Widget _paymentDateField(BillsState billsState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel(context.l10n.payDate),
        const SizedBox(height: 7),
        GestureDetector(
          key: const ValueKey('payment-date'),
          onTap: () => _pickDate(billsState.today),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            decoration: _fieldBox,
            child: Row(
              children: [
                Expanded(
                  child: Text(formatLongDate(_paidOn!), style: _valueStyle),
                ),
                const Icon(Icons.calendar_today,
                    size: 18, color: DarnaColors.textSecondary),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _recordedByField(FamilyState familyState) {
    final payer = familyState.memberById(_payerId!);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel(context.l10n.payRecordedBy),
        const SizedBox(height: 7),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: _fieldBox,
          child: Row(
            children: [
              ClipOval(
                child: Image.asset(
                  payer.avatarAsset,
                  width: 32,
                  height: 32,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    key: const ValueKey('payment-payer'),
                    value: _payerId,
                    isExpanded: true,
                    style: _valueStyle,
                    items: [
                      for (final m in familyState.members.where((m) => !m.isPending))
                        DropdownMenuItem(
                          value: m.id,
                          child: Text(m.name, overflow: TextOverflow.ellipsis),
                        ),
                    ],
                    onChanged: (id) => setState(() => _payerId = id),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _externalNoteField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel(context.l10n.payNote),
        const SizedBox(height: 7),
        Container(
          decoration: _fieldBox,
          child: TextField(
            key: const ValueKey('payment-note'),
            controller: _noteController,
            style: _valueStyle,
            decoration: InputDecoration(
              isDense: true,
              border: InputBorder.none,
              hintText: context.l10n.payNoteHint,
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            ),
          ),
        ),
      ],
    );
  }

  /// What the month will look like once this bill counts as paid.
  Widget _confirmationPreview(BillsState billsState, Bill bill) {
    final summary = billsState.monthSummary;
    final paidCount = summary.paidCount + 1;
    final unpaidCount = summary.billCount - paidCount;
    final month = formatMonth(bill.dueDate);
    const labelStyle = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w400,
      color: DarnaColors.textSecondary,
      height: 1.5,
    );
    const valueStyle = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: DarnaColors.textPrimary,
      height: 1.0,
    );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: const BoxDecoration(
        color: Color(0xFFDCE7D8),
        borderRadius: BorderRadius.all(Radius.circular(14)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.payAfterConfirm,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: DarnaColors.primary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: const BoxDecoration(
              color: Color(0xFFEAF2EA),
              borderRadius: BorderRadius.all(Radius.circular(6)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check, size: 12, color: Color(0xFF245D40)),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    context.l10n.payBillPaidRecorded(bill.title),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF245D40),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.payMonthPaid(month, paidCount, summary.billCount),
                  style: labelStyle,
                ),
              ),
              Text(formatDzd(summary.totalPaid + bill.amount),
                  style: valueStyle),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.payMonthUnpaid(month, unpaidCount, summary.billCount),
                  style: labelStyle,
                ),
              ),
              Text(formatDzd(summary.remaining - bill.amount),
                  style: valueStyle),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: Color(0xFF0F4D46), height: 1),
          const SizedBox(height: 12),
          Text(
            context.l10n.payReminderStops,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: Color(0xFF3A5C4A),
              height: 1.5,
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
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 8),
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
              ),
              alignment: Alignment.center,
              child: Text(
                context.l10n.payConfirm,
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
