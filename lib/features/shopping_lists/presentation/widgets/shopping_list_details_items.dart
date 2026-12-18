import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ilist/core/constants/app_constants.dart';
import 'package:ilist/core/l10n/l10n_x.dart';
import 'package:ilist/core/providers/core_providers.dart';
import 'package:ilist/core/utils/app_log.dart';
import 'package:ilist/core/widgets/confirm_dialog.dart';
import 'package:ilist/core/widgets/error_view.dart';
import 'package:ilist/features/shopping_items/presentation/pages/create_edit_item_page.dart';
import 'package:ilist/features/shopping_items/presentation/providers/shopping_item_providers.dart';
import 'package:ilist/features/shopping_items/presentation/widgets/items_empty_state.dart';
import 'package:ilist/features/shopping_items/presentation/widgets/shopping_item_tile.dart';

class ShoppingListDetailsItems extends ConsumerWidget {
  const ShoppingListDetailsItems({super.key, required this.listId});

  final String listId;

  void _showItemSheet(BuildContext context, {String? itemId}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      isDismissible: true,
      enableDrag: true,
      builder: (sheetContext) {
        return CreateEditItemPage(listId: listId, itemId: itemId);
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final itemsAsync = ref.watch(shoppingItemsProvider(listId));

    return itemsAsync.when(
      loading: () => const LoadingView(),
      error: (error, stack) {
        AppLog.error(
          AppLog.items,
          'Failed to load items for list $listId',
          error: error,
          stackTrace: stack,
        );

        return ErrorView(
          onRetry: () {
            ref.invalidate(shoppingItemsProvider(listId));
          },
        );
      },
      data: (items) {
        if (items.isEmpty) {
          return const ItemsEmptyState();
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            0,
            AppSpacing.md,
            9,
          ),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];

            return ShoppingItemTile(
              item: item,
              onTap: () {
                _showItemSheet(context, itemId: item.id);
              },
              onDelete: () async {
                final confirmed = await showConfirmDialog(
                  context,
                  title: l10n.deleteItemTitle,
                  message: l10n.deleteItemBody,
                );

                if (!confirmed) {
                  AppLog.info(AppLog.items, 'Delete item cancelled ${item.id}');
                  return;
                }

                try {
                  await ref
                      .read(shoppingItemRepositoryProvider)
                      .deleteItem(item.id);

                  AppLog.info(AppLog.items, 'Deleted item ${item.id}');
                } catch (error, stack) {
                  AppLog.error(
                    AppLog.items,
                    'Failed to delete item ${item.id}',
                    error: error,
                    stackTrace: stack,
                  );

                  if (context.mounted) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(l10n.genericError)));
                  }
                }
              },
            );
          },
        );
      },
    );
  }
}
