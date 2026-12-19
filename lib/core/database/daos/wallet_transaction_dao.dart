import 'package:drift/drift.dart';
import 'package:ilist/core/database/app_database.dart';
import 'package:ilist/core/database/tables/wallet_currencies.dart';
import 'package:ilist/core/database/tables/wallet_transactions.dart';
import 'package:ilist/core/models/wallet_currency.dart';
import 'package:ilist/core/models/wallet_models.dart';

part 'wallet_transaction_dao.g.dart';

@DriftAccessor(tables: [WalletTransactions, WalletCurrencies])
class WalletTransactionDao extends DatabaseAccessor<AppDatabase>
    with _$WalletTransactionDaoMixin {
  WalletTransactionDao(super.db);

  Stream<List<WalletTransaction>> watchAll({
    WalletHistoryFilter? filter,
    WalletCurrency? currency,
  }) {
    final query = select(walletTransactions)
      ..orderBy([
        (tbl) => OrderingTerm.desc(tbl.occurredAt),
        (tbl) => OrderingTerm.desc(tbl.createdAt),
      ]);

    if (currency != null) {
      query.where((tbl) => tbl.currency.equals(currency.code));
    }

    if (filter == WalletHistoryFilter.income) {
      query.where((tbl) => tbl.type.equals(WalletTransactionType.income.name));
    } else if (filter == WalletHistoryFilter.expense) {
      query.where((tbl) => tbl.type.equals(WalletTransactionType.expense.name));
    }

    return query.watch().asyncMap((rows) async {
      final currencies = {
        for (final currency in await getCurrencies()) currency.code: currency,
      };
      return rows
          .map((row) => _mapRow(row, currencies))
          .toList(growable: false);
    });
  }

  Stream<List<WalletCurrency>> watchCurrencies() {
    final query = select(walletCurrencies)
      ..orderBy([(tbl) => OrderingTerm.asc(tbl.createdAt)]);
    return query.watch().map(_mapCurrencies);
  }

  Future<List<WalletCurrency>> getCurrencies() async {
    final rows = await select(walletCurrencies).get();
    return _mapCurrencies(rows);
  }

  Future<void> addCurrency(WalletCurrency currency) {
    return into(walletCurrencies).insert(
      WalletCurrenciesCompanion.insert(
        code: currency.code,
        name: Value(currency.name),
        symbol: Value(currency.symbol),
        createdAt: DateTime.now(),
      ),
      mode: InsertMode.insertOrIgnore,
    );
  }

  List<WalletCurrency> _mapCurrencies(List<WalletCurrencyRow> rows) {
    final codes = rows
        .map(
          (row) => WalletCurrency.fromCode(
            row.code,
            name: row.name,
            symbol: row.symbol,
          ),
        )
        .toList();
    if (!codes.contains(WalletCurrency.afn)) {
      codes.insert(0, WalletCurrency.afn);
    }
    return codes;
  }

  Future<WalletTransaction?> getById(String id) async {
    final row = await (select(
      walletTransactions,
    )..where((tbl) => tbl.id.equals(id))).getSingleOrNull();
    if (row == null) return null;
    final currencies = {
      for (final currency in await getCurrencies()) currency.code: currency,
    };
    return _mapRow(row, currencies);
  }

  Future<WalletTransaction?> getByShoppingItemId(String itemId) async {
    final row = await (select(
      walletTransactions,
    )..where((tbl) => tbl.shoppingItemId.equals(itemId))).getSingleOrNull();
    if (row == null) return null;
    final currencies = {
      for (final currency in await getCurrencies()) currency.code: currency,
    };
    return _mapRow(row, currencies);
  }

  Future<void> insertTransaction(WalletTransactionsCompanion row) {
    return into(walletTransactions).insert(row);
  }

  Future<int> updateTransaction(WalletTransactionsCompanion row) {
    return (update(
      walletTransactions,
    )..where((tbl) => tbl.id.equals(row.id.value))).write(row);
  }

  Future<int> deleteById(String id) {
    return (delete(walletTransactions)..where((tbl) => tbl.id.equals(id))).go();
  }

  Future<int> deleteByShoppingItemId(String itemId) {
    return (delete(
      walletTransactions,
    )..where((tbl) => tbl.shoppingItemId.equals(itemId))).go();
  }

  Future<int> deleteByShoppingListId(String listId) {
    return (delete(
      walletTransactions,
    )..where((tbl) => tbl.shoppingListId.equals(listId))).go();
  }

  Future<int> updateCurrencyByShoppingListId(String listId, String currency) {
    return (update(walletTransactions)
          ..where((tbl) => tbl.shoppingListId.equals(listId)))
        .write(WalletTransactionsCompanion(currency: Value(currency)));
  }

  WalletTransaction _mapRow(
    WalletTransactionRow row,
    Map<String, WalletCurrency> currencies,
  ) {
    return WalletTransaction(
      id: row.id,
      type: WalletTransactionType.values.byName(row.type),
      amountPul: row.amountPul,
      currency:
          currencies[row.currency] ?? WalletCurrency.fromCode(row.currency),
      title: row.title,
      note: row.note,
      occurredAt: row.occurredAt,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
      source: WalletTransactionSource.values.byName(row.source),
      shoppingItemId: row.shoppingItemId,
      shoppingListId: row.shoppingListId,
    );
  }
}
