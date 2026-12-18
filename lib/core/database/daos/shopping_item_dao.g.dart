// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shopping_item_dao.dart';

// ignore_for_file: type=lint
mixin _$ShoppingItemDaoMixin on DatabaseAccessor<AppDatabase> {
  $ShoppingListsTable get shoppingLists => attachedDatabase.shoppingLists;
  $ShoppingItemsTable get shoppingItems => attachedDatabase.shoppingItems;
  ShoppingItemDaoManager get managers => ShoppingItemDaoManager(this);
}

class ShoppingItemDaoManager {
  final _$ShoppingItemDaoMixin _db;
  ShoppingItemDaoManager(this._db);
  $$ShoppingListsTableTableManager get shoppingLists =>
      $$ShoppingListsTableTableManager(_db.attachedDatabase, _db.shoppingLists);
  $$ShoppingItemsTableTableManager get shoppingItems =>
      $$ShoppingItemsTableTableManager(_db.attachedDatabase, _db.shoppingItems);
}
