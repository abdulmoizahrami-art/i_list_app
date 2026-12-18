import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilist/core/database/app_database.dart';
import 'package:ilist/core/models/shopping_list_models.dart';
import 'package:ilist/core/providers/core_providers.dart';

class ListSearchQuery extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String value) => state = value;
}

final listSearchQueryProvider = NotifierProvider<ListSearchQuery, String>(
  ListSearchQuery.new,
);

class ListSortController extends Notifier<ShoppingListSort> {
  @override
  ShoppingListSort build() => ShoppingListSort.newest;

  void setSort(ShoppingListSort value) => state = value;
}

final listSortProvider = NotifierProvider<ListSortController, ShoppingListSort>(
  ListSortController.new,
);

final shoppingListSummariesProvider =
    StreamProvider.autoDispose<List<ShoppingListSummary>>((ref) {
      final repo = ref.watch(shoppingListRepositoryProvider);
      final search = ref.watch(listSearchQueryProvider);
      final sort = ref.watch(listSortProvider);
      return repo.watchSummaries(search: search, sort: sort);
    });

final shoppingListProvider = StreamProvider.autoDispose
    .family<ShoppingList?, String>((ref, id) {
      return ref.watch(shoppingListRepositoryProvider).watchList(id);
    });
