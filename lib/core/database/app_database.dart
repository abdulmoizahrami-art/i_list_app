import 'package:drift/drift.dart';
import 'package:ilist/core/database/daos/shopping_item_dao.dart';
import 'package:ilist/core/database/daos/shopping_list_dao.dart';
import 'package:ilist/core/database/daos/wallet_transaction_dao.dart';
import 'package:ilist/core/database/tables/shopping_items.dart';
import 'package:ilist/core/database/tables/shopping_lists.dart';
import 'package:ilist/core/database/tables/wallet_currencies.dart';
import 'package:ilist/core/database/tables/wallet_transactions.dart';
import 'package:ilist/core/utils/app_log.dart';

import 'connection/connection.dart' as connection;

part 'app_database.g.dart';

@DriftDatabase(
  tables: [ShoppingLists, ShoppingItems, WalletTransactions, WalletCurrencies],
  daos: [ShoppingListDao, ShoppingItemDao, WalletTransactionDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(connection.openConnection());

  AppDatabase.forExecutor(super.executor);

  factory AppDatabase.memory() {
    return AppDatabase.forExecutor(connection.memoryConnection());
  }

  @override
  int get schemaVersion => 9;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        AppLog.info(AppLog.database, 'Creating schema v$schemaVersion');

        await m.createAll();
      },

      onUpgrade: (Migrator m, int from, int to) async {
        AppLog.info(AppLog.database, 'Migrating schema from $from to $to');

        // An existing empty file has user_version 0, so Drift skips onCreate
        // and calls onUpgrade(0, schemaVersion) instead.
        if (from < 1) {
          await m.createAll();
          return;
        }

        // Version 2: add budgetPul to shopping_lists.
        // Skip this after createAll(), or the column already exists.
        if (from < 2) {
          await m.addColumn(shoppingLists, shoppingLists.budgetPul);
        }

        if (from < 3) {
          await m.addColumn(shoppingLists, shoppingLists.type);
        }

        if (from < 4) {
          await customStatement(
            "UPDATE shopping_lists SET type = '' WHERE type = 'روزانه'",
          );
        }

        if (from < 5) {
          await m.createTable(walletTransactions);
          await _backfillShoppingExpenses();
        }

        if (from < 6) {
          // Version 5 created wallet_transactions before the currency column.
          // Fresh v5 tables created above already include currency.
          if (from >= 5) {
            await m.addColumn(walletTransactions, walletTransactions.currency);
          }
          await m.createTable(walletCurrencies);
          await _ensureDefaultCurrency();
        }

        if (from < 7) {
          if (from >= 6) {
            await m.addColumn(walletCurrencies, walletCurrencies.name);
            await m.addColumn(walletCurrencies, walletCurrencies.symbol);
          }
          await _backfillCurrencyDetails();
        }

        if (from < 8) {
          await m.addColumn(shoppingLists, shoppingLists.currency);
        }

        if (from < 9) {
          await m.addColumn(shoppingItems, shoppingItems.currency);
          await _backfillItemCurrencies();
        }
      },

      beforeOpen: (OpeningDetails details) async {
        await customStatement('PRAGMA foreign_keys = ON');

        await _ensureTables();
        await _ensureShoppingListSchema();
        await _ensureShoppingItemSchema();
        await _ensureWalletSchema();
        await _ensureDefaultCurrency();

        AppLog.info(
          AppLog.database,
          'Database ready (created: ${details.wasCreated})',
        );
      },
    );
  }

  /// Repairs leftover SQLite files that exist but never received CREATE TABLE.
  Future<void> _ensureTables() async {
    final rows = await customSelect(
      "SELECT name FROM sqlite_master "
      "WHERE type = 'table' AND name = 'shopping_lists'",
    ).get();

    if (rows.isEmpty) {
      AppLog.warn(
        AppLog.database,
        'shopping_lists table missing; creating schema',
      );
      await Migrator(this).createAll();
      return;
    }

    final walletRows = await customSelect(
      "SELECT name FROM sqlite_master "
      "WHERE type = 'table' AND name = 'wallet_transactions'",
    ).get();
    if (walletRows.isEmpty) {
      await Migrator(this).createTable(walletTransactions);
      await _backfillShoppingExpenses();
    }
  }

  Future<void> _ensureShoppingListSchema() async {
    final columns = await customSelect(
      'PRAGMA table_info(shopping_lists)',
    ).get();
    final hasCurrency = columns.any(
      (row) => row.read<String>('name') == 'currency',
    );
    if (!hasCurrency) {
      await Migrator(this).addColumn(shoppingLists, shoppingLists.currency);
    }
  }

  Future<void> _ensureShoppingItemSchema() async {
    final columns = await customSelect(
      'PRAGMA table_info(shopping_items)',
    ).get();
    final hasCurrency = columns.any(
      (row) => row.read<String>('name') == 'currency',
    );
    if (!hasCurrency) {
      await Migrator(this).addColumn(shoppingItems, shoppingItems.currency);
      await _backfillItemCurrencies();
    }
  }

  Future<void> _backfillItemCurrencies() async {
    await customStatement('''
UPDATE shopping_items
SET currency = COALESCE(
  (
    SELECT shopping_lists.currency
    FROM shopping_lists
    WHERE shopping_lists.id = shopping_items.list_id
  ),
  'AFN'
)
WHERE currency IS NULL OR currency = '' OR currency = 'AFN'
''');
    await customStatement('''
UPDATE wallet_transactions
SET currency = COALESCE(
  (
    SELECT shopping_items.currency
    FROM shopping_items
    WHERE shopping_items.id = wallet_transactions.shopping_item_id
  ),
  currency
)
WHERE shopping_item_id IS NOT NULL
''');
  }

  Future<void> _ensureWalletSchema() async {
    final currencyTable = await customSelect(
      "SELECT name FROM sqlite_master "
      "WHERE type = 'table' AND name = 'wallet_currencies'",
    ).get();
    if (currencyTable.isEmpty) {
      await Migrator(this).createTable(walletCurrencies);
    }

    final columns = await customSelect(
      'PRAGMA table_info(wallet_transactions)',
    ).get();
    final hasCurrency = columns.any(
      (row) => row.read<String>('name') == 'currency',
    );
    if (!hasCurrency) {
      await Migrator(
        this,
      ).addColumn(walletTransactions, walletTransactions.currency);
    }

    final currencyColumns = await customSelect(
      'PRAGMA table_info(wallet_currencies)',
    ).get();
    final currencyColumnNames = currencyColumns
        .map((row) => row.read<String>('name'))
        .toSet();
    if (!currencyColumnNames.contains('name')) {
      await Migrator(this).addColumn(walletCurrencies, walletCurrencies.name);
    }
    if (!currencyColumnNames.contains('symbol')) {
      await Migrator(this).addColumn(walletCurrencies, walletCurrencies.symbol);
    }
    await _backfillCurrencyDetails();
  }

  Future<void> _ensureDefaultCurrency() async {
    await into(walletCurrencies).insert(
      WalletCurrenciesCompanion.insert(
        code: 'AFN',
        name: const Value('Afghani'),
        symbol: const Value('؋'),
        createdAt: DateTime.now(),
      ),
      mode: InsertMode.insertOrIgnore,
    );
    await _backfillCurrencyDetails();
  }

  Future<void> _backfillCurrencyDetails() async {
    const defaults = {
      'AFN': ('Afghani', '؋'),
      'USD': ('US Dollar', '\$'),
      'IRR': ('Iranian Rial', 'ریال'),
      'EUR': ('Euro', '€'),
      'PKR': ('Pakistani Rupee', '₨'),
    };
    for (final entry in defaults.entries) {
      await customStatement(
        '''
UPDATE wallet_currencies
SET name = CASE WHEN name = '' THEN ? ELSE name END,
    symbol = CASE WHEN symbol = '' THEN ? ELSE symbol END
WHERE code = ?
''',
        [entry.value.$1, entry.value.$2, entry.key],
      );
    }
    await customStatement('''
UPDATE wallet_currencies
SET name = CASE WHEN name = '' THEN code ELSE name END,
    symbol = CASE WHEN symbol = '' THEN code ELSE symbol END
''');
  }

  Future<void> _backfillShoppingExpenses() async {
    await customStatement('''
INSERT OR IGNORE INTO wallet_transactions (
  id, type, amount_pul, currency, title, note, occurred_at, created_at, updated_at,
  source, shopping_item_id, shopping_list_id
)
SELECT
  'shop-' || shopping_items.id,
  'expense',
  shopping_items.price * shopping_items.quantity,
  'AFN',
  shopping_items.name,
  shopping_lists.name,
  shopping_items.created_at,
  shopping_items.created_at,
  shopping_items.updated_at,
  'shoppingItem',
  shopping_items.id,
  shopping_items.list_id
FROM shopping_items
INNER JOIN shopping_lists ON shopping_lists.id = shopping_items.list_id
''');
  }
}
