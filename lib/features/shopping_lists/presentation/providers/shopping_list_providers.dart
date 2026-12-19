import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilist/core/constants/app_constants.dart';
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

class ListTypeFilterController extends Notifier<String?> {
  @override
  String? build() => null;

  void setType(String? value) {
    final trimmed = value?.trim();
    state = (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }
}

final listTypeFilterProvider =
    NotifierProvider<ListTypeFilterController, String?>(
      ListTypeFilterController.new,
    );

class ListCurrencyFilterController extends Notifier<String?> {
  @override
  String? build() => null;

  void setCurrency(String? value) {
    final trimmed = value?.trim().toUpperCase();
    state = (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }
}

final listCurrencyFilterProvider =
    NotifierProvider<ListCurrencyFilterController, String?>(
      ListCurrencyFilterController.new,
    );

final shoppingListCatalogProvider =
    StreamProvider.autoDispose<List<ShoppingListSummary>>((ref) {
      return ref.watch(shoppingListRepositoryProvider).watchSummaries();
    });

final shoppingListTypesProvider = Provider.autoDispose<List<String>>((ref) {
  const commonTypes = ['عید', 'خانه', 'دوکان', 'دلخواه'];
  final lists = ref.watch(shoppingListCatalogProvider).valueOrNull ?? const [];
  final types = <String>{...commonTypes};
  for (final list in lists) {
    final type = list.type.trim();
    if (type.isNotEmpty) types.add(type);
  }
  final extras = types.where((type) => !commonTypes.contains(type)).toList()
    ..sort();
  return [...commonTypes, ...extras];
});

final shoppingListSummariesProvider =
    StreamProvider.autoDispose<List<ShoppingListSummary>>((ref) {
      final repo = ref.watch(shoppingListRepositoryProvider);
      final search = ref.watch(listSearchQueryProvider);
      final sort = ref.watch(listSortProvider);
      final type = ref.watch(listTypeFilterProvider);
      final currency = ref.watch(listCurrencyFilterProvider);
      return repo.watchSummaries(
        search: search,
        sort: sort,
        type: type,
        currency: currency,
      );
    });

class ListVisibleCount extends Notifier<int> {
  @override
  int build() {
    ref.watch(listSearchQueryProvider);
    ref.watch(listSortProvider);
    ref.watch(listTypeFilterProvider);
    ref.watch(listCurrencyFilterProvider);
    return AppPagination.listsPageSize;
  }

  void loadMore(int total) {
    if (state >= total) return;
    final next = state + AppPagination.listsPageSize;
    state = next > total ? total : next;
  }
}

final listVisibleCountProvider = NotifierProvider<ListVisibleCount, int>(
  ListVisibleCount.new,
);

final shoppingListProvider = StreamProvider.autoDispose
    .family<ShoppingList?, String>((ref, id) {
      return ref.watch(shoppingListRepositoryProvider).watchList(id);
    });
