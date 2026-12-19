import 'package:drift/drift.dart';

@DataClassName('WalletCurrencyRow')
class WalletCurrencies extends Table {
  TextColumn get code => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {code};
}
