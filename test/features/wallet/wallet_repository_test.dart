import 'package:flutter_test/flutter_test.dart';
import 'package:ilist/core/database/app_database.dart';
import 'package:ilist/core/models/wallet_currency.dart';
import 'package:ilist/core/models/wallet_models.dart';
import 'package:ilist/core/storage/image_storage.dart';
import 'package:ilist/features/shopping_items/data/shopping_item_repository.dart';
import 'package:ilist/features/shopping_lists/data/shopping_list_repository.dart';
import 'package:ilist/features/wallet/data/wallet_repository.dart';

void main() {
  late AppDatabase db;
  late WalletRepository wallet;
  late ShoppingListRepository lists;
  late ShoppingItemRepository items;

  setUp(() {
    db = AppDatabase.memory();
    wallet = WalletRepository(walletDao: db.walletTransactionDao);
    final storage = ImageStorage();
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

  test('creates income and expense and computes balance', () async {
    await wallet.createManual(
      type: WalletTransactionType.income,
      amountPul: 200000,
      title: 'Salary',
      occurredAt: DateTime(2026, 8, 1),
    );
    await wallet.createManual(
      type: WalletTransactionType.expense,
      amountPul: 50000,
      title: 'Bus',
      occurredAt: DateTime(2026, 8, 2),
    );

    final snapshot = await wallet.watchSnapshot().first;
    expect(snapshot.incomePul, 200000);
    expect(snapshot.expensePul, 50000);
    expect(snapshot.balancePul, 150000);
    expect(snapshot.transactions, hasLength(2));
  });

  test('filters history by income and expense', () async {
    await wallet.createManual(
      type: WalletTransactionType.income,
      amountPul: 10000,
      title: 'Gift',
      occurredAt: DateTime(2026, 8, 1),
    );
    await wallet.createManual(
      type: WalletTransactionType.expense,
      amountPul: 4000,
      title: 'Tea',
      occurredAt: DateTime(2026, 8, 2),
    );

    final income = await wallet
        .watchSnapshot(filter: WalletHistoryFilter.income)
        .first;
    final expense = await wallet
        .watchSnapshot(filter: WalletHistoryFilter.expense)
        .first;

    expect(income.transactions, hasLength(1));
    expect(income.transactions.single.title, 'Gift');
    expect(expense.transactions, hasLength(1));
    expect(expense.transactions.single.title, 'Tea');
  });

  test('shopping items create, update, and delete linked expenses', () async {
    final listId = await lists.createList(
      name: 'Weekly',
      budgetPul: 100000,
      date: DateTime(2026, 8, 1),
    );
    final itemId = await items.createItem(
      listId: listId,
      name: 'Milk',
      price: 3500,
      quantity: 2,
    );

    var snapshot = await wallet.watchSnapshot().first;
    expect(snapshot.expensePul, 7000);
    expect(snapshot.transactions.single.isShopping, isTrue);
    expect(snapshot.transactions.single.title, 'Milk');

    await items.updateItem(
      id: itemId,
      name: 'Milk pack',
      price: 4000,
      quantity: 2,
    );
    snapshot = await wallet.watchSnapshot().first;
    expect(snapshot.expensePul, 8000);
    expect(snapshot.transactions.single.title, 'Milk pack');

    await items.deleteItem(itemId);
    snapshot = await wallet.watchSnapshot().first;
    expect(snapshot.transactions, isEmpty);
    expect(snapshot.balancePul, 0);
  });

  test('shopping items can store their own currency', () async {
    await wallet.addCurrency(WalletCurrency.usd);
    final listId = await lists.createList(
      name: 'Weekly',
      budgetPul: 100000,
      date: DateTime(2026, 8, 1),
    );
    await items.createItem(
      listId: listId,
      name: 'Imported tea',
      price: 2500,
      quantity: 2,
      currency: 'USD',
    );

    final afn = await wallet.watchSnapshot().first;
    final usd = await wallet.watchSnapshot(currency: WalletCurrency.usd).first;
    expect(afn.transactions, isEmpty);
    expect(usd.expensePul, 5000);
    expect(usd.transactions.single.currency, WalletCurrency.usd);
  });

  test('deleting a list removes linked shopping expenses', () async {
    final listId = await lists.createList(
      name: 'Weekly',
      budgetPul: 100000,
      date: DateTime(2026, 8, 1),
    );
    await items.createItem(
      listId: listId,
      name: 'Rice',
      price: 2000,
      quantity: 1,
    );

    await lists.deleteList(listId);
    final snapshot = await wallet.watchSnapshot().first;
    expect(snapshot.transactions, isEmpty);
  });

  test('manual transactions can be edited and deleted', () async {
    final id = await wallet.createManual(
      type: WalletTransactionType.income,
      amountPul: 1000,
      title: 'Old',
      occurredAt: DateTime(2026, 8, 1),
    );
    await wallet.updateManual(
      id: id,
      type: WalletTransactionType.income,
      amountPul: 2500,
      title: 'New',
      occurredAt: DateTime(2026, 8, 3),
    );
    var loaded = await wallet.getTransaction(id);
    expect(loaded!.title, 'New');
    expect(loaded.amountPul, 2500);

    await wallet.deleteManual(id);
    loaded = await wallet.getTransaction(id);
    expect(loaded, isNull);
  });

  test('keeps separate balances for each currency', () async {
    await wallet.addCurrency(WalletCurrency.usd);
    await wallet.createManual(
      type: WalletTransactionType.income,
      amountPul: 200000,
      title: 'Salary',
      occurredAt: DateTime(2026, 8, 1),
    );
    await wallet.createManual(
      type: WalletTransactionType.income,
      amountPul: 5000,
      title: 'USD gift',
      occurredAt: DateTime(2026, 8, 2),
      currency: WalletCurrency.usd,
    );

    final afn = await wallet.watchSnapshot().first;
    final usd = await wallet.watchSnapshot(currency: WalletCurrency.usd).first;
    final currencies = await wallet.watchCurrencies().first;

    expect(afn.balancePul, 200000);
    expect(usd.balancePul, 5000);
    expect(currencies, containsAll([WalletCurrency.afn, WalletCurrency.usd]));
  });

  test('stores a custom currency with its own balance', () async {
    const custom = WalletCurrency(code: 'CNY', symbol: '¥', name: 'Yuan');
    await wallet.addCurrency(custom);
    await wallet.createManual(
      type: WalletTransactionType.income,
      amountPul: 8800,
      title: 'Yuan gift',
      occurredAt: DateTime(2026, 8, 4),
      currency: custom,
    );

    final snapshot = await wallet.watchSnapshot(currency: custom).first;
    final currencies = await wallet.watchCurrencies().first;

    expect(snapshot.balancePul, 8800);
    expect(snapshot.currency.symbol, '¥');
    expect(currencies, contains(custom));
  });
}
