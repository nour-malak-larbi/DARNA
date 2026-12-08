import 'package:darna_app/core/config/clock.dart';
import 'package:darna_app/core/database/seed_data.dart';
import 'package:darna_app/features/auth/data/auth_repository.dart';
import 'package:darna_app/features/auth/data/in_memory_auth_repository.dart';
import 'package:darna_app/features/bills/data/bills_repository.dart';
import 'package:darna_app/features/bills/data/in_memory_bills_repository.dart';
import 'package:darna_app/features/bills/data/models/bill.dart';
import 'package:darna_app/features/bills/data/sqflite_bills_repository.dart';
import 'package:darna_app/features/bills/data/models/payment.dart';
import 'package:darna_app/features/family/data/family_repository.dart';
import 'package:darna_app/features/family/data/in_memory_family_repository.dart';
import 'package:darna_app/features/family/data/models/member.dart';
import 'package:darna_app/features/family/data/sqflite_family_repository.dart';
import 'package:darna_app/features/planner/data/in_memory_tasks_repository.dart';
import 'package:darna_app/features/planner/data/models/household_task.dart';
import 'package:darna_app/features/planner/data/sqflite_tasks_repository.dart';
import 'package:darna_app/features/planner/data/tasks_repository.dart';
import 'package:darna_app/features/profile/data/in_memory_settings_repository.dart';
import 'package:darna_app/features/profile/data/settings_repository.dart';
import 'package:darna_app/features/profile/data/sqflite_settings_repository.dart';
import 'package:sqflite/sqflite.dart';

/// The clock and the repositories the app runs on. This is the one place
/// that decides where data lives: memory (tests, unsupported platforms) or
/// the local database (the real app); Supabase joins in Phase 6.
class AppDependencies {
  const AppDependencies({
    required this.clock,
    required this.bills,
    required this.tasks,
    required this.family,
    required this.auth,
    required this.settings,
  });

  /// Everything in memory, filled with the demo household unless other
  /// data is given. "Today" is the fixed demo date so the data always looks
  /// the same.
  factory AppDependencies.inMemory({
    Clock? clock,
    String? householdName,
    List<Member>? members,
    List<Bill>? bills,
    List<Payment>? payments,
    List<HouseholdTask>? tasks,
  }) {
    final family = InMemoryFamilyRepository(
      householdName: householdName ?? SeedData.householdName,
      members: members ?? SeedData.members(),
    );
    return AppDependencies(
      clock: clock ?? FixedClock(SeedData.today),
      bills: InMemoryBillsRepository(
        bills: bills ?? SeedData.bills(),
        payments: payments ?? SeedData.payments(),
      ),
      tasks: InMemoryTasksRepository(tasks: tasks ?? SeedData.tasks()),
      family: family,
      auth: InMemoryAuthRepository(family),
      settings: InMemorySettingsRepository(),
    );
  }

  /// Everything in the local SQLite database (see `AppDatabase`), with the
  /// real date. Sign-in is still the demo sign-in until Phase 6.
  factory AppDependencies.sqlite(
    Database db, {
    Clock clock = const SystemClock(),
  }) {
    final family = SqfliteFamilyRepository(db);
    return AppDependencies(
      clock: clock,
      bills: SqfliteBillsRepository(db),
      tasks: SqfliteTasksRepository(db),
      family: family,
      auth: InMemoryAuthRepository(family),
      settings: SqfliteSettingsRepository(db),
    );
  }

  final Clock clock;
  final BillsRepository bills;
  final TasksRepository tasks;
  final FamilyRepository family;
  final AuthRepository auth;
  final SettingsRepository settings;
}
