import 'package:drift/drift.dart';

class ShoppingLists extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get details => text().nullable()();
  TextColumn get type => text().withDefault(const Constant(''))();

  /// Whole-list budget in pul. Default 0 so v1 rows can migrate safely.
  IntColumn get budgetPul => integer().withDefault(const Constant(0))();

  DateTimeColumn get date => dateTime()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
