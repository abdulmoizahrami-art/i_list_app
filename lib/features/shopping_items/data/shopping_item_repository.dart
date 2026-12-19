import 'package:drift/drift.dart';
import 'package:ilist/core/database/app_database.dart';
import 'package:ilist/core/database/daos/shopping_item_dao.dart';
import 'package:ilist/core/storage/image_storage.dart';
import 'package:ilist/core/utils/app_log.dart';
import 'package:ilist/core/utils/money.dart';
import 'package:ilist/features/wallet/data/wallet_repository.dart';
import 'package:uuid/uuid.dart';

class ShoppingItemRepository {
  ShoppingItemRepository({
    required ShoppingItemDao itemDao,
    required AppDatabase database,
    required WalletRepository walletRepository,
    required ImageStorage imageStorage,
    Uuid? uuid,
  }) : _itemDao = itemDao,
       _database = database,
       _walletRepository = walletRepository,
       _imageStorage = imageStorage,
       _uuid = uuid ?? const Uuid();

  final ShoppingItemDao _itemDao;
  final AppDatabase _database;
  final WalletRepository _walletRepository;
  final ImageStorage _imageStorage;
  final Uuid _uuid;

  Stream<List<ShoppingItem>> watchItems(String listId) {
    return _itemDao.watchByListId(listId);
  }

  Stream<ShoppingItem?> watchItem(String id) => _itemDao.watchById(id);

  Stream<int> watchListTotal(String listId) => _itemDao.watchListTotal(listId);

  Future<ShoppingItem?> getItem(String id) => _itemDao.getById(id);

  Future<String> createItem({
    required String listId,
    required String name,
    required int price,
    required int quantity,
    String? imagePath,
    String? currency,
  }) async {
    _validate(price: price, quantity: quantity);
    try {
      final now = DateTime.now();
      final id = _uuid.v4();
      await _database.transaction(() async {
        final list = await _database.shoppingListDao.getById(listId);
        final currencyCode = _normalizedCurrency(
          currency ?? list?.currency ?? 'AFN',
        );
        await _itemDao.insertItem(
          ShoppingItemsCompanion.insert(
            id: id,
            listId: listId,
            name: name.trim(),
            price: price,
            quantity: quantity,
            currency: Value(currencyCode),
            imagePath: Value(imagePath),
            createdAt: now,
            updatedAt: now,
          ),
        );
        await _walletRepository.upsertShoppingExpense(
          itemId: id,
          listId: listId,
          itemName: name.trim(),
          listName: list?.name ?? '',
          price: price,
          quantity: quantity,
          occurredAt: now,
          currency: currencyCode,
        );
      });
      AppLog.info(AppLog.items, 'Repository created item $id in list $listId');
      return id;
    } catch (error, stack) {
      AppLog.error(
        AppLog.items,
        'Repository failed to create item in list $listId',
        error: error,
        stackTrace: stack,
      );
      rethrow;
    }
  }

  Future<void> updateItem({
    required String id,
    required String name,
    required int price,
    required int quantity,
    String? imagePath,
    bool clearImage = false,
    String? currency,
  }) async {
    _validate(price: price, quantity: quantity);
    try {
      final existing = await _itemDao.getById(id);
      if (existing == null) {
        AppLog.error(AppLog.items, 'Update failed: item $id not found');
        throw StateError('Shopping item $id was not found');
      }

      var nextPath = existing.imagePath;
      if (clearImage) {
        await _imageStorage.delete(existing.imagePath);
        nextPath = null;
      } else if (imagePath != null && imagePath != existing.imagePath) {
        await _imageStorage.delete(existing.imagePath);
        nextPath = imagePath;
      }

      await _database.transaction(() async {
        final list = await _database.shoppingListDao.getById(existing.listId);
        final currencyCode = _normalizedCurrency(currency ?? existing.currency);
        await _itemDao.updateItem(
          ShoppingItemsCompanion(
            id: Value(id),
            name: Value(name.trim()),
            price: Value(price),
            quantity: Value(quantity),
            currency: Value(currencyCode),
            imagePath: Value(nextPath),
            updatedAt: Value(DateTime.now()),
          ),
        );
        await _walletRepository.upsertShoppingExpense(
          itemId: id,
          listId: existing.listId,
          itemName: name.trim(),
          listName: list?.name ?? '',
          price: price,
          quantity: quantity,
          occurredAt: existing.createdAt,
          currency: currencyCode,
        );
      });
      AppLog.info(AppLog.items, 'Repository updated item $id');
    } catch (error, stack) {
      AppLog.error(
        AppLog.items,
        'Repository failed to update item $id',
        error: error,
        stackTrace: stack,
      );
      rethrow;
    }
  }

  Future<void> deleteItem(String id) async {
    try {
      final existing = await _itemDao.getById(id);
      if (existing == null) {
        AppLog.warn(AppLog.items, 'Delete skipped: item $id not found');
        return;
      }
      await _database.transaction(() async {
        await _walletRepository.deleteShoppingExpense(id);
        await _itemDao.deleteById(id);
      });
      await _imageStorage.delete(existing.imagePath);
      AppLog.info(AppLog.items, 'Repository deleted item $id');
    } catch (error, stack) {
      AppLog.error(
        AppLog.items,
        'Repository failed to delete item $id',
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

  static void _validate({required int price, required int quantity}) {
    if (price < 0) {
      AppLog.warn(AppLog.items, 'Invalid price $price');
      throw ArgumentError.value(price, 'price', 'must not be negative');
    }
    if (quantity < 1) {
      AppLog.warn(AppLog.items, 'Invalid quantity $quantity');
      throw ArgumentError.value(
        quantity,
        'quantity',
        'must be greater than zero',
      );
    }
    Money.itemTotal(price: price, quantity: quantity);
  }
}
