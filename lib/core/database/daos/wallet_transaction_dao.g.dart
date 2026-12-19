// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wallet_transaction_dao.dart';

// ignore_for_file: type=lint
mixin _$WalletTransactionDaoMixin on DatabaseAccessor<AppDatabase> {
  $ShoppingListsTable get shoppingLists => attachedDatabase.shoppingLists;
  $ShoppingItemsTable get shoppingItems => attachedDatabase.shoppingItems;
  $WalletTransactionsTable get walletTransactions =>
      attachedDatabase.walletTransactions;
  $WalletCurrenciesTable get walletCurrencies =>
      attachedDatabase.walletCurrencies;
  WalletTransactionDaoManager get managers => WalletTransactionDaoManager(this);
}

class WalletTransactionDaoManager {
  final _$WalletTransactionDaoMixin _db;
  WalletTransactionDaoManager(this._db);
  $$ShoppingListsTableTableManager get shoppingLists =>
      $$ShoppingListsTableTableManager(_db.attachedDatabase, _db.shoppingLists);
  $$ShoppingItemsTableTableManager get shoppingItems =>
      $$ShoppingItemsTableTableManager(_db.attachedDatabase, _db.shoppingItems);
  $$WalletTransactionsTableTableManager get walletTransactions =>
      $$WalletTransactionsTableTableManager(
        _db.attachedDatabase,
        _db.walletTransactions,
      );
  $$WalletCurrenciesTableTableManager get walletCurrencies =>
      $$WalletCurrenciesTableTableManager(
        _db.attachedDatabase,
        _db.walletCurrencies,
      );
}
