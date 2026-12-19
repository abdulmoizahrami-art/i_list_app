import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilist/core/database/app_database.dart';
import 'package:ilist/core/storage/image_storage.dart';
import 'package:ilist/features/shopping_items/data/shopping_item_repository.dart';
import 'package:ilist/features/shopping_lists/data/shopping_list_repository.dart';
import 'package:ilist/features/wallet/data/wallet_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences must be overridden in main()');
});

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});

final imageStorageProvider = Provider<ImageStorage>((ref) {
  return ImageStorage();
});

final walletRepositoryProvider = Provider<WalletRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return WalletRepository(walletDao: db.walletTransactionDao);
});

final shoppingListRepositoryProvider = Provider<ShoppingListRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return ShoppingListRepository(
    listDao: db.shoppingListDao,
    database: db,
    imageStorage: ref.watch(imageStorageProvider),
    walletRepository: ref.watch(walletRepositoryProvider),
  );
});

final shoppingItemRepositoryProvider = Provider<ShoppingItemRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return ShoppingItemRepository(
    itemDao: db.shoppingItemDao,
    database: db,
    walletRepository: ref.watch(walletRepositoryProvider),
    imageStorage: ref.watch(imageStorageProvider),
  );
});
