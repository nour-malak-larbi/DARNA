import 'package:flutter/material.dart';
import 'package:darna_app/core/router/app_routes.dart';
import 'package:darna_app/core/utils/formatters.dart';
import 'package:darna_app/core/utils/l10n.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:darna_app/features/bills/logic/bills_cubit.dart';
import 'package:darna_app/core/widgets/widgets.dart';
import 'package:darna_app/features/bills/presentation/screens/bills_screens.dart';
import 'package:darna_app/features/dashboard/presentation/screens/dashboard_screens.dart';
import 'package:darna_app/features/family/presentation/screens/family_screens.dart';
import 'package:darna_app/features/home/presentation/screens/home_screen.dart';
import 'package:darna_app/features/family/logic/family_cubit.dart';
import 'package:darna_app/features/planner/logic/tasks_cubit.dart';
import 'package:darna_app/features/planner/presentation/screens/planner_screens.dart';
import 'package:darna_app/features/profile/logic/notifications_cubit.dart';
import 'package:darna_app/features/profile/logic/notifications_state.dart';
import 'package:darna_app/features/profile/presentation/screens/profile_screens.dart';
import 'package:darna_app/features/salary/presentation/screens/salary_screens.dart';
import 'package:share_plus/share_plus.dart';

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
    void comingSoon() => _showMessage(context.l10n.messageSalaryComingSoon);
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
    final bills = context
        .read<BillsCubit>()
        .state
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
      name: AppRoutes.addBill,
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
      name: AppRoutes.addBill,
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
    navigator.popUntil((route) => route.settings.name != AppRoutes.addBill);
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
              _showMessage(context.l10n.messageBillUpdated);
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
              _showMessage(context.l10n.paymentRecorded);
            },
          ),
        ),
        onDeleteBill: () => _deleteBill(billId),
        onReviewBillAlert: () => _push(
          BillAnomalyAlertScreen(
            onBack: navigator.pop,
            onReviewBill: navigator.pop,
            onMarkAsExpected: navigator.pop,
            onInvestigate: () => _push(
              InvestigateElectricityScreen(
                onBack: navigator.pop,
                onMarkAsExpected: () =>
                    navigator.popUntil((r) => r.settings.name == AppRoutes.billDetails),
              ),
            ),
          ),
        ),
      ),
      name: AppRoutes.billDetails,
    );
  }

  /// Create task -> Task created (the form is removed from the stack).
  void _openCreateTask() {
    final navigator = Navigator.of(context);
    _push(
      name: AppRoutes.createTask,
      CreateTaskScreen(
        onBack: navigator.pop,
        onSaveTask: (taskId) {
          navigator.popUntil((r) => r.settings.name != AppRoutes.createTask);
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
    _push(InviteMemberScreen(
      onBack: navigator.pop,
      onDone: navigator.pop,
      onShare: (subject, message) => SharePlus.instance
          .share(ShareParams(text: message, subject: subject)),
    ));
  }

  /// Join a household with a code, then back to Family Space.
  void _openJoin() {
    final navigator = Navigator.of(context);
    _push(
      JoinHouseholdScreen(
        onBack: navigator.pop,
        onJoined: (household) {
          navigator.pop();
          _showMessage(context.l10n.messageJoined(household));
        },
      ),
    );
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
          _showMessage(context.l10n.messageResponsibilityAssigned);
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

  /// A tapped notification named [billId]: show that bill, if this phone
  /// has it.
  void _openNotifiedBill(String billId) {
    context.read<NotificationsCubit>().billOpened();
    final known =
        context.read<BillsCubit>().state.bills.any((b) => b.id == billId);
    if (!known) return;
    Navigator.of(context).popUntil((r) => r.isFirst);
    _openBillDetails(billId);
  }

  /// A tapped household notification (someone joined): show the Family
  /// tab, with the household read again.
  void _openNotifiedFamily() {
    context.read<NotificationsCubit>().familyOpened();
    context.read<FamilyCubit>().load();
    Navigator.of(context).popUntil((r) => r.isFirst);
    _select(DarnaNavTab.family);
  }

  @override
  void initState() {
    super.initState();
    // A notification tapped before the shell was shown (it started the app).
    final notifications = context.read<NotificationsCubit>().state;
    final pending = notifications.openBillId;
    if (pending != null) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _openNotifiedBill(pending));
    } else if (notifications.openFamily) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _openNotifiedFamily());
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<NotificationsCubit, NotificationsState>(
          listenWhen: (before, after) =>
              after.openBillId != null && before.openBillId != after.openBillId,
          listener: (context, state) => _openNotifiedBill(state.openBillId!),
        ),
        BlocListener<NotificationsCubit, NotificationsState>(
          listenWhen: (before, after) => after.openFamily && !before.openFamily,
          listener: (context, _) => _openNotifiedFamily(),
        ),
      ],
      child: _tabScreen(context),
    );
  }

  Widget _tabScreen(BuildContext context) {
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
          onJoin: _openJoin,
          onAssignResponsibility: () => _openAssign(null),
          onMemberTap: _openMember,
          onBillTap: _openBillDetails,
        ),
      DarnaNavTab.planner => TodoListScreen(
          onTabSelected: _select,
          onAddTask: _openCreateTask,
          onDeleteTask: _deleteTask,
        ),
      DarnaNavTab.profile => ProfileScreen(
          onTabSelected: _select,
          onOpenFamilySpace: () => _select(DarnaNavTab.family),
          onHelp: () => _showMessage(context.l10n.messageHelpComingSoon),
          onSettings: () => _push(
            SettingsScreen(
              onBack: () => Navigator.of(context).pop(),
              onLogOut: _confirmLogOut,
              onTabSelected: (tab) {
                Navigator.of(context).popUntil((r) => r.isFirst);
                _select(tab);
              },
            ),
          ),
        ),
    };
  }

  /// Asks first, closes the bill's screens, then deletes it.
  Future<void> _deleteBill(String billId) async {
    final l10n = context.l10n;
    final bills = context.read<BillsCubit>();
    final title = bills.state.findBill(billId)?.title ?? '';
    final confirmed = await _confirm(
      title: l10n.deleteBillTitle(title),
      description: l10n.deleteBillBody,
    );
    if (!confirmed || !mounted) return;
    Navigator.of(context)
        .popUntil((r) => r.settings.name != AppRoutes.billDetails);
    try {
      await bills.deleteBill(billId);
      _showMessage(l10n.messageBillDeleted(title));
    } catch (e) {
      _showMessage(l10n.errorOf(e));
    }
  }

  /// Asks first, then deletes the task.
  Future<void> _deleteTask(String taskId) async {
    final l10n = context.l10n;
    final tasks = context.read<TasksCubit>();
    final task = tasks.state.tasks.firstWhere((t) => t.id == taskId);
    final confirmed = await _confirm(
      title: l10n.deleteTaskTitle(task.title),
      description: l10n.deleteTaskBody,
    );
    if (!confirmed || !mounted) return;
    try {
      await tasks.deleteTask(task.id);
      _showMessage(l10n.messageTaskDeleted(task.title));
    } catch (e) {
      _showMessage(l10n.errorOf(e));
    }
  }

  /// "Delete" / "Keep" dialog; true when the user chose Delete.
  Future<bool> _confirm({
    required String title,
    required String description,
  }) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: DarnaConfirmationDialog(
          title: title,
          description: description,
          primaryLabel: l10n.deleteConfirm,
          secondaryLabel: l10n.deleteKeep,
          onPrimaryPressed: () => Navigator.of(dialogContext).pop(true),
          onSecondaryPressed: () => Navigator.of(dialogContext).pop(false),
        ),
      ),
    );
    return confirmed == true;
  }

  Future<void> _confirmLogOut() async {
    final navigator = Navigator.of(context);
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: DarnaConfirmationDialog(
          title: l10n.logOutTitle,
          description: l10n.logOutBody,
          primaryLabel: l10n.settingsLogOut,
          secondaryLabel: l10n.logOutStay,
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
