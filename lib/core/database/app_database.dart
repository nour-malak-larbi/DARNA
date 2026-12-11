import 'package:darna_app/core/database/seed_data.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Opens the app's SQLite database (`darna.db`, in the app's private folder).
///
/// The first time, it creates the tables and fills them with the demo
/// household. After that, it opens the existing file, so data survives
/// closing the app.
abstract final class AppDatabase {
  static const fileName = 'darna.db';

  /// The file used with real accounts: it starts empty, separate from the
  /// demo household in [fileName].
  static const accountFileName = 'darna_account.db';

  /// Bump this and add a step to [_migrations] when the tables change.
  static const version = 2;

  /// Opens (or creates) the database.
  ///
  /// [installDay] is the day that plays the role of 16 June 2026 in the
  /// demo data (used only when the file is created). With [demo] false
  /// (real accounts), the file is [accountFileName] and starts with an
  /// empty, unnamed household. Tests pass [factory] and [path] (e.g.
  /// `inMemoryDatabasePath`) to use a database on the PC.
  static Future<Database> open({
    required DateTime installDay,
    bool demo = true,
    DatabaseFactory? factory,
    String? path,
  }) async {
    final dbFactory = factory ?? databaseFactory;
    final dbPath = path ??
        p.join(await dbFactory.getDatabasesPath(),
            demo ? fileName : accountFileName);
    return dbFactory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: version,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (db, _) async {
          await _createTables(db);
          if (demo) {
            await _insertSeed(db, installDay);
          } else {
            await db.insert(
                'household', {'id': SeedData.householdId, 'name': ''});
          }
        },
        onUpgrade: (db, from, to) async {
          for (var v = from + 1; v <= to; v++) {
            await _migrations[v]?.call(db);
          }
        },
      ),
    );
  }

  /// Steps that turn version `v - 1` into version `v`.
  static final Map<int, Future<void> Function(Database db)> _migrations = {
    // Real accounts: each household row belongs to the account that uses it,
    // so several accounts on one device each keep their own household.
    2: (db) async {
      await db.execute('ALTER TABLE household ADD COLUMN account_id TEXT');
      await db.execute(_accountIndex);
    },
  };

  static const _accountIndex =
      'CREATE UNIQUE INDEX idx_household_account ON household(account_id)';

  static Future<void> _createTables(Database db) async {
    final batch = db.batch()
      ..execute('''
        CREATE TABLE household (
          id TEXT PRIMARY KEY,
          name TEXT NOT NULL,
          remote_id TEXT,
          account_id TEXT
        )''')
      ..execute(_accountIndex)
      ..execute('''
        CREATE TABLE members (
          id TEXT PRIMARY KEY,
          household_id TEXT NOT NULL
            REFERENCES household(id) ON DELETE CASCADE,
          name TEXT NOT NULL,
          email TEXT NOT NULL,
          phone TEXT NOT NULL DEFAULT '',
          role TEXT NOT NULL CHECK (role IN ('owner', 'admin', 'member')),
          avatar_asset TEXT NOT NULL,
          is_pending INTEGER NOT NULL DEFAULT 0,
          invite_code TEXT UNIQUE,
          remote_user_id TEXT
        )''')
      ..execute('''
        CREATE TABLE bills (
          id TEXT PRIMARY KEY,
          household_id TEXT NOT NULL
            REFERENCES household(id) ON DELETE CASCADE,
          service TEXT NOT NULL,
          title TEXT NOT NULL,
          provider TEXT NOT NULL DEFAULT '',
          reference TEXT NOT NULL DEFAULT '',
          notes TEXT NOT NULL DEFAULT '',
          recurrence TEXT NOT NULL DEFAULT 'Monthly',
          amount INTEGER NOT NULL CHECK (amount > 0),
          due_date TEXT NOT NULL,
          responsible_id TEXT NOT NULL REFERENCES members(id),
          total_installments INTEGER,
          paid_installments INTEGER NOT NULL DEFAULT 0
        )''')
      ..execute('''
        CREATE TABLE payments (
          id TEXT PRIMARY KEY,
          bill_id TEXT NOT NULL REFERENCES bills(id) ON DELETE CASCADE,
          amount INTEGER NOT NULL CHECK (amount > 0),
          paid_on TEXT NOT NULL,
          for_due_date TEXT NOT NULL,
          paid_by_id TEXT NOT NULL REFERENCES members(id),
          note TEXT NOT NULL DEFAULT ''
        )''')
      ..execute('''
        CREATE TABLE tasks (
          id TEXT PRIMARY KEY,
          household_id TEXT NOT NULL
            REFERENCES household(id) ON DELETE CASCADE,
          title TEXT NOT NULL,
          due_date TEXT NOT NULL,
          assignee_id TEXT NOT NULL REFERENCES members(id),
          category TEXT NOT NULL DEFAULT 'Task'
            CHECK (category IN ('Task', 'Event', 'Purchase', 'Bill')),
          notes TEXT NOT NULL DEFAULT '',
          is_done INTEGER NOT NULL DEFAULT 0,
          completed_on TEXT
        )''')
      ..execute('''
        CREATE TABLE settings (
          key TEXT PRIMARY KEY,
          value TEXT
        )''')
      ..execute('''
        CREATE TABLE holidays_cache (
          country TEXT NOT NULL,
          date TEXT NOT NULL,
          name TEXT NOT NULL,
          local_name TEXT NOT NULL,
          PRIMARY KEY (country, date)
        )''')
      ..execute('CREATE INDEX idx_bills_due_date ON bills(due_date)')
      ..execute('CREATE INDEX idx_payments_bill_id ON payments(bill_id)')
      ..execute('CREATE INDEX idx_tasks_due_date ON tasks(due_date)')
      ..execute('CREATE INDEX idx_tasks_assignee_id ON tasks(assignee_id)');
    await batch.commit(noResult: true);
  }

  static Future<void> _insertSeed(Database db, DateTime day) async {
    const h = SeedData.householdId;
    final batch = db.batch()
      ..insert('household', {'id': h, 'name': SeedData.householdName});
    for (final m in SeedData.members()) {
      batch.insert('members', m.toMap(householdId: h));
    }
    for (final b in SeedData.billsOn(day)) {
      batch.insert('bills', b.toMap(householdId: h));
    }
    for (final pay in SeedData.paymentsOn(day)) {
      batch.insert('payments', pay.toMap());
    }
    for (final t in SeedData.tasksOn(day)) {
      batch.insert('tasks', t.toMap(householdId: h));
    }
    await batch.commit(noResult: true);
  }
}
