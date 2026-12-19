import 'package:drift/drift.dart';
import 'package:ilist/core/database/tables/shopping_lists.dart';

class ShoppingItems extends Table {
  TextColumn get id => text()();
  TextColumn get listId =>
      text().references(ShoppingLists, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text()();
  IntColumn get price => integer()();
  IntColumn get quantity => integer()();
  TextColumn get currency => text().withDefault(const Constant('AFN'))();
  TextColumn get imagePath => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
