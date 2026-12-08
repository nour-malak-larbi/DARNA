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

/// Edit Bill screen (`05 — Bills & Services / Edit Bill`).
class EditBillScreen extends StatefulWidget {
  const EditBillScreen({
    super.key,
    required this.billId,
    this.onBack,
    this.onSaveChanges,
  });

  final String billId;
  final VoidCallback? onBack;

  /// Called after the changes are saved to the store.
  final VoidCallback? onSaveChanges;

  @override
  State<EditBillScreen> createState() => _EditBillScreenState();
}

class _EditBillScreenState extends State<EditBillScreen> {
  final _billNameController = TextEditingController();
  final _providerController = TextEditingController();
  final _referenceController = TextEditingController();
  final _amountController = TextEditingController();
  final _recurrenceController = TextEditingController();
  final _notesController = TextEditingController();

  Bill? _original;
  DateTime? _dueDate;
  String? _responsibleId;
  String? _nameError;
  String? _amountError;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_original != null) return;
    final bill = context.read<BillsCubit>().state.billById(widget.billId);
    _original = bill;
    _billNameController.text = bill.title;
    _providerController.text = bill.provider;
    _referenceController.text = bill.reference;
    _amountController.text = '${bill.amount}';
    _recurrenceController.text = bill.recurrence;
    _notesController.text = bill.notes;
    _dueDate = bill.dueDate;
    _responsibleId = bill.responsibleId;
    _amountController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    for (final c in [
      _billNameController,
      _providerController,
      _referenceController,
      _amountController,
      _recurrenceController,
      _notesController,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDueDate(DateTime today) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate!,
      firstDate: DateTime(today.year - 1),
      lastDate: DateTime(today.year + 2),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  Future<void> _save() async {
    final title = _billNameController.text.trim();
    final amount = parseAmount(_amountController.text);
    setState(() {
      _nameError = title.isEmpty ? context.l10n.validationBillName : null;
      _amountError =
          amount == null ? context.l10n.validationAmount : null;
    });
    if (title.isEmpty || amount == null) return;

    final bills = context.read<BillsCubit>();
    final current = bills.state.billById(widget.billId);
    await bills.updateBill(current.copyWith(
      title: title,
      provider: _providerController.text.trim(),
      reference: _referenceController.text.trim(),
      amount: amount,
      recurrence: _recurrenceController.text.trim().isEmpty
          ? current.recurrence
          : _recurrenceController.text.trim(),
      notes: _notesController.text.trim(),
      dueDate: _dueDate,
      responsibleId: _responsibleId,
    ));
    if (!mounted) return;
    widget.onSaveChanges?.call();
  }

  @override
  Widget build(BuildContext context) {
    final billsState = context.watch<BillsCubit>().state;
    final familyState = context.watch<FamilyCubit>().state;
    final bill = _original!;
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
              _buildHeading(bill),
              _billSummaryCard(billsState, bill),
              const SizedBox(height: 12),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _billTypeRow(bill),
                      _billForm(billsState, familyState, bill),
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
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.editBillEyebrow(formatMonthYear(bill.dueDate).toUpperCase()),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2E6F63),
                    height: 1.5,
                    letterSpacing: 0.5,
                  ),
                ),
                Text(
                  context.l10n.editBillTitle(context.l10n.service(bill.service).toLowerCase()),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: DarnaColors.primary,
                    height: 1.2,
                    letterSpacing: -0.9,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _billSummaryCard(BillsState billsState, Bill bill) {
    final amount = parseAmount(_amountController.text);
    final average = billsState.recentAverage(bill.id);
    final recent = billsState
        .paymentsFor(bill.id)
        .where((p) => p.forDueDate != bill.dueDate)
        .take(3)
        .toList()
        .reversed;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(16)),
        boxShadow: [
          BoxShadow(color: Color(0x40000000), blurRadius: 4, offset: Offset(0, 3)),
        ],
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0F4D46), Color(0xFF23B3A3)],
        ),
      ),
      child: Stack(
        children: [
          PositionedDirectional(
            end: 0,
            top: 0,
            child: SizedBox(
              width: 100,
              height: 110,
              child: Image.asset(
                'assets/images/bill_details_motion_artwork.png',
                fit: BoxFit.contain,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(18, 16, 110, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: const BoxDecoration(
                    color: Color(0xFF1A6358),
                    borderRadius: BorderRadius.all(Radius.circular(20)),
                  ),
                  child: Text(
                    '${context.l10n.service(bill.service)} · ${formatMonthYear(bill.dueDate)}'
                        .toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: DarnaColors.mutedGold,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          amount == null
                              ? '—'
                              : formatNumber(amount),
                          style: const TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            height: 1.0,
                            letterSpacing: -1,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      currencyLabel,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFFA8C5BE),
                        height: 1.0,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  average == null
                      ? context.l10n.editBillDue(formatShortDate(_dueDate!))
                      : context.l10n.editBillDueAverage(
                          formatShortDate(_dueDate!), formatDzd(average)),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFFA8C5BE),
                  ),
                ),
                if (recent.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    recent
                        .map((p) =>
                            context.l10n.editBillMonthPaid(
                                formatShortMonth(p.forDueDate)))
                        .join('   '),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF8BB8B0),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _billTypeRow(Bill bill) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.schedule, size: 12, color: DarnaColors.primary),
          const SizedBox(width: 4),
          Text(
            isVariableService(bill.service)
                ? context.l10n
                    .editBillVariableAmount(context.l10n.service(bill.service))
                : context.l10n
                    .editBillFixedAmount(context.l10n.service(bill.service)),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: DarnaColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _billForm(BillsState billsState, FamilyState familyState, Bill bill) {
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
          _formField(context.l10n.addBillName, _billNameController,
              fieldKey: 'edit-bill-name', errorText: _nameError),
          const SizedBox(height: 14),
          _formField(context.l10n.addBillProvider, _providerController,
              fieldKey: 'edit-bill-provider'),
          const SizedBox(height: 14),
          _formField(context.l10n.addBillReference, _referenceController,
              fieldKey: 'edit-bill-reference'),
          const SizedBox(height: 14),
          _formField(
            isVariableService(bill.service)
                ? context.l10n.addBillThisBill
                : context.l10n.addBillAmount,
            _amountController,
            fieldKey: 'edit-bill-amount',
            errorText: _amountError,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 14),
          _formField(context.l10n.addBillRecurrence, _recurrenceController),
          const SizedBox(height: 14),
          _label(context.l10n.addBillDueDate),
          const SizedBox(height: 6),
          GestureDetector(
            key: const ValueKey('edit-bill-due-date'),
            onTap: () => _pickDueDate(billsState.today),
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
          _label(context.l10n.addBillResponsible),
          const SizedBox(height: 6),
          _box(
            DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                key: const ValueKey('edit-bill-responsible'),
                value: _responsibleId,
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
                onChanged: (id) => setState(() => _responsibleId = id),
              ),
            ),
          ),
          const SizedBox(height: 14),
          _formField(context.l10n.addBillNotes, _notesController),
          const SizedBox(height: 14),
          Text(
            context.l10n.editBillFootnote,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w400,
              color: Color(0xFF9CA3A0),
              height: 1.5,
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

  Widget _label(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: DarnaColors.primary,
        height: 1.5,
      ),
    );
  }

  Widget _box(Widget child) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFD8E0DC)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: child,
    );
  }

  Widget _formField(
    String label,
    TextEditingController controller, {
    String? fieldKey,
    String? errorText,
    TextInputType keyboardType = TextInputType.text,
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
                  : const Color(0xFFD8E0DC),
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: TextField(
            key: fieldKey == null ? null : ValueKey(fieldKey),
            controller: controller,
            keyboardType: keyboardType,
            style: _inputStyle,
            decoration: const InputDecoration(
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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

  Widget _buildActionFooter() {
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: () => _save(),
            child: Container(
              width: double.infinity,
              height: 50,
              decoration: const BoxDecoration(
                color: DarnaColors.primary,
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
              alignment: Alignment.center,
              child: Text(
                context.l10n.editBillSave,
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
