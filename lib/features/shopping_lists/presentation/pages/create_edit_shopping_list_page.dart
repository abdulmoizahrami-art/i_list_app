import 'package:flutter/material.dart';

import '../widgets/create_edit_shopping_list/create_edit_shopping_list_sheet.dart';

export '../widgets/create_edit_shopping_list/create_edit_shopping_list_sheet.dart';

/// Full-screen create/edit route used by go_router and widget tests.
class CreateEditShoppingListPage extends CreateEditShoppingListSheet {
  const CreateEditShoppingListPage({super.key, super.listId});

  static Future<String?> show(BuildContext context, {String? listId}) {
    return CreateEditShoppingListSheet.show(context, listId: listId);
  }
}
