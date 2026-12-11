import 'package:darna_app/core/config/clock.dart';
import 'package:darna_app/core/database/current_household.dart';
import 'package:darna_app/core/database/seed_data.dart';
import 'package:darna_app/core/services/device_token_remote.dart';
import 'package:darna_app/core/services/notification_service.dart';
import 'package:darna_app/features/auth/data/auth_gateway.dart';
import 'package:darna_app/features/auth/data/auth_repository.dart';
import 'package:darna_app/features/auth/data/in_memory_auth_repository.dart';
import 'package:darna_app/features/auth/data/online_auth_repository.dart';
import 'package:darna_app/features/bills/data/bills_repository.dart';
import 'package:darna_app/features/bills/data/in_memory_bills_repository.dart';
import 'package:darna_app/features/bills/data/models/bill.dart';
import 'package:darna_app/features/bills/data/sqflite_bills_repository.dart';
import 'package:darna_app/features/bills/data/models/payment.dart';
import 'package:darna_app/features/family/data/family_repository.dart';
import 'package:darna_app/features/family/data/household_remote.dart';
import 'package:darna_app/features/family/data/in_memory_family_repository.dart';
import 'package:darna_app/features/family/data/models/member.dart';
import 'package:darna_app/features/family/data/sqflite_family_repository.dart';
import 'package:darna_app/features/family/data/synced_family_repository.dart';
import 'package:darna_app/features/planner/data/holidays_repository.dart';
import 'package:darna_app/features/planner/data/in_memory_tasks_repository.dart';
import 'package:darna_app/features/planner/data/models/household_task.dart';
import 'package:darna_app/features/planner/data/sqflite_tasks_repository.dart';
import 'package:darna_app/features/planner/data/tasks_repository.dart';
import 'package:darna_app/features/profile/data/in_memory_settings_repository.dart';
import 'package:darna_app/features/profile/data/settings_repository.dart';
import 'package:darna_app/features/profile/data/sqflite_settings_repository.dart';
import 'package:sqflite/sqflite.dart';

/// The online part (Supabase in the app, fakes in tests): accounts, the
/// household and the push tokens. Bills and tasks always stay on the phone.
class Backend {
  const Backend({required this.auth, required this.household, this.devices});

  final AuthGateway auth;
  final HouseholdRemote household;

  /// Push tokens of the signed-in account (none: tokens are not saved).
  final DeviceTokenRemote? devices;
}

/// The clock and the repositories the app runs on. This is the one place
/// that decides where data lives: memory (tests, unsupported platforms) or
/// the local database (the real app), plus the [Backend] for accounts and
/// the household when the app has its Supabase keys. Without a backend,
/// sign-in is the offline demo sign-in.
class AppDependencies {
  const AppDependencies({
    required this.clock,
    required this.bills,
    required this.tasks,
    required this.family,
    required this.auth,
    required this.settings,
    this.holidays = const StaticHolidaysRepository(),
    this.notifications = const NoNotificationService(),
    this.deviceTokens,
  });

  /// Everything in memory. Without a [backend] it is the demo household
  /// (unless other data is given) and "today" is the fixed demo date, so
  /// the data always looks the same. With a [backend] (real accounts) it
  /// starts empty, on the real date.
  factory AppDependencies.inMemory({
    Clock? clock,
    String? householdName,
    List<Member>? members,
    List<Bill>? bills,
    List<Payment>? payments,
    List<HouseholdTask>? tasks,
    Backend? backend,
    HolidaysRepository holidays = const StaticHolidaysRepository(),
    NotificationService notifications = const NoNotificationService(),
  }) {
    final demo = backend == null;
    final household = CurrentHousehold();
    final billsRepository = InMemoryBillsRepository(
      bills: bills ?? (demo ? SeedData.bills() : const []),
      payments: payments ?? (demo ? SeedData.payments() : const []),
      household: household,
    );
    final tasksRepository = InMemoryTasksRepository(
      tasks: tasks ?? (demo ? SeedData.tasks() : const []),
      household: household,
    );
    final local = InMemoryFamilyRepository(
      householdName: householdName ?? (demo ? SeedData.householdName : ''),
      members: members ?? (demo ? SeedData.members() : const []),
      household: household,
      isMemberInUse: (id) =>
          billsRepository.mentionsMember(id) ||
          tasksRepository.mentionsMember(id),
    );
    final (family, auth) = _accounts(local, backend);
    return AppDependencies(
      clock: clock ?? (demo ? FixedClock(SeedData.today) : const SystemClock()),
      bills: billsRepository,
      tasks: tasksRepository,
      family: family,
      auth: auth,
      settings: InMemorySettingsRepository(),
      holidays: holidays,
      notifications: notifications,
      deviceTokens: backend?.devices,
    );
  }

  /// Everything in the local SQLite database (see `AppDatabase`), with the
  /// real date.
  factory AppDependencies.sqlite(
    Database db, {
    Clock clock = const SystemClock(),
    Backend? backend,
    HolidaysRepository holidays = const StaticHolidaysRepository(),
    NotificationService notifications = const NoNotificationService(),
  }) {
    // Shared, so signing in to another account switches all three.
    final household = CurrentHousehold();
    final (family, auth) = _accounts(
      SqfliteFamilyRepository(db, household: household),
      backend,
    );
    return AppDependencies(
      clock: clock,
      bills: SqfliteBillsRepository(db, household: household),
      tasks: SqfliteTasksRepository(db, household: household),
      family: family,
      auth: auth,
      settings: SqfliteSettingsRepository(db),
      holidays: holidays,
      notifications: notifications,
      deviceTokens: backend?.devices,
    );
  }

  /// Real accounts and the online household with a [backend]; otherwise
  /// the demo sign-in on the phone's household.
  static (FamilyRepository, AuthRepository) _accounts(
    LocalFamilyRepository local,
    Backend? backend,
  ) {
    if (backend == null) return (local, InMemoryAuthRepository(local));
    final synced = SyncedFamilyRepository(
      local: local,
      remote: backend.household,
      auth: backend.auth,
    );
    return (synced, OnlineAuthRepository(backend.auth, synced));
  }

  final Clock clock;
  final BillsRepository bills;
  final TasksRepository tasks;
  final FamilyRepository family;
  final AuthRepository auth;
  final SettingsRepository settings;

  /// Public holidays (the Nager.Date service in the app; none by default,
  /// so tests never use the network).
  final HolidaysRepository holidays;

  /// Push notifications (Firebase on Android; none elsewhere and in tests).
  final NotificationService notifications;

  /// Where push tokens are saved online; null without real accounts.
  final DeviceTokenRemote? deviceTokens;
}
