import 'package:drift/drift.dart';
import 'package:ilist/core/database/daos/shopping_item_dao.dart';
import 'package:ilist/core/database/daos/shopping_list_dao.dart';
import 'package:ilist/core/database/daos/wallet_transaction_dao.dart';
import 'package:ilist/core/database/tables/shopping_items.dart';
import 'package:ilist/core/database/tables/shopping_lists.dart';
import 'package:ilist/core/database/tables/wallet_transactions.dart';
import 'package:ilist/core/utils/app_log.dart';

import 'connection/connection.dart' as connection;

part 'app_database.g.dart';

@DriftDatabase(
  tables: [ShoppingLists, ShoppingItems, WalletTransactions],
  daos: [ShoppingListDao, ShoppingItemDao, WalletTransactionDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(connection.openConnection());

  AppDatabase.forExecutor(super.executor);

  factory AppDatabase.memory() {
    return AppDatabase.forExecutor(connection.memoryConnection());
  }

  @override
  int get schemaVersion => 5;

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
      },

      beforeOpen: (OpeningDetails details) async {
        await customStatement('PRAGMA foreign_keys = ON');

        await _ensureTables();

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

  Future<void> _backfillShoppingExpenses() async {
    await customStatement('''
INSERT OR IGNORE INTO wallet_transactions (
  id, type, amount_pul, title, note, occurred_at, created_at, updated_at,
  source, shopping_item_id, shopping_list_id
)
SELECT
  'shop-' || shopping_items.id,
  'expense',
  shopping_items.price * shopping_items.quantity,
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
