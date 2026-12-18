import 'package:drift/drift.dart';
import 'package:ilist/core/database/daos/shopping_item_dao.dart';
import 'package:ilist/core/database/daos/shopping_list_dao.dart';
import 'package:ilist/core/database/tables/shopping_items.dart';
import 'package:ilist/core/database/tables/shopping_lists.dart';
import 'package:ilist/core/utils/app_log.dart';

import 'connection/connection.dart' as connection;

part 'app_database.g.dart';

@DriftDatabase(
  tables: [ShoppingLists, ShoppingItems],
  daos: [ShoppingListDao, ShoppingItemDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(connection.openConnection());

  AppDatabase.forExecutor(super.executor);

  factory AppDatabase.memory() {
    return AppDatabase.forExecutor(connection.memoryConnection());
  }

  @override
  int get schemaVersion => 4;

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

    if (rows.isNotEmpty) return;

    AppLog.warn(
      AppLog.database,
      'shopping_lists table missing; creating schema',
    );

    await Migrator(this).createAll();
  }
}
