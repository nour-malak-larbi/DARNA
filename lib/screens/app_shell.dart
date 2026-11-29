import 'package:flutter/material.dart';
import 'package:darna_app/core/format.dart';
import 'package:darna_app/data/darna_scope.dart';
import 'package:darna_app/widgets/widgets.dart';
import 'bills/bills_screens.dart';
import 'dashboard/dashboard_screens.dart';
import 'family/family_screens.dart';
import 'home/home_screen.dart';
import 'planner/planner_screens.dart';
import 'profile/profile_screens.dart';
import 'salary/salary_screens.dart';

/// Root shell that switches between the five primary destinations.
class AppShell extends StatefulWidget {
  const AppShell({super.key, this.onLogOut});

  /// Called after the user confirms "Log out of Darna?".
  final VoidCallback? onLogOut;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  DarnaNavTab _tab = DarnaNavTab.home;

  void _select(DarnaNavTab tab) {
    if (tab == _tab) return;
    setState(() => _tab = tab);
  }

  /// Salary planning is outside the MVP: the screen is viewable, and its
  /// edit actions explain that instead of opening another copy of itself.
  void _openSalary() {
    final navigator = Navigator.of(context);
    void comingSoon() => _showMessage('Salary planning is coming after the MVP.');
    _push(
      SalaryDistributionScreen(
        onBack: navigator.pop,
        onEditIncome: comingSoon,
        onEditAllocation: comingSoon,
        onEditAll: comingSoon,
        onAllocationTap: comingSoon,
        onTabSelected: (tab) {
          navigator.popUntil((r) => r.isFirst);
          _select(tab);
        },
      ),
    );
  }

  Future<void> _push(Widget screen, {String? name}) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => screen,
        settings: RouteSettings(name: name),
      ),
    );
  }

  static const _addBillRoute = 'add-bill';

  void _openAllBills({String query = ''}) {
    _push(
      AllBillsScreen(
        initialQuery: query,
        onBack: () => Navigator.of(context).pop(),
        onAddBill: _openAddBill,
        onBillTap: _openBillDetails,
      ),
    );
  }

  /// Home service card: its bill, its filtered list, or a new bill for it.
  void _openService(DarnaServiceType service) {
    final bills = DarnaScope.of(context)
        .bills
        .where((b) => b.service == service)
        .toList();
    switch (bills.length) {
      case 0:
        _openAddBillFor(service);
      case 1:
        _openBillDetails(bills.single.id);
      default:
        _openAllBills(query: serviceLabel(service));
    }
  }

  /// Choose service -> Add bill -> Bill created.
  void _openAddBill() {
    _push(
      name: _addBillRoute,
      ChooseServiceScreen(
        onBack: () => Navigator.of(context).pop(),
        onServiceSelect: (label) {
          final service = serviceFromLabel(label);
          if (service != null) _openAddBillFor(service);
        },
      ),
    );
  }

  /// Add bill for a known service (skips the service chooser).
  void _openAddBillFor(DarnaServiceType service) {
    _push(
      name: _addBillRoute,
      AddBillScreen(
        service: service,
        onBack: () => Navigator.of(context).pop(),
        onSaveBill: _showBillCreated,
      ),
    );
  }

  /// Replaces the add-bill steps with the confirmation, so Back from it
  /// returns to where the flow started instead of to the filled-in form.
  void _showBillCreated(String billId) {
    final navigator = Navigator.of(context);
    navigator.popUntil((route) => route.settings.name != _addBillRoute);
    _push(
      BillCreatedScreen(
        billId: billId,
        onBack: () => navigator.pop(),
        onViewBillDetails: () {
          navigator.pop();
          _openBillDetails(billId);
        },
        onBackToAllBills: () {
          navigator.popUntil((route) => route.isFirst);
          _openAllBills();
        },
      ),
    );
  }

  void _openBillDetails(String billId) {
    final navigator = Navigator.of(context);
    void openEdit() => _push(
          EditBillScreen(
            billId: billId,
            onBack: navigator.pop,
            onSaveChanges: () {
              navigator.pop();
              _showMessage('Bill updated');
            },
          ),
        );
    _push(
      BillDetailsScreen(
        billId: billId,
        onBack: navigator.pop,
        onEditBill: openEdit,
        onAssign: openEdit,
        onEditReminder: openEdit,
        onMarkPaid: () => _push(
          ManualRecordPaymentScreen(
            billId: billId,
            onBack: navigator.pop,
            onConfirmPayment: () {
              navigator.pop();
              _showMessage('Payment recorded');
            },
          ),
        ),
        onReviewBillAlert: () => _push(
          BillAnomalyAlertScreen(
            onBack: navigator.pop,
            onReviewBill: navigator.pop,
            onMarkAsExpected: navigator.pop,
            onInvestigate: () => _push(
              InvestigateElectricityScreen(
                onBack: navigator.pop,
                onMarkAsExpected: () =>
                    navigator.popUntil((r) => r.settings.name == _detailsRoute),
              ),
            ),
          ),
        ),
      ),
      name: _detailsRoute,
    );
  }

  static const _detailsRoute = 'bill-details';
  static const _createTaskRoute = 'create-task';

  /// Create task -> Task created (the form is removed from the stack).
  void _openCreateTask() {
    final navigator = Navigator.of(context);
    _push(
      name: _createTaskRoute,
      CreateTaskScreen(
        onBack: navigator.pop,
        onSaveTask: (taskId) {
          navigator.popUntil((r) => r.settings.name != _createTaskRoute);
          _push(
            TaskCreatedScreen(
              taskId: taskId,
              onBack: navigator.pop,
              onViewPlanner: () {
                navigator.pop();
                _openPlannerCalendar();
              },
              onBackToTodoList: () {
                navigator.popUntil((r) => r.isFirst);
                _select(DarnaNavTab.planner);
              },
            ),
          );
        },
      ),
    );
  }

  void _openInvite() {
    final navigator = Navigator.of(context);
    _push(InviteMemberScreen(onBack: navigator.pop, onDone: navigator.pop));
  }

  void _openMember(String memberId) {
    final navigator = Navigator.of(context);
    _push(
      FamilyMemberDetailsScreen(
        memberId: memberId,
        onBack: navigator.pop,
        onAssignResponsibility: () => _openAssign(memberId),
        onBillTap: _openBillDetails,
      ),
    );
  }

  void _openAssign(String? memberId) {
    final navigator = Navigator.of(context);
    _push(
      AssignResponsibilityScreen(
        memberId: memberId,
        onBack: navigator.pop,
        onConfirmAssignment: () {
          navigator.pop();
          _showMessage('Responsibility assigned');
        },
      ),
    );
  }

  void _openPlannerCalendar() {
    final navigator = Navigator.of(context);
    _push(
      PlannerCalendarScreen(
        onBack: navigator.pop,
        onAddEvent: _openCreateTask,
        onBillTap: _openBillDetails,
        onTabSelected: (tab) {
          navigator.popUntil((r) => r.isFirst);
          _select(tab);
        },
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return switch (_tab) {
      DarnaNavTab.home => HomeScreen(
          onTabSelected: _select,
          onAllBills: _openAllBills,
          onServiceTap: _openService,
          onAddObligation: _openAddBill,
          onReviewBill: _openBillDetails,
          onOpenPlanner: _openPlannerCalendar,
          onOpenFamilySpace: () => _select(DarnaNavTab.family),
          onOpenTodoList: () => _select(DarnaNavTab.planner),
          onOpenSalary: _openSalary,
        ),
      DarnaNavTab.dashboard => DashboardScreen(
          onTabSelected: _select,
          onAllBills: _openAllBills,
          onBillTap: _openBillDetails,
          onViewFinancialDetails: () => _push(
            FinancialDetailsScreen(
              onBack: () => Navigator.of(context).pop(),
              onViewAllBills: _openAllBills,
              onSalaryDistribution: _openSalary,
            ),
          ),
        ),
      DarnaNavTab.family => FamilySpaceScreen(
          onTabSelected: _select,
          onAllBills: _openAllBills,
          onTodoList: () => _select(DarnaNavTab.planner),
          onInvite: _openInvite,
          onAssignResponsibility: () => _openAssign(null),
          onMemberTap: _openMember,
          onBillTap: _openBillDetails,
        ),
      DarnaNavTab.planner => TodoListScreen(
          onTabSelected: _select,
          onAddTask: _openCreateTask,
        ),
      DarnaNavTab.profile => ProfileScreen(
          onTabSelected: _select,
          onOpenFamilySpace: () => _select(DarnaNavTab.family),
          onHelp: () => _showMessage('Help & support is coming after the MVP.'),
          onSettings: () => _push(
            SettingsScreen(
              onBack: () => Navigator.of(context).pop(),
              onLogOut: _confirmLogOut,
            ),
          ),
        ),
    };
  }

  Future<void> _confirmLogOut() async {
    final navigator = Navigator.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: DarnaConfirmationDialog(
          title: 'Log out of Darna?',
          description:
              'Your household records are saved. You can log back in any time.',
          primaryLabel: 'Log Out',
          secondaryLabel: 'Stay in Darna',
          onPrimaryPressed: () => Navigator.of(dialogContext).pop(true),
          onSecondaryPressed: () => Navigator.of(dialogContext).pop(false),
        ),
      ),
    );
    if (confirmed != true) return;
    navigator.popUntil((r) => r.isFirst);
    widget.onLogOut?.call();
  }
}
