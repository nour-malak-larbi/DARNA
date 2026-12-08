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
import 'package:darna_app/features/bills/data/models/bill.dart';
import 'package:darna_app/features/bills/data/models/month_summary.dart';
import 'package:darna_app/core/widgets/widgets.dart';

const _utilityServices = {
  DarnaServiceType.electricity,
  DarnaServiceType.water,
  DarnaServiceType.gas,
};

/// All Bills screen (`05 — Bills & Services / 06 All Bills`).
class AllBillsScreen extends StatefulWidget {
  const AllBillsScreen({
    super.key,
    this.onBack,
    this.onAddBill,
    this.onBillTap,
    this.initialQuery = '',
  });

  /// Pre-fills the search, e.g. with a service name.
  final String initialQuery;
  final VoidCallback? onBack;
  final VoidCallback? onAddBill;
  /// Called with the tapped bill's id.
  final ValueChanged<String>? onBillTap;

  @override
  State<AllBillsScreen> createState() => _AllBillsScreenState();
}

class _AllBillsScreenState extends State<AllBillsScreen> {
  static const List<BillStatus?> _filterStatuses = [
    null,
    BillStatus.upcoming,
    BillStatus.paid,
    BillStatus.overdue,
  ];
  int _selectedFilter = 0;
  late final TextEditingController _searchController =
      TextEditingController(text: widget.initialQuery);

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Bill> _visibleBills(BillsState billsState) {
    final status = _filterStatuses[_selectedFilter];
    final query = _searchController.text.trim().toLowerCase();
    final l10n = context.l10n;
    return billsState.bills.where((bill) {
      if (status != null && billsState.statusOf(bill) != status) return false;
      if (query.isEmpty) return true;
      return bill.title.toLowerCase().contains(query) ||
          serviceLabel(bill.service).toLowerCase().contains(query) ||
          l10n.service(bill.service).toLowerCase().contains(query);
    }).toList();
  }

  _BillData _rowFor(BillsState billsState, FamilyState familyState, Bill bill) {
    final responsible = familyState.memberById(bill.responsibleId);
    return _BillData(
      id: bill.id,
      artwork: serviceArtwork(bill.service),
      title: bill.title,
      subtitle: '${formatShortDate(bill.dueDate)} · ${responsible.firstName}',
      amount: formatDzd(bill.amount),
      status: statusBadge(billsState.statusOf(bill)),
    );
  }

  List<Widget> _buildBillSections(BillsState billsState, FamilyState familyState) {
    final visible = _visibleBills(billsState);
    if (visible.isEmpty) {
      final query = _searchController.text.trim();
      return [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Center(
            child: Text(
              query.isEmpty
                  ? context.l10n.billsNoneYet
                  : context.l10n.billsNoMatch(query),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: DarnaColors.textSecondary,
                height: 1.5,
              ),
            ),
          ),
        ),
      ];
    }
    final utilities = visible
        .where((b) => _utilityServices.contains(b.service))
        .map((b) => _rowFor(billsState, familyState, b))
        .toList();
    final obligations = visible
        .where((b) => !_utilityServices.contains(b.service))
        .map((b) => _rowFor(billsState, familyState, b))
        .toList();
    return [
      if (utilities.isNotEmpty) ...[
        _buildSection(title: context.l10n.billsUtilities, rows: utilities),
        const SizedBox(height: 20),
      ],
      if (obligations.isNotEmpty) ...[
        _buildSection(
          title: context.l10n.billsHomeObligations,
          rows: obligations,
        ),
        const SizedBox(height: 20),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final billsState = context.watch<BillsCubit>().state;
    final familyState = context.watch<FamilyCubit>().state;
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
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 12),
                child: _buildHeading(context, billsState.today),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSearchField(),
                      const SizedBox(height: 20),
                      _buildFilterTabs(),
                      const SizedBox(height: 20),
                      _buildSummaryCard(
                        billsState.monthSummary,
                        billsState.today,
                      ),
                      const SizedBox(height: 20),
                      ..._buildBillSections(billsState, familyState),
                      Text(
                        context.l10n.billsStatusDisclaimer,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w400,
                          color: Color(0xFFA0A8A2),
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              _buildBottomCta(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeading(BuildContext context, DateTime today) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 30,
          height: 40,
          child: GestureDetector(
            onTap: widget.onBack,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: MirrorInRtl(child: SvgPicture.asset(
                'assets/icons/arrow_left_all_bills.svg',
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
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF626B64),
                  height: 1.5,
                  letterSpacing: 0,
                ),
              ),
              Text(
                context.l10n.billsTitle,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF262E29),
                  height: 1.18,
                  letterSpacing: -0.9,
                ),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: widget.onAddBill,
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
              'assets/icons/plus.svg',
              width: 20,
              height: 20,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.billsFindBill,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF262E29),
            height: 1.5,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: DarnaColors.border),
            boxShadow: const [
              BoxShadow(
                color: Color(0x21093D36),
                blurRadius: 5,
                offset: Offset(0, 2),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFF262E29),
                    height: 1.5,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    hintText: context.l10n.billsSearchHint,
                    hintStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: Color(0xFFA0A8A2),
                      height: 1.5,
                    ),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SvgPicture.asset(
                'assets/icons/search.svg',
                width: 18,
                height: 18,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFilterTabs() {
    final l10n = context.l10n;
    final filters = [
      l10n.billsFilterAll,
      l10n.billsFilterUpcoming,
      l10n.billsFilterPaid,
      l10n.billsFilterOverdue,
    ];
    return Row(
      children: List.generate(filters.length, (index) {
        final selected = index == _selectedFilter;
        return Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _selectedFilter = index),
            child: Container(
              height: 34,
              margin: EdgeInsetsDirectional.only(
                  end: index == filters.length - 1 ? 0 : 6),
              decoration: BoxDecoration(
                color: selected ? DarnaColors.primary : Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: selected
                    ? null
                    : Border.all(color: DarnaColors.border),
              ),
              alignment: Alignment.center,
              child: Text(
                filters[index],
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : const Color(0xFF626B64),
                  height: 1.0,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildSummaryCard(MonthSummary summary, DateTime today) {
    final l10n = context.l10n;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xF20F4D46), Color(0xF223B3A3)],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 2,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  l10n.billsMonthTotal(
                    formatMonth(today),
                    summary.billCount,
                  ),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: Colors.white,
                    height: 1.5,
                  ),
                ),
              ),
              Text(
                formatDzd(summary.totalDue),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  height: 1.0,
                  letterSpacing: -0.4,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            height: 1,
            color: const Color(0x99C2D4BB),
          ),
          const SizedBox(height: 10),
          _summaryDetailRow(
            dotColor: const Color(0xFFC18C66),
            label: l10n.billsUnpaidCount(summary.unpaidCount),
            amount: formatDzd(summary.remaining),
          ),
          const SizedBox(height: 8),
          _summaryDetailRow(
            dotColor: DarnaColors.primary,
            label: l10n.billsPaidCount(summary.paidCount),
            amount: formatDzd(summary.totalPaid),
          ),
        ],
      ),
    );
  }

  Widget _summaryDetailRow({
    required Color dotColor,
    required String label,
    required String amount,
  }) {
    return Row(
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            color: dotColor,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: Colors.white,
              height: 1.5,
            ),
          ),
        ),
        Text(
          amount,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFFF7F3E8),
            height: 1.0,
          ),
        ),
      ],
    );
  }

  Widget _buildSection({
    required String title,
    required List<_BillData> rows,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF262E29),
              height: 1.0,
            ),
          ),
        ),
        ...rows.map((row) {
          final isLast = row == rows.last;
          return _BillRow(
            data: row,
            showDivider: !isLast,
            onTap: widget.onBillTap == null
                ? null
                : () => widget.onBillTap!(row.id),
          );
        }),
      ],
    );
  }

  Widget _buildBottomCta() {
    return Container(
      color: const Color(0xFFF7F3E8),
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
      child: GestureDetector(
        onTap: widget.onAddBill,
        child: Container(
          height: 50,
          decoration: BoxDecoration(
            color: DarnaColors.primary,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.asset(
                'assets/icons/plus.svg',
                width: 18,
                height: 18,
                colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
              ),
              const SizedBox(width: 8),
              Text(
                context.l10n.billsAddBill,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  height: 1.0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BillData {
  const _BillData({
    required this.id,
    required this.artwork,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.status,
  });

  final String id;
  final String artwork;
  final String title;
  final String subtitle;
  final String amount;
  final DarnaStatusType status;
}

class _BillRow extends StatelessWidget {
  const _BillRow({
    required this.data,
    required this.showDivider,
    this.onTap,
  });

  final _BillData data;
  final bool showDivider;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          border: showDivider
              ? const Border(bottom: BorderSide(color: DarnaColors.border))
              : null,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                data.artwork,
                width: 44,
                height: 44,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF262E29),
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    data.subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: Color(0xFF626B64),
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 3),
                  DarnaStatusBadge(type: data.status),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              data.amount,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Color(0xFF262E29),
                height: 1.0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
