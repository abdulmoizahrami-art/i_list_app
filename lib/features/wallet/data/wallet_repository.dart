import 'package:drift/drift.dart';
import 'package:ilist/core/database/app_database.dart';
import 'package:ilist/core/database/daos/wallet_transaction_dao.dart';
import 'package:ilist/core/models/wallet_currency.dart';
import 'package:ilist/core/models/wallet_models.dart';
import 'package:ilist/core/utils/app_log.dart';
import 'package:ilist/core/utils/money.dart';
import 'package:uuid/uuid.dart';

class WalletRepository {
  WalletRepository({required WalletTransactionDao walletDao, Uuid? uuid})
    : _walletDao = walletDao,
      _uuid = uuid ?? const Uuid();

  final WalletTransactionDao _walletDao;
  final Uuid _uuid;

  Stream<List<WalletTransaction>> watchTransactions({
    WalletHistoryFilter filter = WalletHistoryFilter.all,
    WalletCurrency currency = WalletCurrency.afn,
  }) {
    return _walletDao.watchAll(filter: filter, currency: currency);
  }

  Stream<List<WalletCurrency>> watchCurrencies() =>
      _walletDao.watchCurrencies();

  Future<void> addCurrency(WalletCurrency currency) {
    return _walletDao.addCurrency(currency);
  }

  Stream<WalletSnapshot> watchSnapshot({
    WalletHistoryFilter filter = WalletHistoryFilter.all,
    WalletCurrency currency = WalletCurrency.afn,
  }) {
    return _walletDao.watchAll(currency: currency).map((all) {
      var income = 0;
      var expense = 0;
      for (final tx in all) {
        if (tx.isIncome) {
          income += tx.amountPul;
        } else {
          expense += tx.amountPul;
        }
      }
      final filtered = switch (filter) {
        WalletHistoryFilter.all => all,
        WalletHistoryFilter.income => all.where((tx) => tx.isIncome).toList(),
        WalletHistoryFilter.expense => all.where((tx) => tx.isExpense).toList(),
      };
      return WalletSnapshot(
        balancePul: income - expense,
        incomePul: income,
        expensePul: expense,
        transactions: filtered,
        currency: currency,
      );
    });
  }

  Future<WalletTransaction?> getTransaction(String id) {
    return _walletDao.getById(id);
  }

  Future<String> createManual({
    required WalletTransactionType type,
    required int amountPul,
    required String title,
    String? note,
    required DateTime occurredAt,
    WalletCurrency currency = WalletCurrency.afn,
  }) async {
    _validate(amountPul: amountPul, title: title);
    final now = DateTime.now();
    final id = _uuid.v4();
    await _walletDao.insertTransaction(
      WalletTransactionsCompanion.insert(
        id: id,
        type: type.name,
        amountPul: amountPul,
        currency: Value(currency.code),
        title: title.trim(),
        note: Value(_emptyToNull(note)),
        occurredAt: occurredAt,
        createdAt: now,
        updatedAt: now,
        source: WalletTransactionSource.manual.name,
      ),
    );
    AppLog.info(AppLog.wallet, 'Created manual ${type.name} $id');
    return id;
  }

  Future<void> updateManual({
    required String id,
    required WalletTransactionType type,
    required int amountPul,
    required String title,
    String? note,
    required DateTime occurredAt,
  }) async {
    _validate(amountPul: amountPul, title: title);
    final existing = await _walletDao.getById(id);
    if (existing == null) {
      throw StateError('Wallet transaction $id was not found');
    }
    if (!existing.isManual) {
      throw StateError('Shopping expenses cannot be edited from the wallet');
    }
    await _walletDao.updateTransaction(
      WalletTransactionsCompanion(
        id: Value(id),
        type: Value(type.name),
        amountPul: Value(amountPul),
        title: Value(title.trim()),
        note: Value(_emptyToNull(note)),
        occurredAt: Value(occurredAt),
        updatedAt: Value(DateTime.now()),
      ),
    );
    AppLog.info(AppLog.wallet, 'Updated manual transaction $id');
  }

  Future<void> deleteManual(String id) async {
    final existing = await _walletDao.getById(id);
    if (existing == null) return;
    if (!existing.isManual) {
      throw StateError('Shopping expenses cannot be deleted from the wallet');
    }
    await _walletDao.deleteById(id);
    AppLog.info(AppLog.wallet, 'Deleted manual transaction $id');
  }

  Future<void> upsertShoppingExpense({
    required String itemId,
    required String listId,
    required String itemName,
    required String listName,
    required int price,
    required int quantity,
    required DateTime occurredAt,
    String currency = 'AFN',
  }) async {
    final amount = Money.itemTotal(price: price, quantity: quantity);
    final existing = await _walletDao.getByShoppingItemId(itemId);
    final now = DateTime.now();
    final currencyCode = currency.trim().isEmpty
        ? 'AFN'
        : currency.trim().toUpperCase();
    if (existing == null) {
      await _walletDao.insertTransaction(
        WalletTransactionsCompanion.insert(
          id: 'shop-$itemId',
          type: WalletTransactionType.expense.name,
          amountPul: amount,
          currency: Value(currencyCode),
          title: itemName.trim(),
          note: Value(listName),
          occurredAt: occurredAt,
          createdAt: now,
          updatedAt: now,
          source: WalletTransactionSource.shoppingItem.name,
          shoppingItemId: Value(itemId),
          shoppingListId: Value(listId),
        ),
      );
      return;
    }

    await _walletDao.updateTransaction(
      WalletTransactionsCompanion(
        id: Value(existing.id),
        amountPul: Value(amount),
        currency: Value(currencyCode),
        title: Value(itemName.trim()),
        note: Value(listName),
        occurredAt: Value(occurredAt),
        updatedAt: Value(now),
      ),
    );
  }

  Future<void> updateShoppingListExpenseCurrency({
    required String listId,
    required String currency,
  }) {
    final currencyCode = currency.trim().isEmpty
        ? 'AFN'
        : currency.trim().toUpperCase();
    return _walletDao.updateCurrencyByShoppingListId(listId, currencyCode);
  }

  Future<void> deleteShoppingExpense(String itemId) {
    return _walletDao.deleteByShoppingItemId(itemId);
  }

  Future<void> deleteShoppingListExpenses(String listId) {
    return _walletDao.deleteByShoppingListId(listId);
  }

  static void _validate({required int amountPul, required String title}) {
    if (title.trim().isEmpty) {
      throw ArgumentError('Title cannot be empty');
    }
    if (amountPul <= 0) {
      throw ArgumentError.value(
        amountPul,
        'amountPul',
        'must be greater than 0',
      );
    }
  }

  static String? _emptyToNull(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    return trimmed;
  }
}
