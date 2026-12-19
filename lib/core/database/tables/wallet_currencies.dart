import 'package:drift/drift.dart';

@DataClassName('WalletCurrencyRow')
class WalletCurrencies extends Table {
  TextColumn get code => text()();
  TextColumn get name => text().withDefault(const Constant(''))();
  TextColumn get symbol => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {code};
}
