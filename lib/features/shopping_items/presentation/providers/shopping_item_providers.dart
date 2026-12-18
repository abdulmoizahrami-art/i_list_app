import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilist/core/database/app_database.dart';
import 'package:ilist/core/providers/core_providers.dart';

final shoppingItemsProvider = StreamProvider.autoDispose
    .family<List<ShoppingItem>, String>((ref, listId) {
      return ref.watch(shoppingItemRepositoryProvider).watchItems(listId);
    });

final shoppingItemProvider = StreamProvider.autoDispose
    .family<ShoppingItem?, String>((ref, itemId) {
      return ref.watch(shoppingItemRepositoryProvider).watchItem(itemId);
    });

final listTotalProvider = StreamProvider.autoDispose.family<int, String>((
  ref,
  listId,
) {
  return ref.watch(shoppingItemRepositoryProvider).watchListTotal(listId);
});
