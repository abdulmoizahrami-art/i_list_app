import 'package:drift/drift.dart';
import 'package:ilist/core/database/tables/shopping_items.dart';
import 'package:ilist/core/database/tables/shopping_lists.dart';

@DataClassName('WalletTransactionRow')
class WalletTransactions extends Table {
  TextColumn get id => text()();
  TextColumn get type => text()();
  IntColumn get amountPul => integer()();
  TextColumn get currency => text().withDefault(const Constant('AFN'))();
  TextColumn get title => text()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get occurredAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  TextColumn get source => text()();
  TextColumn get shoppingItemId => text().nullable().unique().references(
    ShoppingItems,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get shoppingListId => text().nullable().references(
    ShoppingLists,
    #id,
    onDelete: KeyAction.cascade,
  )();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
