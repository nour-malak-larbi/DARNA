import 'package:darna_app/app.dart';
import 'package:darna_app/core/config/app_dependencies.dart';
import 'package:darna_app/core/config/clock.dart';
import 'package:darna_app/core/constants/service_type.dart';
import 'package:darna_app/core/database/seed_data.dart';
import 'package:darna_app/core/services/notification_service.dart';
import 'package:darna_app/core/theme/darna_theme.dart';
import 'package:darna_app/core/utils/l10n.dart';
import 'package:darna_app/features/auth/logic/auth_cubit.dart';
import 'package:darna_app/features/bills/data/models/bill.dart';
import 'package:darna_app/features/bills/data/models/payment.dart';
import 'package:darna_app/features/bills/logic/bills_cubit.dart';
import 'package:darna_app/features/family/data/models/member.dart';
import 'package:darna_app/features/family/logic/family_cubit.dart';
import 'package:darna_app/features/planner/data/holidays_repository.dart';
import 'package:darna_app/features/planner/data/models/household_task.dart';
import 'package:darna_app/features/planner/logic/holidays_cubit.dart';
import 'package:darna_app/features/planner/logic/tasks_cubit.dart';
import 'package:darna_app/features/profile/logic/notifications_cubit.dart';
import 'package:darna_app/features/profile/logic/settings_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

/// In-memory repositories plus their Cubits, for tests.
///
/// Reads come from the Cubit states; actions go through the Cubits, exactly
/// as the screens do.
class TestHousehold {
  /// Custom data; anything not given comes from the demo seed, except
  /// tasks, which default to none.
  TestHousehold({
    DateTime? today,
    String? householdName,
    List<Member>? members,
    List<Bill>? bills,
    List<Payment>? payments,
    List<HouseholdTask> tasks = const [],
    Backend? backend,
    HolidaysRepository holidays = const StaticHolidaysRepository(),
    NotificationService notifications = const NoNotificationService(),
  }) : deps = AppDependencies.inMemory(
          clock: today == null ? null : FixedClock(today),
          householdName: householdName,
          members: members,
          bills: bills,
          payments: payments,
          tasks: tasks,
          backend: backend,
          holidays: holidays,
          notifications: notifications,
        ) {
    auth = AuthCubit(deps.auth);
    billsCubit = BillsCubit(deps.bills, deps.clock);
    tasksCubit = TasksCubit(deps.tasks, deps.clock);
    family = FamilyCubit(deps.family, deps.auth);
    settings = SettingsCubit(deps.settings);
    holidaysCubit = HolidaysCubit(deps.holidays);
    notificationsCubit =
        NotificationsCubit(deps.notifications, devices: deps.deviceTokens);
    ready = Future.wait([
      auth.checkSession(),
      billsCubit.load(),
      tasksCubit.load(),
      family.load(),
      settings.load(),
      holidaysCubit.loadYear(deps.clock.today.year),
      notificationsCubit.start(),
    ]);
  }

  /// The demo household on 16 June 2026. With a [backend] (real accounts,
  /// see `test/helpers/fake_backend.dart`) the phone starts empty instead,
  /// as in the app.
  factory TestHousehold.seeded({
    Backend? backend,
    HolidaysRepository holidays = const StaticHolidaysRepository(),
    NotificationService notifications = const NoNotificationService(),
  }) =>
      TestHousehold(
        tasks: backend == null ? SeedData.tasks() : const [],
        backend: backend,
        holidays: holidays,
        notifications: notifications,
      );

  final AppDependencies deps;
  late final AuthCubit auth;
  late final BillsCubit billsCubit;
  late final TasksCubit tasksCubit;
  late final FamilyCubit family;
  late final SettingsCubit settings;
  late final HolidaysCubit holidaysCubit;
  late final NotificationsCubit notificationsCubit;

  /// Completes when every Cubit has loaded.
  late final Future<void> ready;

  /// Puts the Cubits above [child].
  Widget wrap(Widget child) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: auth),
          BlocProvider.value(value: billsCubit),
          BlocProvider.value(value: tasksCubit),
          BlocProvider.value(value: family),
          BlocProvider.value(value: settings),
          BlocProvider.value(value: holidaysCubit),
          BlocProvider.value(value: notificationsCubit),
        ],
        child: child,
      );

  /// The whole app, starting signed out.
  Widget app() => wrap(const DarnaAppView());

  // Reads.
  List<Bill> get bills => billsCubit.state.bills;
  Bill billById(String id) => billsCubit.state.billById(id);
  List<Payment> paymentsFor(String billId) =>
      billsCubit.state.paymentsFor(billId);
  List<HouseholdTask> get tasks => tasksCubit.state.tasks;
  HouseholdTask taskById(String id) => tasksCubit.state.taskById(id);
  List<HouseholdTask> tasksFor(String memberId) =>
      tasksCubit.state.tasksFor(memberId);
  List<Member> get members => family.state.members;
  Member get me => family.state.me;

  // Actions.
  Future<Bill> addBill({
    required DarnaServiceType service,
    required String title,
    required int amount,
    required DateTime dueDate,
    required String responsibleId,
  }) async {
    await ready;
    return billsCubit.addBill(
      service: service,
      title: title,
      amount: amount,
      dueDate: dueDate,
      responsibleId: responsibleId,
    );
  }

  Future<Payment> recordPayment({
    required String billId,
    required int amount,
    required DateTime paidOn,
    required String paidById,
    String note = '',
  }) async {
    await ready;
    return billsCubit.recordPayment(
      billId: billId,
      amount: amount,
      paidOn: paidOn,
      paidById: paidById,
      note: note,
    );
  }

  Future<HouseholdTask> addTask({
    required String title,
    required DateTime dueDate,
    required String assigneeId,
    String category = 'Task',
    String notes = '',
  }) async {
    await ready;
    return tasksCubit.addTask(
      title: title,
      dueDate: dueDate,
      assigneeId: assigneeId,
      category: category,
      notes: notes,
    );
  }

  Future<void> toggleTask(String taskId) async {
    await ready;
    await tasksCubit.toggleTask(taskId);
  }

  Future<Member> inviteMember({
    required String name,
    required String email,
  }) async {
    await ready;
    return family.inviteMember(name: name, email: email);
  }
}

/// A MaterialApp with the app theme and translations, in [locale]
/// (English by default).
Widget testApp(Widget home, {Locale locale = const Locale('en')}) =>
    MaterialApp(
      theme: DarnaTheme.light,
      locale: locale,
      supportedLocales: supportedAppLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      // As in DarnaAppView: dates and amounts follow the language.
      builder: (context, child) {
        Intl.defaultLocale = Localizations.localeOf(context).languageCode;
        return child!;
      },
      home: home,
    );

/// Pumps [home] with the household's Cubits above it, on a phone-sized
/// screen, and returns the household.
Future<TestHousehold> pumpWithStore(
  WidgetTester tester,
  Widget home, {
  TestHousehold? store,
  Locale locale = const Locale('en'),
}) async {
  final s = store ?? TestHousehold.seeded();
  await s.ready;
  tester.view.physicalSize = const Size(430 * 3, 932 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    s.wrap(testApp(home, locale: locale)),
  );
  await tester.pumpAndSettle();
  return s;
}
