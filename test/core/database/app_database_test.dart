import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilist/core/database/app_database.dart';
import 'package:ilist/core/utils/money.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.memory();
  });

  tearDown(() async {
    await db.close();
  });

  test('creates and reads a shopping list', () async {
    final now = DateTime(2026, 8, 26);
    await db.shoppingListDao.insertList(
      ShoppingListsCompanion.insert(
        id: 'list-1',
        name: 'Weekly',
        date: now,
        createdAt: now,
        updatedAt: now,
      ),
    );

    final loaded = await db.shoppingListDao.getById('list-1');
    expect(loaded, isNotNull);
    expect(loaded!.name, 'Weekly');
  });

  test('updates a shopping list', () async {
    final now = DateTime(2026, 8, 26);
    await db.shoppingListDao.insertList(
      ShoppingListsCompanion.insert(
        id: 'list-1',
        name: 'Weekly',
        date: now,
        createdAt: now,
        updatedAt: now,
      ),
    );

    await db.shoppingListDao.updateList(
      ShoppingListsCompanion(
        id: const Value('list-1'),
        name: const Value('Monthly'),
        updatedAt: Value(now.add(const Duration(hours: 1))),
      ),
    );

    final loaded = await db.shoppingListDao.getById('list-1');
    expect(loaded!.name, 'Monthly');
  });

  test('creates, updates, and deletes an item', () async {
    final now = DateTime(2026, 8, 26);
    await db.shoppingListDao.insertList(
      ShoppingListsCompanion.insert(
        id: 'list-1',
        name: 'Weekly',
        date: now,
        createdAt: now,
        updatedAt: now,
      ),
    );
    await db.shoppingItemDao.insertItem(
      ShoppingItemsCompanion.insert(
        id: 'item-1',
        listId: 'list-1',
        name: 'Milk',
        price: 350,
        quantity: 1,
        createdAt: now,
        updatedAt: now,
      ),
    );

    var items = await db.shoppingItemDao.getByListId('list-1');
    expect(items.single.name, 'Milk');

    await db.shoppingItemDao.updateItem(
      ShoppingItemsCompanion(
        id: const Value('item-1'),
        name: const Value('Rice'),
        price: const Value(1500),
        quantity: const Value(2),
      ),
    );
    items = await db.shoppingItemDao.getByListId('list-1');
    expect(items.single.name, 'Rice');
    expect(
      Money.itemTotal(
        price: items.single.price,
        quantity: items.single.quantity,
      ),
      3000,
    );

    await db.shoppingItemDao.deleteById('item-1');
    items = await db.shoppingItemDao.getByListId('list-1');
    expect(items, isEmpty);
  });

  test('cascade-deletes items when the parent list is deleted', () async {
    final now = DateTime(2026, 8, 26);
    await db.shoppingListDao.insertList(
      ShoppingListsCompanion.insert(
        id: 'list-1',
        name: 'Weekly',
        date: now,
        createdAt: now,
        updatedAt: now,
      ),
    );
    await db.shoppingItemDao.insertItem(
      ShoppingItemsCompanion.insert(
        id: 'item-1',
        listId: 'list-1',
        name: 'Milk',
        price: 350,
        quantity: 1,
        createdAt: now,
        updatedAt: now,
      ),
    );

    await db.shoppingListDao.deleteById('list-1');
    final items = await db.shoppingItemDao.getByListId('list-1');
    expect(items, isEmpty);
    expect(await db.shoppingListDao.getById('list-1'), isNull);
  });

  test('watch queries emit list totals from integer aggregation', () async {
    final now = DateTime(2026, 8, 26);
    await db.shoppingListDao.insertList(
      ShoppingListsCompanion.insert(
        id: 'list-1',
        name: 'Weekly',
        date: now,
        createdAt: now,
        updatedAt: now,
      ),
    );
    await db.shoppingItemDao.insertItem(
      ShoppingItemsCompanion.insert(
        id: 'item-1',
        listId: 'list-1',
        name: 'Milk',
        price: 350,
        quantity: 1,
        createdAt: now,
        updatedAt: now,
      ),
    );
    await db.shoppingItemDao.insertItem(
      ShoppingItemsCompanion.insert(
        id: 'item-2',
        listId: 'list-1',
        name: 'Rice',
        price: 1500,
        quantity: 2,
        createdAt: now,
        updatedAt: now,
      ),
    );

    final summaries = await db.shoppingListDao.watchSummaries().first;
    expect(summaries.single.itemCount, 2);
    expect(summaries.single.totalAmount, 3350);

    final total = await db.shoppingItemDao.watchListTotal('list-1').first;
    expect(total, 3350);
  });

  test('budget, spent, and remaining stay accurate as items change', () async {
    const budgetPul = 500000; // 5,000 AFN
    final now = DateTime(2026, 8, 26);

    final summaries = StreamIterator(db.shoppingListDao.watchSummaries());
    addTearDown(summaries.cancel);

    expect(await summaries.moveNext(), isTrue);
    expect(summaries.current, isEmpty);

    await db.shoppingListDao.insertList(
      ShoppingListsCompanion.insert(
        id: 'list-1',
        name: 'Weekly',
        budgetPul: const Value(budgetPul),
        date: now,
        createdAt: now,
        updatedAt: now,
      ),
    );
    expect(await summaries.moveNext(), isTrue);
    expect(summaries.current.single.totalAmount, 0);
    expect(summaries.current.single.remainingPul, budgetPul);

    await db.shoppingItemDao.insertItem(
      ShoppingItemsCompanion.insert(
        id: 'item-1',
        listId: 'list-1',
        name: 'Item A',
        price: 50000, // 500 AFN
        quantity: 2,
        createdAt: now,
        updatedAt: now,
      ),
    );
    expect(await summaries.moveNext(), isTrue);
    expect(summaries.current.single.totalAmount, 100000);
    expect(summaries.current.single.remainingPul, 400000);

    await db.shoppingItemDao.insertItem(
      ShoppingItemsCompanion.insert(
        id: 'item-2',
        listId: 'list-1',
        name: 'Item B',
        price: 25000, // 250 AFN
        quantity: 4,
        createdAt: now,
        updatedAt: now,
      ),
    );
    expect(await summaries.moveNext(), isTrue);
    expect(summaries.current.single.budgetPul, budgetPul);
    expect(summaries.current.single.totalAmount, 200000);
    expect(summaries.current.single.remainingPul, 300000);
    expect(await db.shoppingItemDao.watchListTotal('list-1').first, 200000);

    await db.shoppingItemDao.updateItem(
      const ShoppingItemsCompanion(id: Value('item-1'), price: Value(75000)),
    );
    expect(await summaries.moveNext(), isTrue);
    expect(summaries.current.single.totalAmount, 250000);
    expect(summaries.current.single.remainingPul, 250000);

    await db.shoppingItemDao.deleteById('item-2');
    expect(await summaries.moveNext(), isTrue);
    expect(summaries.current.single.totalAmount, 150000);
    expect(summaries.current.single.remainingPul, 350000);

    await db.shoppingItemDao.updateItem(
      const ShoppingItemsCompanion(id: Value('item-1'), quantity: Value(8)),
    );
    expect(await summaries.moveNext(), isTrue);
    expect(summaries.current.single.totalAmount, 600000);
    expect(summaries.current.single.remainingPul, -100000);

    await db.shoppingItemDao.deleteById('item-1');
    expect(await summaries.moveNext(), isTrue);
    expect(summaries.current.single.budgetPul, budgetPul);
    expect(summaries.current.single.totalAmount, 0);
    expect(summaries.current.single.remainingPul, budgetPul);
  });

  test(
    'financial values are recalculated from persisted rows after reopening',
    () async {
      final file = File(
        '${Directory.systemTemp.path}/ilist_finance_${DateTime.now().microsecondsSinceEpoch}.sqlite',
      );
      addTearDown(() async {
        if (await file.exists()) await file.delete();
      });
      final now = DateTime(2026, 8, 26);

      await db.close();
      db = AppDatabase.forExecutor(NativeDatabase(file));
      await db.shoppingListDao.insertList(
        ShoppingListsCompanion.insert(
          id: 'list-persisted',
          name: 'Persisted',
          budgetPul: const Value(500000),
          date: now,
          createdAt: now,
          updatedAt: now,
        ),
      );
      await db.shoppingItemDao.insertItem(
        ShoppingItemsCompanion.insert(
          id: 'item-persisted',
          listId: 'list-persisted',
          name: 'Item',
          price: 50000,
          quantity: 4,
          createdAt: now,
          updatedAt: now,
        ),
      );
      await db.close();
      db = AppDatabase.forExecutor(NativeDatabase(file));

      final summary = (await db.shoppingListDao.watchSummaries().first).single;
      expect(summary.budgetPul, 500000);
      expect(summary.totalAmount, 200000);
      expect(summary.remainingPul, 300000);
    },
  );

  test('search filters lists by name in SQL', () async {
    final now = DateTime(2026, 8, 26);
    await db.shoppingListDao.insertList(
      ShoppingListsCompanion.insert(
        id: 'list-1',
        name: 'Weekly Shopping',
        date: now,
        createdAt: now,
        updatedAt: now,
      ),
    );
    await db.shoppingListDao.insertList(
      ShoppingListsCompanion.insert(
        id: 'list-2',
        name: 'Hardware',
        date: now,
        createdAt: now,
        updatedAt: now,
      ),
    );

    final found = await db.shoppingListDao.watchSummaries(search: 'Week').first;
    expect(found, hasLength(1));
    expect(found.single.name, 'Weekly Shopping');
  });

  test('creates tables when an empty sqlite file already exists', () async {
    await db.close();
    final file = File(
      '${Directory.systemTemp.path}/ilist_empty_${DateTime.now().microsecondsSinceEpoch}.sqlite',
    );
    await file.create();
    addTearDown(() async {
      if (await file.exists()) await file.delete();
    });

    final repaired = AppDatabase.forExecutor(NativeDatabase(file));
    addTearDown(repaired.close);

    final lists = await repaired.shoppingListDao.watchSummaries().first;
    expect(lists, isEmpty);
    await repaired.shoppingListDao.insertList(
      ShoppingListsCompanion.insert(
        id: 'list-1',
        name: 'Repaired',
        date: DateTime(2026, 8, 26),
        createdAt: DateTime(2026, 8, 26),
        updatedAt: DateTime(2026, 8, 26),
      ),
    );
    expect(await repaired.shoppingListDao.getById('list-1'), isNotNull);
  });
}
