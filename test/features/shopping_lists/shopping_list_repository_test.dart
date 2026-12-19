import 'package:flutter_test/flutter_test.dart';
import 'package:ilist/core/database/app_database.dart';
import 'package:ilist/core/models/shopping_list_models.dart';
import 'package:ilist/core/storage/image_storage.dart';
import 'package:ilist/features/shopping_items/data/shopping_item_repository.dart';
import 'package:ilist/features/shopping_lists/data/shopping_list_repository.dart';
import 'package:ilist/features/wallet/data/wallet_repository.dart';

void main() {
  late AppDatabase db;
  late ShoppingListRepository lists;
  late ShoppingItemRepository items;

  setUp(() {
    db = AppDatabase.memory();
    final storage = ImageStorage();
    final wallet = WalletRepository(walletDao: db.walletTransactionDao);
    lists = ShoppingListRepository(
      listDao: db.shoppingListDao,
      database: db,
      imageStorage: storage,
      walletRepository: wallet,
    );
    items = ShoppingItemRepository(
      itemDao: db.shoppingItemDao,
      database: db,
      walletRepository: wallet,
      imageStorage: storage,
    );
  });

  tearDown(() async {
    await db.close();
  });

  test('creates, updates, searches, sorts, and deletes lists', () async {
    final first = await lists.createList(
      name: 'Alpha',
      details: 'notes',
      budgetPul: 100000,
      date: DateTime(2026, 8, 1),
    );
    await Future<void>.delayed(const Duration(milliseconds: 5));
    final second = await lists.createList(
      name: 'Beta',
      budgetPul: 50000,
      date: DateTime(2026, 8, 2),
    );

    await items.createItem(
      listId: second,
      name: 'Rice',
      price: 2000,
      quantity: 3,
    );

    await lists.updateList(
      id: first,
      name: 'Alpha Plus',
      details: 'updated',
      budgetPul: 120000,
      date: DateTime(2026, 8, 1),
    );

    final searched = await lists.watchSummaries(search: 'Alpha').first;
    expect(searched.single.name, 'Alpha Plus');

    final byTotal = await lists
        .watchSummaries(sort: ShoppingListSort.highestTotal)
        .first;
    expect(byTotal.first.id, second);
    expect(byTotal.first.totalAmount, 6000);

    await lists.deleteList(second);
    expect(await items.watchItems(second).first, isEmpty);
    expect(await lists.getList(second), isNull);
  });

  test('filters lists by buy type and currency', () async {
    final home = await lists.createList(
      name: 'Home',
      type: 'خانه',
      currency: 'AFN',
      budgetPul: 100000,
      date: DateTime(2026, 8, 1),
    );
    final shop = await lists.createList(
      name: 'Shop',
      type: 'دوکان',
      currency: 'USD',
      budgetPul: 20000,
      date: DateTime(2026, 8, 2),
    );
    await items.createItem(
      listId: home,
      name: 'Rice',
      price: 2000,
      quantity: 2,
    );

    final byType = await lists.watchSummaries(type: 'خانه').first;
    expect(byType, hasLength(1));
    expect(byType.single.id, home);

    final byCurrency = await lists.watchSummaries(currency: 'USD').first;
    expect(byCurrency, hasLength(1));
    expect(byCurrency.single.id, shop);
    expect(byCurrency.single.currency, 'USD');

    final smallest = await lists
        .watchSummaries(sort: ShoppingListSort.lowestTotal)
        .first;
    expect(smallest.first.id, shop);

    final biggest = await lists
        .watchSummaries(sort: ShoppingListSort.highestTotal)
        .first;
    expect(biggest.first.id, home);
  });

  test('rejects invalid item quantity', () async {
    final listId = await lists.createList(
      name: 'Bag',
      budgetPul: 10000,
      date: DateTime(2026, 8, 26),
    );
    expect(
      () => items.createItem(
        listId: listId,
        name: 'Bad',
        price: 100,
        quantity: 0,
      ),
      throwsArgumentError,
    );
  });
}
