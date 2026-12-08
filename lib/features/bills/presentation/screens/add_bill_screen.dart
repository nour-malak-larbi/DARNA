import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:darna_app/core/utils/formatters.dart';
import 'package:darna_app/core/utils/l10n.dart';
import 'package:darna_app/core/theme/darna_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:darna_app/features/bills/logic/bills_cubit.dart';
import 'package:darna_app/features/bills/logic/bills_state.dart';
import 'package:darna_app/features/family/logic/family_cubit.dart';
import 'package:darna_app/features/family/logic/family_state.dart';
import 'package:darna_app/core/widgets/widgets.dart';

/// Add Bill screen (`05 — Bills & Services / 08 Add Bill`).
///
/// Utilities (electricity, water, gas) get expected / actual amounts; rent and
/// housing installments get a single fixed amount.
class AddBillScreen extends StatefulWidget {
  const AddBillScreen({
    super.key,
    this.service = DarnaServiceType.electricity,
    this.onBack,
    this.onSaveBill,
  });

  final DarnaServiceType service;
  final VoidCallback? onBack;

  /// Called with the new bill's id after it is saved to the store.
  final ValueChanged<String>? onSaveBill;

  @override
  State<AddBillScreen> createState() => _AddBillScreenState();
}

class _AddBillScreenState extends State<AddBillScreen> {
  // Filled in didChangeDependencies, with defaults in the app language.
  late final TextEditingController _billNameController;
  late final TextEditingController _recurrenceController;
  late final TextEditingController _reminderController;
  bool _controllersReady = false;
  final _providerController = TextEditingController();
  final _accountController = TextEditingController();
  final _expectedController = TextEditingController();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime? _dueDate;
  String? _responsibleId;
  String? _nameError;
  String? _amountErrorText;

  bool get _isVariable => isVariableService(widget.service);

  @override
  void initState() {
    super.initState();
    // Keep the identity card's live amount in sync with what is typed.
    _amountController.addListener(_refresh);
    _expectedController.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_controllersReady) {
      _controllersReady = true;
      final l10n = context.l10n;
      _billNameController =
          TextEditingController(text: l10n.service(widget.service));
      _recurrenceController =
          TextEditingController(text: l10n.recurrenceMonthly);
      _reminderController =
          TextEditingController(text: l10n.addBillDefaultReminder);
    }
    final billsState = context.read<BillsCubit>().state;
    final familyState = context.read<FamilyCubit>().state;
    _dueDate ??= billsState.today.add(const Duration(days: 7));
    _responsibleId ??= familyState.members.first.id;
  }

  @override
  void dispose() {
    for (final c in [
      _billNameController,
      _providerController,
      _accountController,
      _expectedController,
      _amountController,
      _recurrenceController,
      _reminderController,
      _notesController,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Variable bills use the actual amount when typed, else the expected one.
  int? get _enteredAmount {
    if (!_isVariable || _amountController.text.trim().isNotEmpty) {
      return parseAmount(_amountController.text);
    }
    return parseAmount(_expectedController.text);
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
    final amount = _enteredAmount;
    final l10n = context.l10n;
    setState(() {
      _nameError = title.isEmpty ? l10n.validationBillName : null;
      _amountErrorText = amount == null ? l10n.validationAmount : null;
    });
    if (title.isEmpty || amount == null) return;

    final bill = await context.read<BillsCubit>().addBill(
      service: widget.service,
      title: title,
      amount: amount,
      dueDate: _dueDate!,
      responsibleId: _responsibleId!,
      provider: _providerController.text,
      reference: _accountController.text,
      notes: _notesController.text,
      recurrence: l10n.recurrenceToSave(_recurrenceController.text),
    );
    if (!mounted) return;
    widget.onSaveBill?.call(bill.id);
  }

  @override
  Widget build(BuildContext context) {
    final billsState = context.watch<BillsCubit>().state;
    final familyState = context.watch<FamilyCubit>().state;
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
              _buildServiceIdentity(familyState),
              const SizedBox(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildBillForm(billsState, familyState),
                      const SizedBox(height: 18),
                      _buildBeforeSaveAlert(),
                      const SizedBox(height: 20),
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

  Widget _buildHeading() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: widget.onBack,
            behavior: HitTestBehavior.opaque,
            child: const SizedBox(
              width: 30,
              height: 40,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: _BackArrow(),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.addBillEyebrow,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: DarnaColors.textSecondary,
                    height: 1.5,
                    letterSpacing: 0.8,
                  ),
                ),
                Text(
                  context.l10n.addBillTitle(
                      context.l10n.service(widget.service).toLowerCase()),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: DarnaColors.primary,
                    height: 1.18,
                    letterSpacing: -0.8,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceIdentity(FamilyState familyState) {
    final amount = _enteredAmount;
    final responsible = familyState.memberById(_responsibleId!);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: const BoxDecoration(
        color: DarnaColors.primary,
        borderRadius: BorderRadius.all(Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Color(0x401F261F),
            blurRadius: 10,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: const Color(0xFFEAF2EA),
            ),
            child: Image.asset(
              serviceArtwork3d(widget.service),
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.service(widget.service),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: DarnaColors.ivory,
                    height: 1.3,
                  ),
                ),
                Container(
                  margin: const EdgeInsets.only(top: 6),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: const BoxDecoration(
                    color: Color(0xFF1A6B5C),
                    borderRadius: BorderRadius.all(Radius.circular(6)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.schedule,
                          size: 12, color: DarnaColors.mutedGold),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          _isVariable
                              ? context.l10n.addBillVariableUnpaid
                              : context.l10n.addBillFixedUnpaid,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: DarnaColors.mutedGold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  context.l10n.addBillDueResponsible(
                    formatShortDate(_dueDate!),
                    responsible.firstName,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFFA8C4BB),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                amount == null ? '—' : formatNumber(amount),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: DarnaColors.ivory,
                  height: 1.0,
                ),
              ),
              Text(
                context.l10n.addBillThisBillCaption,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                  color: Color(0xFFA8C4BB),
                  height: 1.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBillForm(BillsState billsState, FamilyState familyState) {
    final l10n = context.l10n;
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
          _formField(
            l10n.addBillName,
            _billNameController,
            fieldKey: 'add-bill-name',
            errorText: _nameError,
          ),
          const SizedBox(height: 14),
          _formField(
            l10n.addBillProvider,
            _providerController,
            fieldKey: 'add-bill-provider',
          ),
          const SizedBox(height: 14),
          _formField(
            l10n.addBillReference,
            _accountController,
          ),
          const SizedBox(height: 14),
          if (_isVariable)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _formField(
                    l10n.addBillExpected,
                    _expectedController,
                    fieldKey: 'add-bill-expected',
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _formField(
                    l10n.addBillThisBill,
                    _amountController,
                    fieldKey: 'add-bill-amount',
                    keyboardType: TextInputType.number,
                    errorText: _amountErrorText,
                  ),
                ),
              ],
            )
          else
            _formField(
              l10n.addBillAmount,
              _amountController,
              fieldKey: 'add-bill-amount',
              keyboardType: TextInputType.number,
              errorText: _amountErrorText,
            ),
          const SizedBox(height: 14),
          _formField(l10n.addBillRecurrence, _recurrenceController),
          const SizedBox(height: 14),
          _label(l10n.addBillDueDate),
          const SizedBox(height: 7),
          GestureDetector(
            key: const ValueKey('add-bill-due-date'),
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
          _formField(l10n.addBillReminder, _reminderController),
          const SizedBox(height: 14),
          _label(l10n.addBillResponsible),
          const SizedBox(height: 7),
          _box(
            DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                key: const ValueKey('add-bill-responsible'),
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
          _formField(
            l10n.addBillNotes,
            _notesController,
            keyboardType: TextInputType.multiline,
          ),
          const SizedBox(height: 14),
          Text(
            _isVariable
                ? l10n.addBillVariableHelp
                : l10n.addBillFixedHelp,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: DarnaColors.textSecondary,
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
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: DarnaColors.textPrimary,
        height: 1.5,
      ),
    );
  }

  Widget _box(Widget child, {bool hasError = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        border: Border.all(
          color: hasError ? DarnaColors.errorForeground : DarnaColors.border,
        ),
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
        const SizedBox(height: 7),
        Container(
          decoration: BoxDecoration(
            border: Border.all(
              color: errorText != null
                  ? DarnaColors.errorForeground
                  : DarnaColors.border,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: TextField(
            key: fieldKey == null ? null : ValueKey(fieldKey),
            controller: controller,
            keyboardType: keyboardType,
            maxLines: keyboardType == TextInputType.multiline ? null : 1,
            style: _inputStyle,
            decoration: const InputDecoration(
              border: InputBorder.none,
              isDense: true,
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 14, vertical: 13),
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

  Widget _buildBeforeSaveAlert() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: const BoxDecoration(
        color: DarnaColors.infoBackground,
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, size: 20, color: Color(0xFF345A71)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.addBillRecordTitle,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF345A71),
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.l10n.addBillRecordBody,
                  style: const TextStyle(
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

  Widget _buildActionFooter() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
      decoration: const BoxDecoration(
        color: DarnaColors.ivory,
        border: Border(top: BorderSide(color: DarnaColors.border)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: _save,
            child: Container(
              height: 52,
              width: double.infinity,
              decoration: const BoxDecoration(
                color: DarnaColors.primary,
                borderRadius: BorderRadius.all(Radius.circular(12)),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x400F4D46),
                    blurRadius: 14,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Text(
                context.l10n.addBillSave,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: DarnaColors.ivory,
                  height: 1.0,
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

class _BackArrow extends StatelessWidget {
  const _BackArrow();

  @override
  Widget build(BuildContext context) {
    return MirrorInRtl(child: SvgPicture.asset(
      'assets/icons/arrow_left_dark.svg',
      width: 22,
      height: 22,
    ));
  }
}
