import 'package:drift/drift.dart';

import 'package:ilist/core/database/app_database.dart';
import 'package:ilist/core/database/daos/shopping_list_dao.dart';
import 'package:ilist/core/models/shopping_list_models.dart';
import 'package:ilist/core/storage/image_storage.dart';
import 'package:ilist/core/utils/app_log.dart';
import 'package:ilist/features/wallet/data/wallet_repository.dart';
import 'package:uuid/uuid.dart';

class ShoppingListRepository {
  ShoppingListRepository({
    required ShoppingListDao listDao,
    required AppDatabase database,
    required ImageStorage imageStorage,
    required WalletRepository walletRepository,
    Uuid? uuid,
  }) : _listDao = listDao,
       _database = database,
       _imageStorage = imageStorage,
       _walletRepository = walletRepository,
       _uuid = uuid ?? const Uuid();

  final ShoppingListDao _listDao;
  final AppDatabase _database;
  final ImageStorage _imageStorage;
  final WalletRepository _walletRepository;
  final Uuid _uuid;

  Stream<List<ShoppingListSummary>> watchSummaries({
    String search = '',
    ShoppingListSort sort = ShoppingListSort.newest,
    String? type,
    String? currency,
  }) {
    final typeFilter = type?.trim();
    final currencyFilter = currency?.trim().toUpperCase();

    return _listDao.watchSummaries(search: search).map((lists) {
      final copy = lists.where((list) {
        if (typeFilter != null &&
            typeFilter.isNotEmpty &&
            list.type.trim() != typeFilter) {
          return false;
        }
        if (currencyFilter != null &&
            currencyFilter.isNotEmpty &&
            list.currency.trim().toUpperCase() != currencyFilter) {
          return false;
        }
        return true;
      }).toList();
      copy.sort((a, b) => _compare(a, b, sort));
      return copy;
    });
  }

  Stream<ShoppingList?> watchList(String id) => _listDao.watchById(id);

  Future<ShoppingList?> getList(String id) => _listDao.getById(id);

  Future<String> createList({
    required String name,
    String? details,
    String type = '',
    String currency = 'AFN',
    required int budgetPul,
    required DateTime date,
  }) async {
    try {
      final trimmedName = name.trim();

      if (trimmedName.isEmpty) {
        throw ArgumentError('Shopping list name cannot be empty');
      }

      if (budgetPul < 0) {
        throw ArgumentError('Budget cannot be negative');
      }

      final now = DateTime.now();
      final id = _uuid.v4();

      await _listDao.insertList(
        ShoppingListsCompanion.insert(
          id: id,
          name: trimmedName,
          details: Value(_emptyToNull(details)),
          type: Value(type),
          currency: Value(_normalizedCurrency(currency)),
          budgetPul: Value(budgetPul),
          date: date,
          createdAt: now,
          updatedAt: now,
        ),
      );

      AppLog.info(AppLog.lists, 'Repository created list $id');

      return id;
    } catch (error, stack) {
      AppLog.error(
        AppLog.lists,
        'Repository failed to create list',
        error: error,
        stackTrace: stack,
      );
      rethrow;
    }
  }

  Future<void> updateList({
    required String id,
    required String name,
    String? details,
    String type = '',
    String currency = 'AFN',
    required int budgetPul,
    required DateTime date,
  }) async {
    try {
      final existing = await _listDao.getById(id);

      if (existing == null) {
        AppLog.error(AppLog.lists, 'Update failed: list $id not found');

        throw StateError('Shopping list $id was not found');
      }

      final trimmedName = name.trim();

      if (trimmedName.isEmpty) {
        throw ArgumentError('Shopping list name cannot be empty');
      }

      if (budgetPul < 0) {
        throw ArgumentError('Budget cannot be negative');
      }

      final nextCurrency = _normalizedCurrency(currency);

      await _database.transaction(() async {
        await _listDao.updateList(
          ShoppingListsCompanion(
            id: Value(id),
            name: Value(trimmedName),
            details: Value(_emptyToNull(details)),
            type: Value(type),
            currency: Value(nextCurrency),
            budgetPul: Value(budgetPul),
            date: Value(date),
            updatedAt: Value(DateTime.now()),
          ),
        );
        if (existing.currency.trim().toUpperCase() != nextCurrency) {
          await _walletRepository.updateShoppingListExpenseCurrency(
            listId: id,
            currency: nextCurrency,
          );
        }
      });

      AppLog.info(AppLog.lists, 'Repository updated list $id');
    } catch (error, stack) {
      AppLog.error(
        AppLog.lists,
        'Repository failed to update list $id',
        error: error,
        stackTrace: stack,
      );
      rethrow;
    }
  }

  Future<void> deleteList(String id) async {
    try {
      final items = await _database.shoppingItemDao.getByListId(id);

      await _database.transaction(() async {
        await _walletRepository.deleteShoppingListExpenses(id);
        await _listDao.deleteById(id);
      });

      for (final item in items) {
        await _imageStorage.delete(item.imagePath);
      }

      AppLog.info(
        AppLog.lists,
        'Repository deleted list $id and ${items.length} items',
      );
    } catch (error, stack) {
      AppLog.error(
        AppLog.lists,
        'Repository failed to delete list $id',
        error: error,
        stackTrace: stack,
      );
      rethrow;
    }
  }

  static String _normalizedCurrency(String? value) {
    final code = value?.trim().toUpperCase() ?? '';
    return code.isEmpty ? 'AFN' : code;
  }

  static String? _emptyToNull(String? value) {
    final trimmed = value?.trim();

    if (trimmed == null || trimmed.isEmpty) {
      return null;
    }

    return trimmed;
  }

  static int _compare(
    ShoppingListSummary a,
    ShoppingListSummary b,
    ShoppingListSort sort,
  ) {
    switch (sort) {
      case ShoppingListSort.newest:
        return b.createdAt.compareTo(a.createdAt);

      case ShoppingListSort.oldest:
        return a.createdAt.compareTo(b.createdAt);

      case ShoppingListSort.nameAz:
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());

      case ShoppingListSort.nameZa:
        return b.name.toLowerCase().compareTo(a.name.toLowerCase());

      case ShoppingListSort.highestTotal:
        return b.totalAmount.compareTo(a.totalAmount);

      case ShoppingListSort.lowestTotal:
        return a.totalAmount.compareTo(b.totalAmount);
    }
  }
}
