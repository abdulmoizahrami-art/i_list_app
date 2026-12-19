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

    return query.watch().map(
      (rows) => rows.map(_mapRow).toList(growable: false),
    );
  }

  Stream<List<WalletCurrency>> watchCurrencies() {
    final query = select(walletCurrencies)
      ..orderBy([(tbl) => OrderingTerm.asc(tbl.createdAt)]);
    return query.watch().map((rows) {
      final codes = rows
          .map((row) => WalletCurrency.fromCode(row.code))
          .toList();
      if (!codes.contains(WalletCurrency.afn)) {
        codes.insert(0, WalletCurrency.afn);
      }
      return codes;
    });
  }

  Future<List<WalletCurrency>> getCurrencies() async {
    final rows = await select(walletCurrencies).get();
    final codes = rows.map((row) => WalletCurrency.fromCode(row.code)).toList();
    if (!codes.contains(WalletCurrency.afn)) {
      codes.insert(0, WalletCurrency.afn);
    }
    return codes;
  }

  Future<void> addCurrency(WalletCurrency currency) {
    return into(walletCurrencies).insert(
      WalletCurrenciesCompanion.insert(
        code: currency.code,
        createdAt: DateTime.now(),
      ),
      mode: InsertMode.insertOrIgnore,
    );
  }

  Future<WalletTransaction?> getById(String id) async {
    final row = await (select(
      walletTransactions,
    )..where((tbl) => tbl.id.equals(id))).getSingleOrNull();
    return row == null ? null : _mapRow(row);
  }

  Future<WalletTransaction?> getByShoppingItemId(String itemId) async {
    final row = await (select(
      walletTransactions,
    )..where((tbl) => tbl.shoppingItemId.equals(itemId))).getSingleOrNull();
    return row == null ? null : _mapRow(row);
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

  WalletTransaction _mapRow(WalletTransactionRow row) {
    return WalletTransaction(
      id: row.id,
      type: WalletTransactionType.values.byName(row.type),
      amountPul: row.amountPul,
      currency: WalletCurrency.fromCode(row.currency),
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
