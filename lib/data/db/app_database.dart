import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'db_factory_io.dart' if (dart.library.js_interop) 'db_factory_web.dart';

/// The local SQLite store.
///
/// The tables mirror the Supabase schema in `supabase/migrations`, column
/// for column: text UUID ids, UTC ISO timestamps, soft deletes and a
/// version number. That keeps the door open for an offline-first sync layer
/// (PowerSync, which speaks SQLite on the device and Postgres on Supabase)
/// without reshaping data later.
///
/// Version 2 adds the sync outbox: triggers note every insert, update and
/// delete in [syncedTables], so changes made offline (or before signing
/// in) upload once there is a connection. Rows arriving from the cloud are
/// written while `sync_meta` holds an `applying` row, which the triggers
/// skip, so downloads are not sent straight back up.
///
/// Version 3 adds `account_types`, version 4 `people` and `debt_entries`.
/// Later versions only ever add tables.
class AppDatabase {
  static const fileName = 'cash_flow.db';
  static const version = 4;

  /// The tables every cloud project has (migrations 0001 to 0008).
  static const baseTables = ['accounts', 'account_members', 'entries', 'entry_changes'];

  /// The tables copied to the cloud, parents first. Each one after
  /// [baseTables] comes with a migration that may not have been run yet.
  static const syncedTables = [...baseTables, 'account_types', 'people', 'debt_entries'];

  static Future<Database> open() async {
    final (factory, path) = await openFactory(fileName);
    return openWith(factory, path);
  }

  static Future<Database> openWith(DatabaseFactory factory, String path) {
    return factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: version,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (db, _) async {
          await _create(db);
          await _createSync(db);
          await _createAccountTypes(db);
          await _createDebts(db);
        },
        onUpgrade: (db, from, _) async {
          if (from < 2) {
            await _createSync(db);
            // Everything written before the outbox existed still has to
            // reach the cloud on the first sign-in.
            for (final t in baseTables) {
              await db.execute(
                "INSERT OR REPLACE INTO sync_outbox (tbl, row_id, op) SELECT '$t', id, 'upsert' FROM $t",
              );
            }
          }
          if (from < 3) await _createAccountTypes(db);
          if (from < 4) await _createDebts(db);
        },
      ),
    );
  }

  static Future<void> _create(Database db) async {
    final batch = db.batch();
    batch.execute('''
      CREATE TABLE accounts (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT NOT NULL DEFAULT '',
        owner_id TEXT NOT NULL,
        role TEXT NOT NULL DEFAULT 'owner',
        is_shared INTEGER NOT NULL DEFAULT 0,
        sort_order INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        deleted_at TEXT
      )''');
    batch.execute('''
      CREATE TABLE entries (
        id TEXT PRIMARY KEY,
        account_id TEXT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
        type TEXT NOT NULL CHECK (type IN ('in', 'out')),
        amount REAL NOT NULL CHECK (amount >= 0),
        note TEXT NOT NULL DEFAULT '',
        occurred_at TEXT NOT NULL,
        attachment TEXT,
        transfer_id TEXT,
        created_by TEXT NOT NULL,
        updated_by TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        deleted_at TEXT,
        version INTEGER NOT NULL DEFAULT 1
      )''');
    batch.execute(
      'CREATE INDEX idx_entries_account ON entries(account_id, occurred_at)',
    );
    batch.execute('CREATE INDEX idx_entries_transfer ON entries(transfer_id)');
    batch.execute('''
      CREATE TABLE entry_changes (
        id TEXT PRIMARY KEY,
        account_id TEXT NOT NULL,
        entry_id TEXT NOT NULL,
        action TEXT NOT NULL,
        old_data TEXT,
        new_data TEXT,
        changed_by TEXT NOT NULL,
        changed_by_name TEXT NOT NULL DEFAULT '',
        changed_at TEXT NOT NULL
      )''');
    batch.execute(
      'CREATE INDEX idx_changes_entry ON entry_changes(entry_id, changed_at)',
    );
    batch.execute(
      'CREATE INDEX idx_changes_account ON entry_changes(account_id, changed_at)',
    );
    batch.execute('''
      CREATE TABLE account_members (
        id TEXT PRIMARY KEY,
        account_id TEXT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
        user_id TEXT NOT NULL,
        display_name TEXT NOT NULL DEFAULT '',
        email TEXT NOT NULL DEFAULT '',
        phone TEXT NOT NULL DEFAULT '',
        role TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'active',
        joined_at TEXT NOT NULL,
        UNIQUE (account_id, user_id)
      )''');
    await batch.commit(noResult: true);
  }

  static Future<void> _createSync(Database db) async {
    final batch = db.batch();
    batch.execute('''
      CREATE TABLE sync_outbox (
        seq INTEGER PRIMARY KEY AUTOINCREMENT,
        tbl TEXT NOT NULL,
        row_id TEXT NOT NULL,
        op TEXT NOT NULL,
        UNIQUE (tbl, row_id)
      )''');
    batch.execute('''
      CREATE TABLE sync_meta (
        key TEXT PRIMARY KEY,
        value TEXT
      )''');
    for (final t in baseTables) {
      _outboxTriggers(batch, t);
    }
    await batch.commit(noResult: true);
  }

  static void _outboxTriggers(Batch batch, String table) {
    const local = "NOT EXISTS (SELECT 1 FROM sync_meta WHERE key = 'applying')";
    for (final (event, row, op) in [
      ('INSERT', 'NEW', 'upsert'),
      ('UPDATE', 'NEW', 'upsert'),
      ('DELETE', 'OLD', 'delete'),
    ]) {
      batch.execute('''
        CREATE TRIGGER sync_${table}_${event.toLowerCase()} AFTER $event ON $table
        WHEN $local
        BEGIN
          INSERT OR REPLACE INTO sync_outbox (tbl, row_id, op) VALUES ('$table', $row.id, '$op');
        END''');
    }
  }

  /// An account with no row here is an Expense Tracker, so every account
  /// made before this table existed keeps its meaning with nothing written.
  static Future<void> _createAccountTypes(Database db) async {
    final batch = db.batch();
    batch.execute('''
      CREATE TABLE account_types (
        id TEXT PRIMARY KEY,
        account_id TEXT NOT NULL UNIQUE REFERENCES accounts(id) ON DELETE CASCADE,
        type TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        deleted_at TEXT
      )''');
    _outboxTriggers(batch, 'account_types');
    await batch.commit(noResult: true);
  }

  /// The people of an account (reused by later account types) and the
  /// money given to, taken from and settled with them in a Debt Tracker.
  /// `type` is the way the money moved, as in `entries`: give is out, take
  /// is in, and a settle goes whichever way the money came back. `due_on`
  /// is a calendar day, so it reads the same in every time zone.
  static Future<void> _createDebts(Database db) async {
    final batch = db.batch();
    batch.execute('''
      CREATE TABLE people (
        id TEXT PRIMARY KEY,
        account_id TEXT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
        name TEXT NOT NULL,
        phone TEXT NOT NULL DEFAULT '',
        email TEXT NOT NULL DEFAULT '',
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        deleted_at TEXT
      )''');
    batch.execute('CREATE INDEX idx_people_account ON people(account_id)');
    batch.execute('''
      CREATE TABLE debt_entries (
        id TEXT PRIMARY KEY,
        account_id TEXT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
        person_id TEXT NOT NULL,
        kind TEXT NOT NULL CHECK (kind IN ('give', 'take', 'settle')),
        type TEXT NOT NULL CHECK (type IN ('in', 'out')),
        amount REAL NOT NULL CHECK (amount > 0),
        note TEXT NOT NULL DEFAULT '',
        occurred_at TEXT NOT NULL,
        due_on TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        deleted_at TEXT
      )''');
    batch.execute('CREATE INDEX idx_debt_entries_person ON debt_entries(person_id, occurred_at)');
    batch.execute('CREATE INDEX idx_debt_entries_account ON debt_entries(account_id)');
    _outboxTriggers(batch, 'people');
    _outboxTriggers(batch, 'debt_entries');
    await batch.commit(noResult: true);
  }
}
