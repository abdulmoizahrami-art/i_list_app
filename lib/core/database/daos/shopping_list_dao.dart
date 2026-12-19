import 'package:drift/drift.dart';

import 'package:ilist/core/database/app_database.dart';
import 'package:ilist/core/database/tables/shopping_items.dart';
import 'package:ilist/core/database/tables/shopping_lists.dart';
import 'package:ilist/core/models/shopping_list_models.dart';

part 'shopping_list_dao.g.dart';

@DriftAccessor(tables: [ShoppingLists, ShoppingItems])
class ShoppingListDao extends DatabaseAccessor<AppDatabase>
    with _$ShoppingListDaoMixin {
  ShoppingListDao(super.db);

  Stream<List<ShoppingListSummary>> watchSummaries({String search = ''}) {
    final itemCount = shoppingItems.id.count();

    final total = (shoppingItems.price * shoppingItems.quantity).sum();

    final query = select(shoppingLists).join([
      leftOuterJoin(
        shoppingItems,
        shoppingItems.listId.equalsExp(shoppingLists.id) &
            shoppingItems.currency.equalsExp(shoppingLists.currency),
      ),
    ]);

    query.addColumns([itemCount, total]);

    final trimmed = search.trim();

    if (trimmed.isNotEmpty) {
      final escaped = trimmed
          .replaceAll(r'\', r'\\')
          .replaceAll('%', r'\%')
          .replaceAll('_', r'\_');

      query.where(shoppingLists.name.like('%$escaped%', escapeChar: r'\'));
    }

    query.groupBy([shoppingLists.id]);

    return query.watch().map((rows) {
      return rows
          .map((row) {
            final list = row.readTable(shoppingLists);

            return ShoppingListSummary(
              id: list.id,
              name: list.name,
              details: list.details,
              type: list.type,
              currency: list.currency.trim().isEmpty ? 'AFN' : list.currency,
              budgetPul: list.budgetPul,
              date: list.date,
              createdAt: list.createdAt,
              updatedAt: list.updatedAt,
              itemCount: row.read(itemCount) ?? 0,
              totalAmount: row.read(total) ?? 0,
            );
          })
          .toList(growable: false);
    });
  }

  Stream<ShoppingList?> watchById(String id) {
    return (select(
      shoppingLists,
    )..where((tbl) => tbl.id.equals(id))).watchSingleOrNull();
  }

  Future<ShoppingList?> getById(String id) {
    return (select(
      shoppingLists,
    )..where((tbl) => tbl.id.equals(id))).getSingleOrNull();
  }

  Future<void> insertList(ShoppingListsCompanion row) {
    return into(shoppingLists).insert(row);
  }

  Future<int> updateList(ShoppingListsCompanion row) {
    return (update(
      shoppingLists,
    )..where((tbl) => tbl.id.equals(row.id.value))).write(row);
  }

  Future<int> deleteById(String id) {
    return (delete(shoppingLists)..where((tbl) => tbl.id.equals(id))).go();
  }
}
