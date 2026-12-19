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
/// Version 3 adds `account_types`, version 4 `people` and `debt_entries`,
/// version 5 the Shop's tables, version 6 the Savings Goal's, version 7
/// the Committee's, version 8 Bills and Subscriptions', version 9 Group
/// Expenses', version 10 Rent and Tenants', version 11 Fee Collection's,
/// version 12 Staff and Salary's, version 13 Project's. Later versions only
/// ever add tables.
class AppDatabase {
  static const fileName = 'cash_flow.db';
  static const version = 13;

  /// The tables every cloud project has (migrations 0001 to 0008).
  static const baseTables = ['accounts', 'account_members', 'entries', 'entry_changes'];

  /// The tables copied to the cloud, parents first. Each one after
  /// [baseTables] comes with a migration that may not have been run yet.
  static const syncedTables = [
    ...baseTables,
    'account_types',
    'people',
    'debt_entries',
    ...shopTables,
    ...savingsTables,
    ...committeeTables,
    ...billsTables,
    ...groupTables,
    ...rentTables,
    ...feeTables,
    ...staffTables,
    ...projectTables,
  ];

  /// Parents first, as [syncedTables] needs.
  static const shopTables = [
    'shop_settings',
    'shop_categories',
    'shop_products',
    'shop_purchases',
    'shop_sales',
    'shop_sale_lines',
    'shop_stock_moves',
    'shop_payments',
    'shop_shifts',
  ];

  /// Parents first, as [syncedTables] needs.
  static const savingsTables = ['savings_goals', 'savings_entries'];

  /// Parents first, as [syncedTables] needs.
  static const committeeTables = [
    'committees',
    'committee_shares',
    'committee_draws',
    'committee_payments',
    'committee_payouts',
  ];

  /// Parents first, as [syncedTables] needs.
  static const billsTables = ['bills', 'bill_payments'];

  /// Parents first, as [syncedTables] needs.
  static const groupTables = [
    'group_members',
    'group_expenses',
    'group_expense_payers',
    'group_expense_shares',
    'group_settlements',
  ];

  /// Parents first, as [syncedTables] needs.
  static const rentTables = ['rent_units', 'rent_tenancies', 'rent_changes', 'rent_payments', 'rent_costs'];

  /// Parents first, as [syncedTables] needs.
  static const feeTables = ['fee_groups', 'fee_members', 'fee_changes', 'fee_charges', 'fee_payments'];

  /// Parents first, as [syncedTables] needs.
  static const staffTables = ['staff_settings', 'staff_members', 'staff_changes', 'staff_adjustments', 'staff_payments'];

  /// Parents first, as [syncedTables] needs.
  static const projectTables = ['projects', 'project_headings', 'project_price_changes', 'project_costs', 'project_receipts'];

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
          await _createShop(db);
          await _createSavings(db);
          await _createCommittee(db);
          await _createBills(db);
          await _createGroup(db);
          await _createRent(db);
          await _createFees(db);
          await _createStaff(db);
          await _createProject(db);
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
          if (from < 5) await _createShop(db);
          if (from < 6) await _createSavings(db);
          if (from < 7) await _createCommittee(db);
          if (from < 8) await _createBills(db);
          if (from < 9) await _createGroup(db);
          if (from < 10) await _createRent(db);
          if (from < 11) await _createFees(db);
          if (from < 12) await _createStaff(db);
          if (from < 13) await _createProject(db);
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

  /// A Shop. Stock is never stored as one number: it is the sum of
  /// `shop_stock_moves` less the lines of sales not undone, so sales made
  /// on two devices at once both count. A sale line copies the name, price
  /// and cost at the time of sale. Money paid or received also writes an
  /// ordinary line in `entries`, whose id is kept here as `entry_id`.
  /// `shop_settings` has one row per shop whose id is the account's id, so
  /// two devices saving it at once write the same row.
  static Future<void> _createShop(Database db) async {
    const account = 'account_id TEXT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE';
    const stamps = 'created_at TEXT NOT NULL, updated_at TEXT NOT NULL, deleted_at TEXT';
    const tables = {
      'shop_settings': "address TEXT NOT NULL DEFAULT '', phone TEXT NOT NULL DEFAULT '', footer TEXT NOT NULL DEFAULT ''",
      'shop_categories': 'name TEXT NOT NULL, color INTEGER NOT NULL, sort_order INTEGER NOT NULL DEFAULT 0',
      'shop_products':
          "category_id TEXT, name TEXT NOT NULL, barcode TEXT NOT NULL DEFAULT '', unit TEXT NOT NULL DEFAULT 'piece', "
          'price REAL NOT NULL DEFAULT 0, cost REAL NOT NULL DEFAULT 0, wholesale REAL NOT NULL DEFAULT 0, '
          'min_stock REAL NOT NULL DEFAULT 0, photo TEXT',
      'shop_purchases':
          "supplier_id TEXT, total REAL NOT NULL, paid REAL NOT NULL DEFAULT 0, method TEXT NOT NULL DEFAULT 'cash', "
          "note TEXT NOT NULL DEFAULT '', entry_id TEXT, occurred_at TEXT NOT NULL, created_by TEXT NOT NULL",
      'shop_sales':
          'number INTEGER NOT NULL, customer_id TEXT, subtotal REAL NOT NULL, discount REAL NOT NULL DEFAULT 0, '
          "total REAL NOT NULL, paid REAL NOT NULL, received REAL NOT NULL DEFAULT 0, method TEXT NOT NULL DEFAULT 'cash', "
          "due_on TEXT, note TEXT NOT NULL DEFAULT '', entry_id TEXT, occurred_at TEXT NOT NULL, created_by TEXT NOT NULL",
      'shop_sale_lines':
          "sale_id TEXT NOT NULL, product_id TEXT, category_id TEXT, name TEXT NOT NULL, unit TEXT NOT NULL DEFAULT 'piece', "
          'quantity REAL NOT NULL, price REAL NOT NULL, cost REAL NOT NULL DEFAULT 0',
      'shop_stock_moves':
          'product_id TEXT NOT NULL, '
          "kind TEXT NOT NULL CHECK (kind IN ('opening', 'restock', 'correction', 'return')), "
          'quantity REAL NOT NULL, cost REAL NOT NULL DEFAULT 0, purchase_id TEXT, sale_id TEXT, line_id TEXT, '
          "refund REAL NOT NULL DEFAULT 0, credited REAL NOT NULL DEFAULT 0, entry_id TEXT, reason TEXT NOT NULL DEFAULT '', expiry_on TEXT, "
          'occurred_at TEXT NOT NULL, created_by TEXT NOT NULL',
      'shop_payments':
          "person_id TEXT NOT NULL, type TEXT NOT NULL CHECK (type IN ('in', 'out')), method TEXT NOT NULL DEFAULT 'cash', "
          "amount REAL NOT NULL CHECK (amount > 0), note TEXT NOT NULL DEFAULT '', entry_id TEXT, "
          'occurred_at TEXT NOT NULL, created_by TEXT NOT NULL',
      'shop_shifts':
          'opened_at TEXT NOT NULL, opening REAL NOT NULL DEFAULT 0, closed_at TEXT, counted REAL, expected REAL, '
          "note TEXT NOT NULL DEFAULT '', created_by TEXT NOT NULL",
    };
    final batch = db.batch();
    for (final t in shopTables) {
      batch.execute('CREATE TABLE $t (id TEXT PRIMARY KEY, $account, ${tables[t]}, $stamps)');
      batch.execute('CREATE INDEX idx_${t}_account ON $t(account_id)');
      _outboxTriggers(batch, t);
    }
    batch.execute('CREATE INDEX idx_shop_sales_time ON shop_sales(account_id, occurred_at)');
    batch.execute('CREATE INDEX idx_shop_sale_lines_sale ON shop_sale_lines(sale_id)');
    batch.execute('CREATE INDEX idx_shop_stock_moves_product ON shop_stock_moves(product_id)');
    await batch.commit(noResult: true);
  }

  /// A Savings Goal: its goals, and money added to or taken out of each.
  /// `target_on` and the reminder's day are calendar days, so they read the
  /// same in every time zone. `remind` is '', 'weekly' or 'monthly', with no
  /// check, so a kind added later by a newer app still syncs here.
  static Future<void> _createSavings(Database db) async {
    final batch = db.batch();
    batch.execute('''
      CREATE TABLE savings_goals (
        id TEXT PRIMARY KEY,
        account_id TEXT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
        name TEXT NOT NULL,
        target REAL NOT NULL CHECK (target > 0),
        target_on TEXT,
        icon TEXT NOT NULL DEFAULT 'savings',
        color INTEGER NOT NULL,
        remind TEXT NOT NULL DEFAULT '',
        remind_day INTEGER NOT NULL DEFAULT 1,
        sort_order INTEGER NOT NULL DEFAULT 0,
        finished_at TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        deleted_at TEXT
      )''');
    batch.execute('CREATE INDEX idx_savings_goals_account ON savings_goals(account_id)');
    batch.execute('''
      CREATE TABLE savings_entries (
        id TEXT PRIMARY KEY,
        account_id TEXT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
        goal_id TEXT NOT NULL,
        kind TEXT NOT NULL CHECK (kind IN ('add', 'withdraw')),
        amount REAL NOT NULL CHECK (amount > 0),
        note TEXT NOT NULL DEFAULT '',
        occurred_at TEXT NOT NULL,
        created_by TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        deleted_at TEXT
      )''');
    batch.execute('CREATE INDEX idx_savings_entries_account ON savings_entries(account_id)');
    batch.execute('CREATE INDEX idx_savings_entries_goal ON savings_entries(goal_id, occurred_at)');
    _outboxTriggers(batch, 'savings_goals');
    _outboxTriggers(batch, 'savings_entries');
    await batch.commit(noResult: true);
  }

  /// A Committee: everyone pays each round and one share takes the pot.
  /// `committees` has one row per account whose id is the account's id, so
  /// two devices setting it up at once write the same row. A share's
  /// `position` is the round it takes the pot in, empty until drawn. A
  /// payout's id comes from the account and the round, so a round is paid
  /// out once even from two devices. `every`, `order_by` and the like have
  /// no check, so a kind added later by a newer app still syncs here.
  static Future<void> _createCommittee(Database db) async {
    const account = 'account_id TEXT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE';
    const stamps = 'created_at TEXT NOT NULL, updated_at TEXT NOT NULL, deleted_at TEXT';
    const tables = {
      'committees':
          "amount REAL NOT NULL CHECK (amount > 0), every TEXT NOT NULL DEFAULT 'monthly', "
          "every_days INTEGER NOT NULL DEFAULT 30 CHECK (every_days > 0), start_on TEXT NOT NULL, order_by TEXT NOT NULL DEFAULT 'hand'",
      'committee_shares': 'person_id TEXT NOT NULL, position INTEGER, sort_order INTEGER NOT NULL DEFAULT 0',
      'committee_draws':
          'round INTEGER NOT NULL, share_id TEXT NOT NULL, redraw INTEGER NOT NULL DEFAULT 0, '
          'drawn_at TEXT NOT NULL, created_by TEXT NOT NULL',
      'committee_payments':
          'share_id TEXT NOT NULL, round INTEGER NOT NULL, amount REAL NOT NULL CHECK (amount > 0), '
          'occurred_at TEXT NOT NULL, created_by TEXT NOT NULL',
      'committee_payouts':
          'round INTEGER NOT NULL, share_id TEXT NOT NULL, amount REAL NOT NULL DEFAULT 0, '
          'occurred_at TEXT NOT NULL, created_by TEXT NOT NULL',
    };
    final batch = db.batch();
    for (final t in committeeTables) {
      batch.execute('CREATE TABLE $t (id TEXT PRIMARY KEY, $account, ${tables[t]}, $stamps)');
      batch.execute('CREATE INDEX idx_${t}_account ON $t(account_id)');
      _outboxTriggers(batch, t);
    }
    await batch.commit(noResult: true);
  }

  /// Bills and Subscriptions. A bill's due days come from `starts_on`, the
  /// first due day of its schedule, and `due_day`, the day of the month it
  /// falls on (31 is the last day of a shorter month), so a schedule never
  /// drifts. Changing the schedule moves `starts_on` past what is paid. A
  /// payment names the due day it settles (`period`), paid or skipped, and
  /// keeps the id of the Cash Out line it wrote in a cash book, if any.
  /// `every` has no check, so a rule added later by a newer app still syncs.
  static Future<void> _createBills(Database db) async {
    const account = 'account_id TEXT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE';
    const stamps = 'created_at TEXT NOT NULL, updated_at TEXT NOT NULL, deleted_at TEXT';
    const tables = {
      'bills':
          'name TEXT NOT NULL, amount REAL NOT NULL DEFAULT 0 CHECK (amount >= 0), varies INTEGER NOT NULL DEFAULT 0, '
          "every TEXT NOT NULL DEFAULT 'monthly', every_n INTEGER NOT NULL DEFAULT 1 CHECK (every_n > 0), "
          'starts_on TEXT NOT NULL, due_day INTEGER NOT NULL DEFAULT 1, remind_days INTEGER NOT NULL DEFAULT 3, '
          "category TEXT NOT NULL DEFAULT '', note TEXT NOT NULL DEFAULT '', paused_on TEXT, ended_on TEXT",
      'bill_payments':
          "bill_id TEXT NOT NULL, kind TEXT NOT NULL DEFAULT 'paid' CHECK (kind IN ('paid', 'skipped')), "
          'period TEXT NOT NULL, amount REAL NOT NULL DEFAULT 0 CHECK (amount >= 0), occurred_at TEXT NOT NULL, '
          "note TEXT NOT NULL DEFAULT '', entry_id TEXT, created_by TEXT NOT NULL",
    };
    final batch = db.batch();
    for (final t in billsTables) {
      batch.execute('CREATE TABLE $t (id TEXT PRIMARY KEY, $account, ${tables[t]}, $stamps)');
      batch.execute('CREATE INDEX idx_${t}_account ON $t(account_id)');
      _outboxTriggers(batch, t);
    }
    batch.execute('CREATE INDEX idx_bill_payments_bill ON bill_payments(bill_id, period)');
    await batch.commit(noResult: true);
  }

  /// Group Expenses. The people are rows of `people`; `group_members` has
  /// one row per person whose id is the person's id, with the user it is
  /// (who sees the group from that side) and the day they left. An
  /// expense's payers and shares carry the `rev` of the expense they belong
  /// to: an edit writes a new set under a new rev, so two devices editing
  /// one expense offline never mix their parts. A share keeps the shares
  /// or percentage typed (`weight`), so the form opens as it was saved.
  /// `split` has no check, so a way added later by a newer app still syncs.
  static Future<void> _createGroup(Database db) async {
    const account = 'account_id TEXT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE';
    const stamps = 'created_at TEXT NOT NULL, updated_at TEXT NOT NULL, deleted_at TEXT';
    const tables = {
      'group_members': 'person_id TEXT NOT NULL, user_id TEXT, left_on TEXT, sort_order INTEGER NOT NULL DEFAULT 0',
      'group_expenses':
          "what TEXT NOT NULL, amount REAL NOT NULL CHECK (amount > 0), split TEXT NOT NULL DEFAULT 'equal', "
          "rev TEXT NOT NULL, note TEXT NOT NULL DEFAULT '', photo TEXT, occurred_at TEXT NOT NULL, created_by TEXT NOT NULL",
      'group_expense_payers':
          'expense_id TEXT NOT NULL, rev TEXT NOT NULL, person_id TEXT NOT NULL, amount REAL NOT NULL CHECK (amount > 0)',
      'group_expense_shares':
          'expense_id TEXT NOT NULL, rev TEXT NOT NULL, person_id TEXT NOT NULL, '
          'amount REAL NOT NULL CHECK (amount >= 0), weight REAL',
      'group_settlements':
          'from_person TEXT NOT NULL, to_person TEXT NOT NULL, amount REAL NOT NULL CHECK (amount > 0), '
          "note TEXT NOT NULL DEFAULT '', occurred_at TEXT NOT NULL, created_by TEXT NOT NULL",
    };
    final batch = db.batch();
    for (final t in groupTables) {
      batch.execute('CREATE TABLE $t (id TEXT PRIMARY KEY, $account, ${tables[t]}, $stamps)');
      batch.execute('CREATE INDEX idx_${t}_account ON $t(account_id)');
      _outboxTriggers(batch, t);
    }
    batch.execute('CREATE INDEX idx_group_expense_payers_expense ON group_expense_payers(expense_id)');
    batch.execute('CREATE INDEX idx_group_expense_shares_expense ON group_expense_shares(expense_id)');
    await batch.commit(noResult: true);
  }

  /// Rent and Tenants. A tenancy is one tenant (a row of `people`) in one
  /// unit, from `start_on` to `end_on` (the day they left; they owe the
  /// whole of that month). What each month is due is worked out from
  /// `rent` and `rent_changes` (a new amount from `from_month`, the first
  /// day of a month), and payments are never tied to a month: they pay off
  /// the oldest month first, so two devices collecting offline both count.
  /// `advance_back` is '' while the advance is held, then 'returned' or
  /// 'kept', with no check, so a word added later still syncs.
  static Future<void> _createRent(Database db) async {
    const account = 'account_id TEXT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE';
    const stamps = 'created_at TEXT NOT NULL, updated_at TEXT NOT NULL, deleted_at TEXT';
    const tables = {
      'rent_units': "name TEXT NOT NULL, address TEXT NOT NULL DEFAULT '', sort_order INTEGER NOT NULL DEFAULT 0",
      'rent_tenancies':
          'unit_id TEXT NOT NULL, person_id TEXT NOT NULL, rent REAL NOT NULL CHECK (rent >= 0), '
          'due_day INTEGER NOT NULL DEFAULT 1, advance REAL NOT NULL DEFAULT 0 CHECK (advance >= 0), '
          "start_on TEXT NOT NULL, end_on TEXT, advance_back TEXT NOT NULL DEFAULT '', note TEXT NOT NULL DEFAULT ''",
      'rent_changes': 'tenancy_id TEXT NOT NULL, amount REAL NOT NULL CHECK (amount >= 0), from_month TEXT NOT NULL',
      'rent_payments':
          'tenancy_id TEXT NOT NULL, amount REAL NOT NULL CHECK (amount > 0), occurred_at TEXT NOT NULL, '
          "note TEXT NOT NULL DEFAULT '', created_by TEXT NOT NULL",
      'rent_costs':
          'unit_id TEXT NOT NULL, what TEXT NOT NULL, amount REAL NOT NULL CHECK (amount > 0), '
          'occurred_at TEXT NOT NULL, created_by TEXT NOT NULL',
    };
    final batch = db.batch();
    for (final t in rentTables) {
      batch.execute('CREATE TABLE $t (id TEXT PRIMARY KEY, $account, ${tables[t]}, $stamps)');
      batch.execute('CREATE INDEX idx_${t}_account ON $t(account_id)');
      _outboxTriggers(batch, t);
    }
    batch.execute('CREATE INDEX idx_rent_payments_tenancy ON rent_payments(tenancy_id, occurred_at)');
    await batch.commit(noResult: true);
  }

  /// Fee Collection. A member is one person (a row of `people`) in one
  /// group from `joined_on` to `left_on` (they owe the whole of that month
  /// and nothing after). `fee` is null while they pay the group's fee. What
  /// each month is due comes from the group's fee and `fee_changes`: a
  /// group's new fee from `from_month` (no `member_id`), or for one member a
  /// fee of their own, the group's fee again (no `amount`), or a move to
  /// another group (`group_id`). A group's `due_day` of 0 is the day each
  /// member joined. Payments name no month: they pay off the oldest month
  /// first. A payment with `charge_id` pays that one-time charge instead;
  /// the rows written together share `receipt_id`, the receipt they print on.
  static Future<void> _createFees(Database db) async {
    const account = 'account_id TEXT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE';
    const stamps = 'created_at TEXT NOT NULL, updated_at TEXT NOT NULL, deleted_at TEXT';
    const tables = {
      'fee_groups':
          'name TEXT NOT NULL, fee REAL NOT NULL DEFAULT 0 CHECK (fee >= 0), due_day INTEGER NOT NULL DEFAULT 10, '
          'sort_order INTEGER NOT NULL DEFAULT 0',
      'fee_members':
          'person_id TEXT NOT NULL, group_id TEXT NOT NULL, fee REAL CHECK (fee >= 0), joined_on TEXT NOT NULL, '
          "left_on TEXT, note TEXT NOT NULL DEFAULT ''",
      'fee_changes': 'member_id TEXT, group_id TEXT, amount REAL CHECK (amount >= 0), from_month TEXT NOT NULL',
      'fee_charges':
          'member_id TEXT NOT NULL, what TEXT NOT NULL, amount REAL NOT NULL CHECK (amount > 0), due_on TEXT NOT NULL, '
          'created_by TEXT NOT NULL',
      'fee_payments':
          'member_id TEXT NOT NULL, charge_id TEXT, receipt_id TEXT NOT NULL, amount REAL NOT NULL CHECK (amount > 0), '
          "occurred_at TEXT NOT NULL, note TEXT NOT NULL DEFAULT '', created_by TEXT NOT NULL",
    };
    final batch = db.batch();
    for (final t in feeTables) {
      batch.execute('CREATE TABLE $t (id TEXT PRIMARY KEY, $account, ${tables[t]}, $stamps)');
      batch.execute('CREATE INDEX idx_${t}_account ON $t(account_id)');
      _outboxTriggers(batch, t);
    }
    batch.execute('CREATE INDEX idx_fee_payments_member ON fee_payments(member_id, occurred_at)');
    await batch.commit(noResult: true);
  }

  /// Staff and Salary. An employee is one person (a row of `people`) from
  /// `joined_on` to `left_on`, paid `salary` a month or, with `per` 'day',
  /// that much for each day worked. Pay is counted from the month they
  /// joined, or from `pay_from` (the first day of a later month) for
  /// someone who worked there before the account was kept. `staff_changes` give a new salary from
  /// `from_month` (the first day of a month). An adjustment counts in its
  /// `month`: an advance (taken off pay, `per_month` at a time from that
  /// month, or all of it with none), a deduction, a bonus, days absent or,
  /// for daily wages, days worked (`days`). A payment names the month it
  /// pays; what is left of a month carries into the next. An advance or
  /// payment keeps the id of the Cash Out line it wrote, if any.
  /// `staff_settings` has one row per account whose id is the account's id:
  /// `pay_day` 0 is the last day of the month, 1 to 28 that day of the next.
  /// `per` and `kind` have no check, so a word added later still syncs.
  static Future<void> _createStaff(Database db) async {
    const account = 'account_id TEXT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE';
    const stamps = 'created_at TEXT NOT NULL, updated_at TEXT NOT NULL, deleted_at TEXT';
    const tables = {
      'staff_settings': 'pay_day INTEGER NOT NULL DEFAULT 0',
      'staff_members':
          "person_id TEXT NOT NULL, role TEXT NOT NULL DEFAULT '', per TEXT NOT NULL DEFAULT 'month', "
          "salary REAL NOT NULL DEFAULT 0 CHECK (salary >= 0), joined_on TEXT NOT NULL, pay_from TEXT, left_on TEXT, "
          "note TEXT NOT NULL DEFAULT ''",
      'staff_changes': 'member_id TEXT NOT NULL, salary REAL NOT NULL CHECK (salary >= 0), from_month TEXT NOT NULL',
      'staff_adjustments':
          'member_id TEXT NOT NULL, kind TEXT NOT NULL, month TEXT NOT NULL, '
          'amount REAL NOT NULL DEFAULT 0 CHECK (amount >= 0), days REAL NOT NULL DEFAULT 0 CHECK (days >= 0), '
          "per_month REAL CHECK (per_month > 0), reason TEXT NOT NULL DEFAULT '', occurred_at TEXT NOT NULL, "
          'entry_id TEXT, created_by TEXT NOT NULL',
      'staff_payments':
          'member_id TEXT NOT NULL, month TEXT NOT NULL, amount REAL NOT NULL CHECK (amount > 0), occurred_at TEXT NOT NULL, '
          "note TEXT NOT NULL DEFAULT '', entry_id TEXT, created_by TEXT NOT NULL",
    };
    final batch = db.batch();
    for (final t in staffTables) {
      batch.execute('CREATE TABLE $t (id TEXT PRIMARY KEY, $account, ${tables[t]}, $stamps)');
      batch.execute('CREATE INDEX idx_${t}_account ON $t(account_id)');
      _outboxTriggers(batch, t);
    }
    batch.execute('CREATE INDEX idx_staff_adjustments_member ON staff_adjustments(member_id, month)');
    batch.execute('CREATE INDEX idx_staff_payments_member ON staff_payments(member_id, month)');
    await batch.commit(noResult: true);
  }

  /// Project: one job per account. `projects` has one row whose id is the
  /// account's id, so two devices setting it up write the same row; the
  /// client is a row of `people`. The agreed price is `price` plus every
  /// `project_price_changes` amount (above zero for extra work, below for
  /// work taken off), so changes made on two devices both count. A cost
  /// counts under its heading; one whose heading is gone counts under none.
  /// While `finished_on` is set nothing is added or changed.
  static Future<void> _createProject(Database db) async {
    const account = 'account_id TEXT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE';
    const stamps = 'created_at TEXT NOT NULL, updated_at TEXT NOT NULL, deleted_at TEXT';
    const tables = {
      'projects':
          'client_id TEXT, price REAL NOT NULL DEFAULT 0 CHECK (price >= 0), start_on TEXT NOT NULL, end_on TEXT, '
          'finished_on TEXT',
      'project_headings':
          'name TEXT NOT NULL, planned REAL NOT NULL DEFAULT 0 CHECK (planned >= 0), sort_order INTEGER NOT NULL DEFAULT 0',
      'project_price_changes':
          "amount REAL NOT NULL CHECK (amount <> 0), reason TEXT NOT NULL DEFAULT '', occurred_at TEXT NOT NULL, created_by TEXT NOT NULL",
      'project_costs':
          'heading_id TEXT, amount REAL NOT NULL CHECK (amount > 0), occurred_at TEXT NOT NULL, '
          "note TEXT NOT NULL DEFAULT '', photo TEXT, created_by TEXT NOT NULL",
      'project_receipts':
          "amount REAL NOT NULL CHECK (amount > 0), occurred_at TEXT NOT NULL, note TEXT NOT NULL DEFAULT '', "
          'created_by TEXT NOT NULL',
    };
    final batch = db.batch();
    for (final t in projectTables) {
      batch.execute('CREATE TABLE $t (id TEXT PRIMARY KEY, $account, ${tables[t]}, $stamps)');
      batch.execute('CREATE INDEX idx_${t}_account ON $t(account_id)');
      _outboxTriggers(batch, t);
    }
    await batch.commit(noResult: true);
  }
}
