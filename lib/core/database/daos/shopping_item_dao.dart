import 'package:drift/drift.dart';
import 'package:ilist/core/database/app_database.dart';
import 'package:ilist/core/database/tables/shopping_items.dart';
import 'package:ilist/core/database/tables/shopping_lists.dart';

part 'shopping_item_dao.g.dart';

@DriftAccessor(tables: [ShoppingItems, ShoppingLists])
class ShoppingItemDao extends DatabaseAccessor<AppDatabase>
    with _$ShoppingItemDaoMixin {
  ShoppingItemDao(super.db);

  Stream<List<ShoppingItem>> watchByListId(String listId) {
    return (select(shoppingItems)
          ..where((tbl) => tbl.listId.equals(listId))
          ..orderBy([(tbl) => OrderingTerm.desc(tbl.createdAt)]))
        .watch();
  }

  Future<List<ShoppingItem>> getByListId(String listId) {
    return (select(
      shoppingItems,
    )..where((tbl) => tbl.listId.equals(listId))).get();
  }

  Stream<ShoppingItem?> watchById(String id) {
    return (select(
      shoppingItems,
    )..where((tbl) => tbl.id.equals(id))).watchSingleOrNull();
  }

  Future<ShoppingItem?> getById(String id) {
    return (select(
      shoppingItems,
    )..where((tbl) => tbl.id.equals(id))).getSingleOrNull();
  }

  Stream<int> watchListTotal(String listId) {
    final total = (shoppingItems.price * shoppingItems.quantity).sum();
    final query =
        selectOnly(shoppingItems).join([
            innerJoin(
              shoppingLists,
              shoppingLists.id.equalsExp(shoppingItems.listId),
            ),
          ])
          ..addColumns([total])
          ..where(
            shoppingItems.listId.equals(listId) &
                shoppingItems.currency.equalsExp(shoppingLists.currency),
          );
    return query.watchSingleOrNull().map((row) => row?.read(total) ?? 0);
  }

  Future<void> insertItem(ShoppingItemsCompanion row) {
    return into(shoppingItems).insert(row);
  }

  Future<int> updateItem(ShoppingItemsCompanion row) {
    return (update(
      shoppingItems,
    )..where((tbl) => tbl.id.equals(row.id.value))).write(row);
  }

  Future<int> deleteById(String id) {
    return (delete(shoppingItems)..where((tbl) => tbl.id.equals(id))).go();
  }
}
